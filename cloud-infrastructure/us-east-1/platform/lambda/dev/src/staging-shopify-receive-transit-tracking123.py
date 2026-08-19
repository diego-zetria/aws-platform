import json
import os
import logging
import boto3
import time

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Get environment variables
sqs_queue_url = os.environ.get('SQS_QUEUE_URL')

if not sqs_queue_url:
    logger.error("FATAL: SQS_QUEUE_URL environment variable not set.")
    raise ValueError("Missing SQS_QUEUE_URL configuration")

# Initialize SQS client
sqs = boto3.client('sqs')

def delete_sqs_message(receipt_handle):
    try:
        logger.info(f"Deleting message with ReceiptHandle ending in: ...{receipt_handle[-10:]}")
        sqs.delete_message(QueueUrl=sqs_queue_url, ReceiptHandle=receipt_handle)
        return True
    except Exception as e:
        logger.error(f"Failed to delete message: {e}", exc_info=True)
        return False

def lambda_handler(event, context):
    logger.info("Lambda invoked to return eligible SQS message.")

    try:
        response = sqs.receive_message(
            QueueUrl=sqs_queue_url,
            AttributeNames=['All'],
            MaxNumberOfMessages=1,
            WaitTimeSeconds=5
        )
    except Exception as e:
        logger.error(f"Error receiving message from SQS: {e}", exc_info=True)
        return {'statusCode': 500, 'body': 'Error receiving message'}

    messages = response.get('Messages', [])
    if not messages:
        return {'statusCode': 204, 'body': 'No messages in queue'}

    message = messages[0]
    receipt_handle = message['ReceiptHandle']
    body = message['Body']
    attributes = message['Attributes']

    sent_timestamp_ms = int(attributes['SentTimestamp'])
    sent_timestamp = sent_timestamp_ms / 1000.0
    age_seconds = time.time() - sent_timestamp

    if age_seconds < 36:
        logger.info(f"Message too recent: {age_seconds / 60:.2f} minutes.")
        return {'statusCode': 204, 'body': 'No eligible message (age < 60 min)'}

    logger.info(f"Returning message (age: {age_seconds / 60:.2f} minutes). Deleting from queue.")

    delete_sqs_message(receipt_handle)

    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': body,
            'age_minutes': round(age_seconds / 60, 2)
        })
    }
