import boto3
import datetime
import requests
import os

# Get Slack webhook URL from environment variable
SLACK_WEBHOOK_URL = os.environ.get('SLACK_WEBHOOK_URL', '')

def get_costs_for_period(start_date, end_date):
    """Retrieve AWS costs for a specific period grouped by service."""
    client = boto3.client('ce')

    response = client.get_cost_and_usage(
        TimePeriod={
            'Start': start_date.strftime('%Y-%m-%d'),
            'End': end_date.strftime('%Y-%m-%d')
        },
        Granularity='DAILY',
        Metrics=['AmortizedCost'],
        GroupBy=[{'Type': 'DIMENSION', 'Key': 'SERVICE'}],
        Filter={
            'Not': {
                'Dimensions': {
                    'Key': 'RECORD_TYPE',
                    'Values': ['Credit']
                }
            }
        }
    )

    return response['ResultsByTime']

def calculate_total_cost_by_service_weekly(costs):
    """Calculate total cost per service over the full 7-day period."""
    service_costs = {}
    for day in costs:
        for group in day['Groups']:
            service = group['Keys'][0]
            cost = float(group['Metrics']['AmortizedCost']['Amount'])
            service_costs[service] = service_costs.get(service, 0) + cost
    return service_costs

def get_top_service_changes(current_week, previous_week):
    """Compare the weekly service costs between the current and previous weeks."""
    all_services = set(current_week.keys()).union(previous_week.keys())
    changes = []

    for service in all_services:
        current_cost = current_week.get(service, 0)
        previous_cost = previous_week.get(service, 0)
        change = current_cost - previous_cost
        change_percentage = (change / previous_cost * 100) if previous_cost > 0 else 100
        if previous_cost > 5 or current_cost > 5:
            changes.append((service, current_cost, previous_cost, change, change_percentage))
    changes.sort(key=lambda x: abs(x[3]), reverse=True)
    return changes[:5]

def get_top_services_by_cost(current_week):
    """Retrieve the top 5 services by cost in the current week."""
    sorted_services = sorted(current_week.items(), key=lambda x: x[1], reverse=True)
    return sorted_services[:5]

def format_cost_report(current_week_cost, previous_week_cost, top_changes, top_services, current_month_cost, previous_month_cost, today):
    """Format the cost data for Slack message with a clean and minimal emoji style."""
    change = current_week_cost - previous_week_cost
    change_percentage = (change / previous_week_cost) * 100 if previous_week_cost > 0 else 0

    report = "*AWS relatório custos (Últimos 7 dias - créditos excluídos)*\n"
    report += f"💵 *Semana atual*: ${current_week_cost:.2f}\n"
    report += f"📆 *Semana passada*: ${previous_week_cost:.2f}\n"
    report += f"📊 *Variação*: ${change:.2f} ({change_percentage:.2f}%)\n"

    if change > 0:
        report += ":small_red_triangle: *Custos aumentaram*\n\n"
    elif change < 0:
        report += ":arrow_down: Custos diminuíram*\n\n"
    else:
        report += "🔸 *Sem grandes mudanças*\n\n"

    report += "*Top 5 variação em custos:*\n"
    for service, current, previous, change, percent in top_changes:
        emoji = ":small_red_triangle:" if change > 0 else ":arrow_down:" if change < 0 else "🔸"
        report += (
            f"{emoji} *{service}*: ${current:.2f} "
            f"(era ${previous:.2f}, {percent:.2f}% )\n"
        )

    report += "\n*Top 5 serviços com maiores custos:*\n"
    for service, cost in top_services:
        report += f"💰 *{service}*: ${cost:.2f}\n"

    # Add month-to-date costs
    month_change = current_month_cost - previous_month_cost
    month_change_percentage = (month_change / previous_month_cost * 100) if previous_month_cost > 0 else 0

    today = datetime.date.today()
    report += f"\n*Custos mês até hoje ({today.strftime('%d/%m/%Y')}):*\n"
    report += f"🗓️ *Mês atual*: ${current_month_cost:.2f}\n"
    report += f"📆 *Mês anterior (até mesma data)*: ${previous_month_cost:.2f}\n"
    report += f"📊 *Variação*: ${month_change:.2f} ({month_change_percentage:.2f}%)\n"

    # Add a link to the Cost Explorer
    report += "\n🔗 <https://console.aws.amazon.com/cost-management/home|Mais detalhes no Cost Explorer>"

    return report

def send_to_slack(message):
    """Send the formatted message to Slack."""
    if not SLACK_WEBHOOK_URL:
        print("Error: No Slack webhook URL provided")
        return

    payload = {"attachments":[{"text": message, "color": "#7CD197", "title": "AWS relatório custos (Últimos 7 dias - créditos excluídos)",}]}
    headers = {'Content-Type': 'application/json'}
    response = requests.post(SLACK_WEBHOOK_URL, json=payload, headers=headers)

    if response.status_code != 200:
        raise ValueError(f"Request to Slack returned an error: {response.status_code}, {response.text}")

def main():
    try:
        # Current week
        end_date = datetime.date.today()
        start_date = end_date - datetime.timedelta(days=7)
        current_week_costs = get_costs_for_period(start_date, end_date)
        current_week_totals = calculate_total_cost_by_service_weekly(current_week_costs)

        # Previous week
        previous_end_date = start_date
        previous_start_date = previous_end_date - datetime.timedelta(days=7)
        previous_week_costs = get_costs_for_period(previous_start_date, previous_end_date)
        previous_week_totals = calculate_total_cost_by_service_weekly(previous_week_costs)

        # Total costs for each week
        current_week_total = sum(current_week_totals.values())
        previous_week_total = sum(previous_week_totals.values())

        # Compare service changes
        top_changes = get_top_service_changes(current_week_totals, previous_week_totals)

        # Get top 5 services by cost for the current week
        top_services = get_top_services_by_cost(current_week_totals)

        # Month-to-date costs
        today = datetime.date.today()
        current_month_start = today.replace(day=1)
        previous_month_end = current_month_start - datetime.timedelta(days=1)
        previous_month_start = previous_month_end.replace(day=1)

        current_month_costs = get_costs_for_period(current_month_start, today)
        previous_month_costs = get_costs_for_period(previous_month_start, previous_month_start + datetime.timedelta(days=today.day - 1))

        current_month_total = sum(
            float(group['Metrics']['AmortizedCost']['Amount'])
            for day in current_month_costs
            for group in day['Groups']
        )
        previous_month_total = sum(
            float(group['Metrics']['AmortizedCost']['Amount'])
            for day in previous_month_costs
            for group in day['Groups']
        )

        # Generate report
        report = format_cost_report(current_week_total, previous_week_total, top_changes, top_services, current_month_total, previous_month_total, today)
        send_to_slack(report)
        print("AWS Cost Report sent to Slack.")
    except Exception as e:
        print(f"Error: {e}")

def lambda_handler(event, context):
    main()
    return True