import json
import boto3
import os
from datetime import datetime, timedelta

ce_client = boto3.client('ce', region_name='us-east-1')
sns_client = boto3.client('sns')

def lambda_handler(event, context):
    # Get yesterday's costs
    end_date = datetime.now().date()
    start_date = end_date - timedelta(days=1)

    try:
        # Get cost and usage
        response = ce_client.get_cost_and_usage(
            TimePeriod={
                'Start': start_date.strftime('%Y-%m-%d'),
                'End': end_date.strftime('%Y-%m-%d')
            },
            Granularity='DAILY',
            Metrics=['BlendedCost', 'UnblendedCost'],
            GroupBy=[
                {'Type': 'DIMENSION', 'Key': 'SERVICE'}
            ]
        )

        # Parse results
        results = response.get('ResultsByTime', [])
        if results:
            result = results[0]
            total_cost = float(result['Total']['BlendedCost']['Amount'])

            # Get top 5 services
            services = []
            for group in result.get('Groups', [])[:5]:
                service = group['Keys'][0]
                cost = float(group['Metrics']['BlendedCost']['Amount'])
                if cost > 0.01:
                    services.append(f"  - {service}: ${cost:.2f}")

            # Get forecast for next 7 days
            forecast_end = end_date + timedelta(days=7)
            forecast_response = ce_client.get_cost_forecast(
                TimePeriod={
                    'Start': end_date.strftime('%Y-%m-%d'),
                    'End': forecast_end.strftime('%Y-%m-%d')
                },
                Metric='BLENDED_COST',
                Granularity='MONTHLY'
            )

            forecast_cost = float(forecast_response['Total']['Amount'])

            # Create message
            message = f"""AWS Daily Cost Report

Date: {start_date.strftime('%Y-%m-%d')}

Total Daily Cost: ${total_cost:.2f}

Top Services:
{chr(10).join(services) if services else '  No significant costs'}

7-Day Forecast: ${forecast_cost:.2f}

This is an automated report from Lab 21 Cost Monitoring.
"""

            # Send SNS notification
            sns_client.publish(
                TopicArn=os.environ['SNS_TOPIC_ARN'],
                Subject=f'AWS Daily Cost Report - ${total_cost:.2f}',
                Message=message
            )

            return {
                'statusCode': 200,
                'body': json.dumps({
                    'message': 'Cost report sent successfully',
                    'total_cost': total_cost
                })
            }
        else:
            return {
                'statusCode': 200,
                'body': json.dumps('No cost data available')
            }

    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps(f'Error: {str(e)}')
        }
