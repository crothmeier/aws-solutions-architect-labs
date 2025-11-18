import json
import boto3
import os
from datetime import datetime, timedelta

ce_client = boto3.client('ce', region_name='us-east-1')
sns_client = boto3.client('sns')

def lambda_handler(event, context):
    # Get last 7 days costs
    end_date = datetime.now().date()
    start_date = end_date - timedelta(days=7)

    try:
        # Get weekly cost and usage
        response = ce_client.get_cost_and_usage(
            TimePeriod={
                'Start': start_date.strftime('%Y-%m-%d'),
                'End': end_date.strftime('%Y-%m-%d')
            },
            Granularity='DAILY',
            Metrics=['BlendedCost'],
            GroupBy=[
                {'Type': 'DIMENSION', 'Key': 'SERVICE'}
            ]
        )

        # Calculate total and average
        total_cost = 0
        service_costs = {}

        for result in response.get('ResultsByTime', []):
            daily_cost = float(result['Total']['BlendedCost']['Amount'])
            total_cost += daily_cost

            for group in result.get('Groups', []):
                service = group['Keys'][0]
                cost = float(group['Metrics']['BlendedCost']['Amount'])
                service_costs[service] = service_costs.get(service, 0) + cost

        avg_daily_cost = total_cost / 7

        # Get top 10 services
        top_services = sorted(service_costs.items(), key=lambda x: x[1], reverse=True)[:10]
        service_list = [f"  {i+1}. {svc}: ${cost:.2f}" for i, (svc, cost) in enumerate(top_services)]

        # Get monthly forecast
        month_start = end_date.replace(day=1)
        if end_date.month == 12:
            month_end = end_date.replace(year=end_date.year + 1, month=1, day=1)
        else:
            month_end = end_date.replace(month=end_date.month + 1, day=1)

        forecast_response = ce_client.get_cost_forecast(
            TimePeriod={
                'Start': end_date.strftime('%Y-%m-%d'),
                'End': month_end.strftime('%Y-%m-%d')
            },
            Metric='BLENDED_COST',
            Granularity='MONTHLY'
        )

        forecast_cost = float(forecast_response['Total']['Amount'])

        # Create message
        message = f"""AWS Weekly Cost Summary

Period: {start_date.strftime('%Y-%m-%d')} to {end_date.strftime('%Y-%m-%d')}

Weekly Total: ${total_cost:.2f}
Average Daily Cost: ${avg_daily_cost:.2f}

Top 10 Services by Cost:
{chr(10).join(service_list)}

Month-to-Date Forecast: ${forecast_cost:.2f}

Cost Optimization Tips:
- Review unused resources and terminate them
- Consider Reserved Instances for steady workloads
- Enable S3 Intelligent-Tiering for infrequently accessed data
- Right-size EC2 instances based on utilization

This is an automated weekly summary from Lab 21 Cost Monitoring.
"""

        # Send SNS notification
        sns_client.publish(
            TopicArn=os.environ['SNS_TOPIC_ARN'],
            Subject=f'AWS Weekly Cost Summary - ${total_cost:.2f}',
            Message=message
        )

        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Weekly summary sent successfully',
                'total_cost': total_cost,
                'avg_daily_cost': avg_daily_cost
            })
        }

    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error: {str(e)}')
        }
