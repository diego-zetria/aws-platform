import json
import os
import logging
import boto3
import urllib.request

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Get environment variables configured in Terraform
n8n_webhook_url = os.environ.get('N8N_WEBHOOK_URL')
sqs_queue_url = os.environ.get('SQS_QUEUE_URL')

# Validate environment variables on Lambda cold start
if not n8n_webhook_url:
    logger.error("FATAL: N8N_WEBHOOK_URL environment variable not set.")
    raise ValueError("Missing N8N_WEBHOOK_URL configuration")
if not sqs_queue_url:
    logger.error("FATAL: SQS_QUEUE_URL environment variable not set.")
    raise ValueError("Missing SQS_QUEUE_URL configuration")

# Initialize SQS client (reuse client across invocations)
sqs = boto3.client('sqs')

def post_to_webhook(message_body):
    """Sends the message body to the configured n8n webhook."""
    headers = {'Content-Type': 'application/json', 'User-Agent': 'aws-lambda-sqs-n8n-connector'}
    try:
        data = json.dumps(message_body).encode('utf-8')
    except Exception as e:
        logger.error(f"Error serializing message body: {e}", exc_info=True)
        data = json.dumps({"payload": str(message_body)}).encode('utf-8')
    req = urllib.request.Request(n8n_webhook_url, data=data, headers=headers, method='POST')
    try:
        logger.info(f"Sending data to n8n webhook: {n8n_webhook_url}")
        with urllib.request.urlopen(req, timeout=30) as response:
            status_code = response.getcode()
            response_body = response.read().decode('utf-8')
            logger.info(f"n8n webhook response status: {status_code}")
            if 200 <= status_code < 300:
                return True, status_code, response_body
            else:
                logger.error(f"n8n webhook returned non-success status: {status_code}. Body: {response_body}")
                return False, status_code, response_body
    except urllib.error.HTTPError as e:
        response_body = "N/A"
        try:
            response_body = e.read().decode('utf-8')
        except Exception:
            pass
        logger.error(f"HTTP Error calling n8n webhook: {e.code} {e.reason}. Response: {response_body}")
        return False, e.code, str(e)
    except urllib.error.URLError as e:
        logger.error(f"URL Error calling n8n webhook: {e.reason}")
        return False, None, str(e.reason)
    except TimeoutError:
        logger.error("Timeout Error calling n8n webhook after 30 seconds.")
        return False, None, "Timeout"
    except Exception as e:
        logger.error(f"Unexpected error during webhook call: {e}", exc_info=True)
        return False, None, str(e)

def delete_sqs_message(receipt_handle):
    """Deletes the message from the SQS queue."""
    try:
        logger.info(f"Attempting to delete message with ReceiptHandle ending in: ...{receipt_handle[-10:]}")
        sqs.delete_message(
            QueueUrl=sqs_queue_url,
            ReceiptHandle=receipt_handle
        )
        logger.info("Successfully deleted message.")
        return True
    except Exception as e:
        logger.error(f"Failed to delete message with ReceiptHandle ending in ...{receipt_handle[-10:]}: {e}", exc_info=True)
        return False

def lambda_handler(event, context):
    """
    Lambda handler triggered by SQS.
    - Enriches each message with the SQS messageId.
    - Sends enriched message to n8n webhook.
    - Deletes SQS message on success.
    - Does not call the frontend directly!
    """
    if not event.get('Records'):
        logger.info("Received event with no records. Exiting.")
        return {'statusCode': 200, 'body': json.dumps('No records to process.')}

    logger.info(f"Received event with {len(event['Records'])} records.")

    successful_deletes = 0
    failed_webhooks = 0

    for record in event['Records']:
        message_id = record.get('messageId', 'N/A')
        receipt_handle = record.get('receiptHandle')
        body_str = record.get('body')

        if not receipt_handle or body_str is None:
            logger.warning(f"Skipping record due to missing receipt handle or body. MessageId: {message_id}")
            continue

        # Try to parse SQS body as JSON; fallback to {"payload": ...}
        try:
            original_body = json.loads(body_str)
        except Exception:
            original_body = {"payload": body_str}

        # Add SQS message_id for downstream tracking (e.g., for callback to frontend)
        enriched_body = {
            **original_body,
            "message_id": message_id
        }

        logger.info(f"Processing message ID: {message_id}, sending to n8n with body: {enriched_body}")

        # Call n8n webhook with enriched body
        success, status_code, response_body = post_to_webhook(enriched_body)

        if success:
            logger.info(f"Webhook call successful for message ID: {message_id}")
            if delete_sqs_message(receipt_handle):
                successful_deletes += 1
        else:
            failed_webhooks += 1
            logger.error(f"Webhook call FAILED for message ID: {message_id}. Status: {status_code}. Message will NOT be deleted and will be retried by SQS.")
            raise Exception(f"Webhook call failed for message {message_id}. Status code: {status_code}. Failing batch.")

    logger.info(f"Finished processing batch. Successful deletes: {successful_deletes}. Messages causing failure: {failed_webhooks}")

    return {
        'statusCode': 200,
        'body': json.dumps(f'Successfully processed {len(event["Records"])} records.')
    }
