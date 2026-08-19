import json
import os
import requests
import urllib.parse

def region_name_to_code(region_name):
    """Convert AWS region display name to proper region code."""
    region_mappings = {
        'US East (N. Virginia)': 'us-east-1',
        'US East (Ohio)': 'us-east-2', 
        'US West (N. California)': 'us-west-1',
        'US West (Oregon)': 'us-west-2',
        'Europe (Ireland)': 'eu-west-1',
        'Europe (London)': 'eu-west-2',
        'Europe (Paris)': 'eu-west-3',
        'Europe (Frankfurt)': 'eu-central-1',
        'Europe (Stockholm)': 'eu-north-1',
        'Asia Pacific (Tokyo)': 'ap-northeast-1',
        'Asia Pacific (Seoul)': 'ap-northeast-2',
        'Asia Pacific (Singapore)': 'ap-southeast-1',
        'Asia Pacific (Sydney)': 'ap-southeast-2',
        'Asia Pacific (Mumbai)': 'ap-south-1',
        'Canada (Central)': 'ca-central-1',
        'South America (São Paulo)': 'sa-east-1'
    }
    
    # If region is already in code format, return as is
    if region_name in region_mappings.values():
        return region_name
    
    # Try to map display name to code
    return region_mappings.get(region_name, region_name.lower().replace(' ', '-').replace('(', '').replace(')', '').replace('.', ''))

def parse_backup_event(event):
    """Parses the AWS Backup event and creates the Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        message = sns_record['Message']
        subject = sns_record.get('Subject', 'AWS Backup Notification')

        # Extract details
        resource_arn = message.split('Resource ARN : ')[1].split('.')[0]
        backup_job_id = message.split('BackupJob ID : ')[1].split(' ')[0]
        status_message = message.split('Status Message : ')[1]

        # Extract region from TopicArn (e.g., arn:aws:sns:us-east-1:...)
        topic_arn = sns_record.get("TopicArn", "")
        region = topic_arn.split(":")[3] if ":" in topic_arn else "unknown-region"

        # Construct the AWS Backup job link
        backup_job_link = f"https://console.aws.amazon.com/backup/home?region={region}#jobs/backup/{backup_job_id}"

        # Create the Telegram message with HTML formatting
        telegram_message = f"""
🔴 <b>{subject}</b>

<b>Resource ARN:</b> <code>{resource_arn}</code>
<b>Backup Job ID:</b> <code>{backup_job_id}</code>
<b>Status Message:</b> {status_message}
<b>Region:</b> {region}

<a href="{backup_job_link}">View Backup Job in AWS Console</a>
        """.strip()

        return telegram_message
    except Exception as e:
        print(f"Error parsing backup event: {e}")
        return None

def parse_budget_event(event):
    """Parses the AWS Budget event and creates the Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        message = sns_record['Message']
        subject = sns_record.get('Subject', 'AWS Budget Notification')

        # Extract details from the message
        budget_details = {}
        for line in message.split("\n"):
            if ":" in line:
                key, value = line.split(":", 1)
                budget_details[key.strip()] = value.strip()

        # Create the Telegram message with HTML formatting
        telegram_message = f"""
🟠 <b>{subject}</b>

<b>Budget:</b> {budget_details.get('Budget Name', 'Unknown')}
<b>Budget Type:</b> {budget_details.get("Budget Type", "Unknown")}
<b>Budgeted Amount:</b> {budget_details.get("Budgeted Amount", "Unknown")}
<b>Alert Type:</b> {budget_details.get("Alert Type", "Unknown")}
<b>Alert Threshold:</b> {budget_details.get("Alert Threshold", "Unknown")}
<b>Forecasted Amount:</b> {budget_details.get("FORECASTED Amount", "Unknown")}
<b>Account ID:</b> <code>{budget_details.get('AWS Account', 'Unknown')}</code>

<a href="https://console.aws.amazon.com/billing/home?region=us-east-1#/budgets">View Budget in AWS Console</a>
        """.strip()

        return telegram_message
    except Exception as e:
        print(f"Error parsing budget event: {e}")
        return None

def parse_cloudwatch_alarm_event(event):
    """Parses AWS CloudWatch alarm event and creates a Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        
        # Extract and parse the 'Message' field
        message = sns_record['Message']
        alarm_data = json.loads(message)  # Parse JSON string in 'Message'

        # Extract relevant fields
        alarm_name = alarm_data.get("AlarmName", "Unknown Alarm")
        description = alarm_data.get("AlarmDescription", "No description provided.")
        state_value = alarm_data.get("NewStateValue", "Unknown State")
        old_state_value = alarm_data.get("OldStateValue", "Unknown")
        reason = alarm_data.get("NewStateReason", "No reason provided.")
        region = alarm_data.get("Region", "Unknown Region")
        metric_name = alarm_data.get("Trigger", {}).get("MetricName", "Unknown Metric")
        namespace = alarm_data.get("Trigger", {}).get("Namespace", "Unknown Namespace")
        dimensions = alarm_data.get("Trigger", {}).get("Dimensions", [])
        dimension_values = ", ".join(f"{d['name']}={d['value']}" for d in dimensions) if dimensions else "None"
        
        # Determine emoji based on state
        if state_value == "OK":
            status_emoji = "✅"
        elif state_value == "ALARM":
            status_emoji = "🚨"
        elif state_value == "INSUFFICIENT_DATA":
            status_emoji = "⚠️"
        else:
            status_emoji = "❓"

        # Create state change description
        state_change_info = f"{status_emoji} {old_state_value} → {state_value}"

        # Convert region name to AWS region code
        region_code = region_name_to_code(region)
        
        # Construct the AWS Console link
        console_link = f"https://console.aws.amazon.com/cloudwatch/home?region={region_code}#alarmsV2:alarm/{urllib.parse.quote(alarm_name)}"

        # Create the Telegram message with HTML formatting
        telegram_message = f"""
{status_emoji} <b>CloudWatch Alarm: {alarm_name}</b>

{state_change_info}
<i>{description}</i>

<b>Current State:</b> {status_emoji} {state_value}
<b>Previous State:</b> {old_state_value}
<b>Reason:</b> {reason}
<b>Metric:</b> <code>{namespace}/{metric_name}</code>
<b>Region:</b> {region}
<b>Dimensions:</b> {dimension_values if dimension_values != "None" else "No dimensions"}

<a href="{console_link}">View in CloudWatch Console</a>
        """.strip()

        return telegram_message
    except json.JSONDecodeError as e:
        print(f"JSON decoding failed for 'Message': {e}")
        error_message = f"""
🔴 <b>CloudWatch Alarm Parsing Error</b>

Failed to decode the CloudWatch alarm message.

<b>Error:</b> <code>{str(e)}</code>
<b>Raw Message:</b> <code>{sns_record.get('Message', 'None')}</code>
        """.strip()
        return error_message
    except Exception as e:
        print(f"Error parsing CloudWatch alarm event: {e}")
        error_message = f"""
🔴 <b>CloudWatch Alarm Parsing Error</b>

An error occurred while parsing the CloudWatch alarm event.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message

def send_telegram_notification(message):
    """Sends the message to Telegram."""
    bot_token = os.getenv("TELEGRAM_BOT_TOKEN")
    chat_id = os.getenv("TELEGRAM_CHAT_ID")
    
    if not bot_token:
        print("Environment variable TELEGRAM_BOT_TOKEN is not set.")
        return

    if not chat_id:
        print("Environment variable TELEGRAM_CHAT_ID is not set.")
        return

    if not message:
        print("No valid message to send to Telegram.")
        return

    try:
        url = f"https://api.telegram.org/bot{bot_token}/sendMessage"
        payload = {
            "chat_id": chat_id,
            "text": message,
            "parse_mode": "HTML",
            "disable_web_page_preview": False
        }
        
        response = requests.post(url, json=payload)
        response.raise_for_status()
        print(f"Notification sent to Telegram: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"Failed to send Telegram notification: {e}")

def parse_alb_alarm_event(event):
    """Parses an AWS CloudWatch ALB alarm event and creates a Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        
        # Extract and parse the 'Message' field
        message = sns_record['Message']
        alarm_data = json.loads(message)  # Parse JSON string in 'Message'

        # Extract relevant fields
        alarm_name = alarm_data.get("AlarmName", "Unknown Alarm")
        description = alarm_data.get("AlarmDescription", "No description provided.")
        state_value = alarm_data.get("NewStateValue", "Unknown State")
        state_reason = alarm_data.get("NewStateReason", "No reason provided.")
        region = alarm_data.get("Region", "Unknown Region")
        metric_name = alarm_data.get("Trigger", {}).get("MetricName", "Unknown Metric")
        namespace = alarm_data.get("Trigger", {}).get("Namespace", "Unknown Namespace")
        threshold = alarm_data.get("Trigger", {}).get("Threshold", "Unknown Threshold")
        dimensions = alarm_data.get("Trigger", {}).get("Dimensions", [])
        dimension_values = ", ".join(
            f"{d['name']}={d['value']}" for d in dimensions
        ) if dimensions else "None"

        # Determine emoji based on state
        status_emoji = "⚠️" if state_value != "OK" else "✅"

        # Convert region name to AWS region code and construct console link
        region_code = region_name_to_code(region)
        console_link = f"https://console.aws.amazon.com/cloudwatch/home?region={region_code}#alarmsV2:alarm/{urllib.parse.quote(alarm_name)}"

        # Create the Telegram message with HTML formatting
        telegram_message = f"""
{status_emoji} <b>ALB Alarm: {alarm_name}</b>

<i>{description}</i>

<b>Alarm State:</b> {state_value}
<b>Reason:</b> {state_reason}
<b>Metric:</b> <code>{namespace}/{metric_name}</code>
<b>Threshold:</b> {threshold}
<b>Region:</b> {region}
<b>Dimensions:</b> {dimension_values}

<a href="{console_link}">View in CloudWatch Console</a>
        """.strip()

        return telegram_message
    except json.JSONDecodeError as e:
        print(f"JSON decoding failed for 'Message': {e}")
        error_message = f"""
🔴 <b>ALB Alarm Parsing Error</b>

Failed to decode the ALB alarm message.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message
    except Exception as e:
        print(f"Error parsing ALB alarm event: {e}")
        error_message = f"""
🔴 <b>ALB Alarm Parsing Error</b>

An error occurred while parsing the ALB alarm event.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message

def parse_rds_setup_notification(event):
    """Parses an AWS RDS setup/subscription notification and creates a Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        message = sns_record['Message']
        subject = sns_record.get('Subject', 'RDS Setup Notification')
        topic_arn = sns_record.get('TopicArn', '')
        
        # Extract topic name from ARN
        topic_name = topic_arn.split(':')[-1] if ':' in topic_arn else 'Unknown Topic'
        
        # Create the Telegram message with HTML formatting
        telegram_message = f"""
ℹ️ <b>RDS Event Subscription Setup</b>

<i>{message}</i>

<b>Subject:</b> {subject}
<b>Topic:</b> <code>{topic_name}</code>
<b>Topic ARN:</b> <code>{topic_arn}</code>

This is a confirmation that RDS event notifications have been set up successfully.
        """.strip()

        return telegram_message
    except Exception as e:
        print(f"Error parsing RDS setup notification: {e}")
        error_message = f"""
🔴 <b>RDS Setup Notification Error</b>

An error occurred while parsing the RDS setup notification.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message

def parse_rds_notification(event):
    """Parses an AWS RDS notification event and creates a Telegram message."""
    try:
        sns_record = event['Records'][0]['Sns']
        
        # Extract and parse the 'Message' field
        message = sns_record['Message']
        rds_data = json.loads(message)  # Parse JSON string in 'Message'

        # Extract relevant fields
        event_source = rds_data.get("Event Source", "Unknown Source")
        event_time = rds_data.get("Event Time", "Unknown Time")
        source_id = rds_data.get("Source ID", "Unknown Source ID")
        source_arn = rds_data.get("Source ARN", "Unknown ARN")
        event_message = rds_data.get("Event Message", "No message provided.")
        identifier_link = rds_data.get("Identifier Link", "")
        tags = rds_data.get("Tags", {})
        
        # Format tags as a string
        tags_str = ", ".join(f"{k}: {v}" for k, v in tags.items()) if tags else "None"

        # Create the Telegram message with HTML formatting
        telegram_message = f"""
🔴 <b>RDS Notification: {source_id}</b>

<i>{event_message}</i>

<b>Event Source:</b> {event_source}
<b>Event Time:</b> {event_time}
<b>Source ID:</b> <code>{source_id}</code>
<b>Source ARN:</b> <code>{source_arn}</code>
<b>Tags:</b> {tags_str}
        """.strip()

        if identifier_link:
            telegram_message += f"\n\n<a href=\"{identifier_link}\">View RDS Instance in AWS Console</a>"

        return telegram_message
    except json.JSONDecodeError as e:
        print(f"JSON decoding failed for 'Message': {e}")
        error_message = f"""
🔴 <b>RDS Notification Parsing Error</b>

Failed to decode the RDS notification message.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message
    except Exception as e:
        print(f"Error parsing RDS notification event: {e}")
        error_message = f"""
🔴 <b>RDS Notification Parsing Error</b>

An error occurred while parsing the RDS notification event.

<b>Error:</b> <code>{str(e)}</code>
        """.strip()
        return error_message

def lambda_handler(event, context=None):
    """AWS Lambda handler."""
    print("Event received:", event)

    # Check if event has the expected SNS structure
    if 'Records' not in event:
        print("ERROR: Event does not contain 'Records' key. This function expects SNS events.")
        print(f"Received event structure: {list(event.keys())}")
        return {
            "statusCode": 400,
            "body": json.dumps({
                "error": "Invalid event structure. Expected SNS event with 'Records' key.",
                "received_keys": list(event.keys())
            })
        }
    
    if not event['Records'] or len(event['Records']) == 0:
        print("ERROR: No records found in event.")
        return {
            "statusCode": 400,
            "body": json.dumps({"error": "No records found in event."})
        }
    
    if 'Sns' not in event['Records'][0]:
        print("ERROR: First record does not contain 'Sns' key.")
        return {
            "statusCode": 400,
            "body": json.dumps({"error": "Record does not contain SNS data."})
        }

    sns_record = event['Records'][0]['Sns']
    subject = sns_record.get('Subject', '').lower()
    message = sns_record.get('Message', '')
    telegram_message = None

    # Try to detect CloudWatch alarm by parsing message content
    def is_cloudwatch_alarm(message_text):
        try:
            msg_data = json.loads(message_text)
            # Check for CloudWatch alarm specific fields
            return ('AlarmName' in msg_data and 
                    'NewStateValue' in msg_data and 
                    'AlarmArn' in msg_data and 
                    'Trigger' in msg_data)
        except (json.JSONDecodeError, TypeError):
            return False

    # Determine notification type and parse accordingly
    if "backup" in subject:
        telegram_message = parse_backup_event(event)
    elif "budget" in subject:
        telegram_message = parse_budget_event(event)
    elif "db" in subject:
        # This is for CloudWatch alarms related to database metrics (CPU, memory, etc.)
        telegram_message = parse_cloudwatch_alarm_event(event)
    elif "rds notification" in subject:
        # This is for RDS Event Subscription notifications
        try:
            msg_data = json.loads(message)
            if "Event Source" in msg_data and msg_data["Event Source"] == "db-instance":
                telegram_message = parse_rds_notification(event)
            else:
                telegram_message = parse_cloudwatch_alarm_event(event)
        except json.JSONDecodeError:
            # Handle plain text RDS setup notifications
            if "will attempt to send you event notifications" in message.lower():
                telegram_message = parse_rds_setup_notification(event)
            else:
                # If we can't parse as JSON, use the default cloudwatch alarm parser
                telegram_message = parse_cloudwatch_alarm_event(event)
    elif "alarm" in subject or "ok:" in subject or "insufficient_data:" in subject or is_cloudwatch_alarm(message):
        # Enhanced CloudWatch alarm detection
        if ("alb" in subject or "httpcode" in subject) and not is_cloudwatch_alarm(message):
            telegram_message = parse_alb_alarm_event(event)
        else:
            telegram_message = parse_cloudwatch_alarm_event(event)
    else:
        # Handle unhandled event types with a generic notification
        print("Unhandled event type.")
        telegram_message = f"""
🟡 <b>Unhandled Notification</b>

An unhandled event type was received.

<b>Subject:</b> {subject or "Unknown"}
<b>Message:</b> <code>{message}</code>
        """.strip()

    # Send the notification
    if telegram_message:
        send_telegram_notification(telegram_message)

    return {
        "statusCode": 200,
        "body": json.dumps("Notification processed.")
    }