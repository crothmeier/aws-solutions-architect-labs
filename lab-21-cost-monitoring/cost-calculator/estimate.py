#!/usr/bin/env python3
"""
Cost Calculator for Lab 21: Cost Monitoring with AWS Cost Explorer and Budgets
Estimates monthly AWS costs for the lab resources
"""

import json
from datetime import datetime

class Lab21CostCalculator:
    """Calculate estimated costs for Lab 21 resources"""

    def __init__(self, region="us-east-1", hours_per_month=730):
        self.region = region
        self.hours_per_month = hours_per_month

        # Pricing (us-east-1, as of 2024)
        self.pricing = {
            "budgets_per_day": 0.02,  # $0.02 per budget per day
            "sns_request": 0.50,  # per million requests
            "sns_email": 0.00,  # Email notifications are free
            "cloudwatch_alarm": 0.10,  # per alarm per month
            "lambda_request": 0.20,  # per million requests
            "lambda_duration": 0.0000166667,  # per GB-second
            "cost_explorer_api": 0.01,  # per request after first 100 free
            "eventbridge_rule": 0.00,  # Free
            "cloudwatch_logs_ingestion": 0.50,  # per GB
            "cloudwatch_logs_storage": 0.03,  # per GB per month
        }

    def calculate_budget_costs(self, num_budgets=3):
        """Calculate AWS Budgets costs"""
        daily_cost = self.pricing["budgets_per_day"] * num_budgets
        monthly_cost = daily_cost * 30  # Approximate month

        return {
            "AWS Budgets": {
                "number_of_budgets": num_budgets,
                "cost_per_budget_per_day": f"${self.pricing['budgets_per_day']:.2f}",
                "daily_cost": f"${daily_cost:.2f}",
                "monthly_cost": monthly_cost,
            }
        }

    def calculate_cloudwatch_costs(self, num_alarms=3):
        """Calculate CloudWatch alarm costs"""
        monthly_cost = self.pricing["cloudwatch_alarm"] * num_alarms

        return {
            "CloudWatch Alarms": {
                "number_of_alarms": num_alarms,
                "cost_per_alarm": f"${self.pricing['cloudwatch_alarm']:.2f}",
                "monthly_cost": monthly_cost,
            }
        }

    def calculate_sns_costs(self, email_notifications_per_month=50):
        """Calculate SNS costs"""
        # Email notifications are free, but API requests cost money
        request_cost = (email_notifications_per_month / 1000000) * self.pricing["sns_request"]

        return {
            "SNS Notifications": {
                "email_notifications_per_month": email_notifications_per_month,
                "email_cost": "$0.00 (Free)",
                "api_request_cost": request_cost,
                "monthly_cost": request_cost,
            }
        }

    def calculate_lambda_costs(self, daily_invocations=2, weekly_invocations=1,
                               avg_duration_seconds=10, memory_mb=128):
        """Calculate Lambda function costs"""
        monthly_invocations = (daily_invocations * 30) + (weekly_invocations * 4)

        # Free tier: 1M requests, 400,000 GB-seconds per month
        free_tier_requests = 1000000
        free_tier_compute = 400000

        # Calculate billable requests (after free tier)
        billable_requests = max(0, monthly_invocations - free_tier_requests)
        request_cost = (billable_requests / 1000000) * self.pricing["lambda_request"]

        # Calculate compute costs
        gb_seconds = monthly_invocations * (memory_mb / 1024) * avg_duration_seconds
        billable_compute = max(0, gb_seconds - free_tier_compute)
        compute_cost = billable_compute * self.pricing["lambda_duration"]

        total_cost = request_cost + compute_cost

        return {
            "Lambda Functions": {
                "monthly_invocations": monthly_invocations,
                "memory_mb": memory_mb,
                "avg_duration_seconds": avg_duration_seconds,
                "total_gb_seconds": f"{gb_seconds:.2f}",
                "free_tier_usage": "Yes (covered by free tier)",
                "request_cost": f"${request_cost:.4f}",
                "compute_cost": f"${compute_cost:.4f}",
                "monthly_cost": total_cost,
            }
        }

    def calculate_cost_explorer_costs(self, api_calls_per_month=60):
        """Calculate Cost Explorer API costs"""
        # First 100 API calls per month are free
        free_tier_calls = 100
        billable_calls = max(0, api_calls_per_month - free_tier_calls)
        monthly_cost = billable_calls * self.pricing["cost_explorer_api"]

        return {
            "Cost Explorer API": {
                "api_calls_per_month": api_calls_per_month,
                "free_tier_calls": free_tier_calls,
                "billable_calls": billable_calls,
                "cost_per_request": f"${self.pricing['cost_explorer_api']:.2f}",
                "monthly_cost": monthly_cost,
            }
        }

    def calculate_cloudwatch_logs_costs(self, log_gb_per_month=0.1):
        """Calculate CloudWatch Logs costs"""
        ingestion_cost = log_gb_per_month * self.pricing["cloudwatch_logs_ingestion"]
        storage_cost = log_gb_per_month * self.pricing["cloudwatch_logs_storage"]
        monthly_cost = ingestion_cost + storage_cost

        return {
            "CloudWatch Logs": {
                "log_data_gb_per_month": log_gb_per_month,
                "ingestion_cost": f"${ingestion_cost:.4f}",
                "storage_cost": f"${storage_cost:.4f}",
                "monthly_cost": monthly_cost,
            }
        }

    def generate_cost_estimate(self):
        """Generate complete cost estimate"""
        budget_costs = self.calculate_budget_costs()
        cloudwatch_costs = self.calculate_cloudwatch_costs()
        sns_costs = self.calculate_sns_costs()
        lambda_costs = self.calculate_lambda_costs()
        ce_costs = self.calculate_cost_explorer_costs()
        logs_costs = self.calculate_cloudwatch_logs_costs()

        # Calculate totals
        total_budgets = budget_costs["AWS Budgets"]["monthly_cost"]
        total_cloudwatch = cloudwatch_costs["CloudWatch Alarms"]["monthly_cost"]
        total_sns = sns_costs["SNS Notifications"]["monthly_cost"]
        total_lambda = lambda_costs["Lambda Functions"]["monthly_cost"]
        total_ce = ce_costs["Cost Explorer API"]["monthly_cost"]
        total_logs = logs_costs["CloudWatch Logs"]["monthly_cost"]

        total_monthly = total_budgets + total_cloudwatch + total_sns + total_lambda + total_ce + total_logs

        # Hourly and daily costs
        hourly_cost = total_monthly / self.hours_per_month
        daily_cost = hourly_cost * 24

        estimate = {
            "lab": "Lab 21: Cost Monitoring with AWS Cost Explorer and Budgets",
            "region": self.region,
            "calculation_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "assumptions": {
                "hours_per_month": self.hours_per_month,
                "number_of_budgets": 3,
                "cloudwatch_alarms": 3,
                "sns_topics": 3,
                "lambda_functions": 2,
                "daily_lambda_invocations": 2,
                "weekly_lambda_invocations": 1,
                "email_notifications_per_month": 50,
                "cost_explorer_api_calls": 60,
            },
            "cost_breakdown": {
                "budget_costs": budget_costs,
                "cloudwatch_costs": cloudwatch_costs,
                "sns_costs": sns_costs,
                "lambda_costs": lambda_costs,
                "cost_explorer_costs": ce_costs,
                "logs_costs": logs_costs,
            },
            "summary": {
                "total_monthly_cost": f"${total_monthly:.2f}",
                "total_daily_cost": f"${daily_cost:.4f}",
                "total_hourly_cost": f"${hourly_cost:.6f}",
            },
            "free_tier_benefits": [
                "Lambda: 1M requests + 400,000 GB-seconds per month FREE",
                "CloudWatch Logs: 5GB ingestion + 5GB storage per month FREE",
                "Cost Explorer: First 100 API requests per month FREE",
                "SNS: Email notifications are FREE",
                "EventBridge: Standard rules are FREE",
            ],
            "notes": [
                "AWS Budgets cost $0.02 per budget per day (~$0.60/month each)",
                "CloudWatch alarms cost $0.10 per alarm per month",
                "Lambda functions typically covered by Free Tier for this lab",
                "SNS email notifications are free (only API calls charged)",
                "Cost Explorer first 100 requests/month are free",
                "Prices are for us-east-1 region",
                "Actual costs depend on usage patterns and frequency of notifications",
            ],
            "cost_optimization_tips": [
                "This lab's costs are already optimized for monitoring",
                "Consider consolidating budgets if you have many",
                "Use forecasted alerts to catch trends early",
                "Lambda Free Tier covers normal usage for these functions",
                "Cost Explorer API calls should stay within free tier",
                "Consider deleting resources after completing the lab",
                "Expected monthly cost: $2-5 for active monitoring",
            ]
        }

        return estimate

def main():
    """Main function"""
    print("=" * 80)
    print("Lab 21: Cost Monitoring - Cost Estimator")
    print("=" * 80)
    print()

    calculator = Lab21CostCalculator()
    estimate = calculator.generate_cost_estimate()

    # Print formatted output
    print(f"Lab: {estimate['lab']}")
    print(f"Region: {estimate['region']}")
    print(f"Calculation Date: {estimate['calculation_date']}")
    print()

    print("ASSUMPTIONS:")
    print("-" * 80)
    for key, value in estimate['assumptions'].items():
        print(f"  {key.replace('_', ' ').title()}: {value}")
    print()

    print("COST BREAKDOWN:")
    print("-" * 80)

    # AWS Budgets
    print("\n  AWS Budgets:")
    budget_info = estimate['cost_breakdown']['budget_costs']['AWS Budgets']
    print(f"    - Number of Budgets: {budget_info['number_of_budgets']}")
    print(f"    - Cost per Budget per Day: {budget_info['cost_per_budget_per_day']}")
    print(f"    - Daily Cost: {budget_info['daily_cost']}")
    print(f"    - Monthly Cost: ${budget_info['monthly_cost']:.2f}")

    # CloudWatch Alarms
    print("\n  CloudWatch Alarms:")
    cw_info = estimate['cost_breakdown']['cloudwatch_costs']['CloudWatch Alarms']
    print(f"    - Number of Alarms: {cw_info['number_of_alarms']}")
    print(f"    - Cost per Alarm: {cw_info['cost_per_alarm']}")
    print(f"    - Monthly Cost: ${cw_info['monthly_cost']:.2f}")

    # SNS
    print("\n  SNS Notifications:")
    sns_info = estimate['cost_breakdown']['sns_costs']['SNS Notifications']
    print(f"    - Email Notifications/Month: {sns_info['email_notifications_per_month']}")
    print(f"    - Email Cost: {sns_info['email_cost']}")
    print(f"    - Monthly Cost: ${sns_info['monthly_cost']:.4f}")

    # Lambda
    print("\n  Lambda Functions:")
    lambda_info = estimate['cost_breakdown']['lambda_costs']['Lambda Functions']
    print(f"    - Monthly Invocations: {lambda_info['monthly_invocations']}")
    print(f"    - Memory: {lambda_info['memory_mb']} MB")
    print(f"    - Free Tier: {lambda_info['free_tier_usage']}")
    print(f"    - Monthly Cost: ${lambda_info['monthly_cost']:.4f}")

    # Cost Explorer API
    print("\n  Cost Explorer API:")
    ce_info = estimate['cost_breakdown']['cost_explorer_costs']['Cost Explorer API']
    print(f"    - API Calls/Month: {ce_info['api_calls_per_month']}")
    print(f"    - Billable Calls: {ce_info['billable_calls']}")
    print(f"    - Monthly Cost: ${ce_info['monthly_cost']:.2f}")

    # CloudWatch Logs
    print("\n  CloudWatch Logs:")
    logs_info = estimate['cost_breakdown']['logs_costs']['CloudWatch Logs']
    print(f"    - Log Data: {logs_info['log_data_gb_per_month']} GB/month")
    print(f"    - Monthly Cost: ${logs_info['monthly_cost']:.4f}")

    print()
    print("COST SUMMARY:")
    print("=" * 80)
    print(f"  Hourly Cost:  {estimate['summary']['total_hourly_cost']}")
    print(f"  Daily Cost:   {estimate['summary']['total_daily_cost']}")
    print(f"  Monthly Cost: {estimate['summary']['total_monthly_cost']}")
    print("=" * 80)
    print()

    print("FREE TIER BENEFITS:")
    print("-" * 80)
    for benefit in estimate['free_tier_benefits']:
        print(f"  ✓ {benefit}")
    print()

    print("NOTES:")
    print("-" * 80)
    for note in estimate['notes']:
        print(f"  • {note}")
    print()

    print("COST OPTIMIZATION TIPS:")
    print("-" * 80)
    for tip in estimate['cost_optimization_tips']:
        print(f"  • {tip}")
    print()

    # Export to JSON
    with open('lab-21-cost-estimate.json', 'w') as f:
        json.dump(estimate, f, indent=2)
    print(f"Detailed estimate saved to: lab-21-cost-estimate.json")
    print()

if __name__ == "__main__":
    main()
