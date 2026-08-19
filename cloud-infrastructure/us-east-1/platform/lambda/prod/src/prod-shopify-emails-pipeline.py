import json
import os
import logging
import boto3
import time

logger = logging.getLogger()
logger.setLevel(logging.INFO)

sqs_queue_url = os.environ.get('SQS_QUEUE_URL')
# N8N_WEBHOOK_URL not needed - n8n invokes this Lambda directly and receives response

if not sqs_queue_url:
    logger.error("FATAL: SQS_QUEUE_URL environment variable not set.")
    raise ValueError("Missing SQS_QUEUE_URL configuration")

sqs = boto3.client('sqs')

def delete_sqs_message(receipt_handle):
    try:
        logger.info(f"Deleting message with ReceiptHandle ending in: ...{receipt_handle[-10:]}")
        sqs.delete_message(QueueUrl=sqs_queue_url, ReceiptHandle=receipt_handle)
        return True
    except Exception as e:
        logger.error(f"Failed to delete message: {e}", exc_info=True)
        return False

# Functions removed - n8n invokes Lambda directly, no webhook needed

def change_message_visibility(receipt_handle, visibility_timeout):
    """Altera a visibilidade de uma mensagem SQS"""
    try:
        sqs.change_message_visibility(
            QueueUrl=sqs_queue_url,
            ReceiptHandle=receipt_handle,
            VisibilityTimeout=visibility_timeout
        )
        logger.info(f"Changed visibility for message ending in: ...{receipt_handle[-10:]}")
        return True
    except Exception as e:
        logger.error(f"Failed to change message visibility: {e}", exc_info=True)
        return False

def lambda_handler(event, context):
    logger.info("Lambda invoked to return eligible SQS messages (batch).")

    try:
        response = sqs.receive_message(
            QueueUrl=sqs_queue_url,
            AttributeNames=['All'],
            MaxNumberOfMessages=10,
            WaitTimeSeconds=2  # Reduzido para dar mais tempo ao processamento
        )
    except Exception as e:
        logger.error(f"Error receiving message from SQS: {e}", exc_info=True)
        return {'statusCode': 500, 'body': 'Error receiving messages'}

    messages = response.get('Messages', [])
    if not messages:
        return {'statusCode': 204, 'body': 'No messages in queue'}

    processed = []
    skipped = []
    to_delete = []  # Mensagens para deletar após sucesso

    now = time.time()
    threshold_seconds = 2

    # Primeiro, identificar mensagens elegíveis
    for message in messages:
        receipt_handle = message['ReceiptHandle']
        body = message['Body']
        attributes = message['Attributes']

        sent_timestamp_ms = int(attributes['SentTimestamp'])
        sent_timestamp = sent_timestamp_ms / 1000.0
        age_seconds = now - sent_timestamp

        if age_seconds >= threshold_seconds:
            # Elegível para processamento
            processed.append({
                'message': body,
                'age_minutes': round(age_seconds / 60, 2),
                'receipt_handle': receipt_handle  # Manter para deletar depois
            })
            to_delete.append(receipt_handle)
        else:
            # Não elegível ainda - calcular tempo restante para atingir 9 horas
            remaining_seconds = threshold_seconds - age_seconds
            # Adicionar 10 minutos de buffer para evitar processamento muito próximo
            visibility_timeout = int(remaining_seconds) + 600
            
            # Não permitir visibility timeout maior que 12 horas (43200 segundos - limite do SQS)
            visibility_timeout = min(visibility_timeout, 43200)
            
            # Alterar visibilidade da mensagem para que só seja processada quando elegível
            change_message_visibility(receipt_handle, visibility_timeout)
            
            skipped.append({
                'message': body,
                'age_minutes': round(age_seconds / 60, 2),
                'will_be_visible_in_minutes': round(visibility_timeout / 60, 2)
            })

    if not processed:
        return {
            'statusCode': 204, 
            'body': json.dumps({
                'message': 'No eligible messages (age < 9 hours)',
                'skipped': skipped
            })
        }

    # Preparar dados para retorno (sem receipt_handle na resposta)
    messages_for_n8n = [{'message': p['message'], 'age_minutes': p['age_minutes']} for p in processed]
    
    # n8n invokes this Lambda directly and will receive the data in the response
    # Delete processed messages from SQS
    deleted_count = 0
    for receipt_handle in to_delete:
        if delete_sqs_message(receipt_handle):
            deleted_count += 1
    
    logger.info(f"Successfully processed and deleted {deleted_count}/{len(to_delete)} messages")
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'processed': messages_for_n8n,
            'skipped': skipped,
            'deleted_count': deleted_count
        })
    }