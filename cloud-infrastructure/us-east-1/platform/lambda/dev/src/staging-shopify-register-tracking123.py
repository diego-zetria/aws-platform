import json
import os
import logging
import boto3
import urllib.request # Using standard library for HTTP POST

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
    
    # Try to serialize message_body to JSON bytes
    try:
        if isinstance(message_body, str):
            # If it's a string, try parsing it as JSON first
            try:
                parsed_body = json.loads(message_body)
                data = json.dumps(parsed_body).encode('utf-8')
                logger.info("Successfully parsed string body as JSON.")
            except json.JSONDecodeError:
                # If it's not JSON, send the raw string (maybe wrapped in JSON)
                logger.warning("Message body is a string but not valid JSON. Sending as raw string within JSON.")
                data = json.dumps({"payload": message_body}).encode('utf-8')
        elif isinstance(message_body, dict) or isinstance(message_body, list):
            data = json.dumps(message_body).encode('utf-8')
            logger.info("Successfully encoded dict/list body as JSON.")
        else:
            logger.warning(f"Message body type {type(message_body)} not directly serializable to JSON. Sending as string within JSON.")
            data = json.dumps({"payload": str(message_body)}).encode('utf-8')
    except Exception as e:
        logger.error(f"Error serializing message body: {e}", exc_info=True)
        # Fallback: send the raw string representation if serialization fails
        data = json.dumps({"payload": str(message_body)}).encode('utf-8')


    req = urllib.request.Request(n8n_webhook_url, data=data, headers=headers, method='POST')

    try:
        logger.info(f"Sending data to n8n webhook: {n8n_webhook_url}")
        # Consider making the timeout configurable via env var if needed
        with urllib.request.urlopen(req, timeout=30) as response: 
            status_code = response.getcode()
            response_body = response.read().decode('utf-8')
            logger.info(f"n8n webhook response status: {status_code}")
            # Use debug level for potentially large response bodies
            # logger.debug(f"n8n webhook response body: {response_body}") 
            if 200 <= status_code < 300:
                return True, status_code, response_body
            else:
                logger.error(f"n8n webhook returned non-success status: {status_code}. Body: {response_body}")
                return False, status_code, response_body
    except urllib.error.HTTPError as e:
        # Log HTTP errors specifically, including response body if available
        response_body = "N/A"
        try:
            response_body = e.read().decode('utf-8')
        except Exception:
            pass # Ignore if response body cannot be read
        logger.error(f"HTTP Error calling n8n webhook: {e.code} {e.reason}. Response: {response_body}")
        return False, e.code, str(e)
    except urllib.error.URLError as e:
        # Network/URL related errors
        logger.error(f"URL Error calling n8n webhook: {e.reason}")
        return False, None, str(e.reason)
    except TimeoutError:
        logger.error(f"Timeout Error calling n8n webhook after 30 seconds.")
        return False, None, "Timeout"
    except Exception as e:
        logger.error(f"Unexpected error during webhook call: {e}", exc_info=True)
        return False, None, str(e)


def delete_sqs_message(receipt_handle):
    """Deletes the message from the SQS queue."""
    try:
        # Log only last part of receipt handle for brevity/security
        logger.info(f"Attempting to delete message with ReceiptHandle ending in: ...{receipt_handle[-10:]}") 
        sqs.delete_message(
            QueueUrl=sqs_queue_url,
            ReceiptHandle=receipt_handle
        )
        logger.info(f"Successfully deleted message.")
        return True
    except Exception as e:
        # Log the error, but don't necessarily fail the whole invocation
        # If delete fails, SQS will make the message visible again after timeout
        logger.error(f"Failed to delete message with ReceiptHandle ending in ...{receipt_handle[-10:]}: {e}", exc_info=True)
        return False


def lambda_handler(event, context):
    """
    Main Lambda handler function triggered by SQS.
    Processes messages, sends them to n8n webhook, and deletes on success.
    Basic implementation: processes batch sequentially, fails entire batch on first webhook error.
    """
    if not event.get('Records'):
        logger.info("Received event with no records. Exiting.")
        return {'statusCode': 200, 'body': json.dumps('No records to process.')}

    logger.info(f"Received event with {len(event['Records'])} records.")

    # Note: This simple version processes all or fails all in the batch.
    # For partial batch failure reporting, see AWS docs and implement response structure.
    successful_deletes = 0
    failed_webhooks = 0

    for record in event['Records']:
        message_id = record.get('messageId', 'N/A')
        receipt_handle = record.get('receiptHandle')
        body_str = record.get('body') # Body is always a string from SQS event

        if not receipt_handle or body_str is None: # Check body is not None
            logger.warning(f"Skipping record due to missing receipt handle or body. MessageId: {message_id}")
            continue

        logger.info(f"Processing message ID: {message_id}")

        # The body from SQS event is always a string.
        # The post_to_webhook function will handle trying to parse it as JSON.
        message_body_to_send = body_str

        # Call the n8n webhook
        success, status_code, _ = post_to_webhook(message_body_to_send)

        if success:
            logger.info(f"Webhook call successful for message ID: {message_id}")
            # Only delete if the webhook call was successful
            if delete_sqs_message(receipt_handle):
                successful_deletes += 1
            # If delete fails, we log it but continue. SQS handles retry via visibility timeout.
        else:
            failed_webhooks += 1
            logger.error(f"Webhook call FAILED for message ID: {message_id}. Status: {status_code}. Message will NOT be deleted and will be retried by SQS.")
            # Fail the entire Lambda invocation on the first webhook failure.
            # SQS will handle retries for the entire batch based on visibility timeout / redrive policy.
            raise Exception(f"Webhook call failed for message {message_id}. Status code: {status_code}. Failing batch.")

    logger.info(f"Finished processing batch. Successful deletes: {successful_deletes}. Messages causing failure: {failed_webhooks}")

    # Only reached if all messages in the batch were processed successfully (webhook OK + delete attempted)
    return {
        'statusCode': 200,
        'body': json.dumps(f'Successfully processed {len(event["Records"])} records.')
    } 