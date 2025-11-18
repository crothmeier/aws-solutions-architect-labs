#!/usr/bin/env python3
"""
Cost Calculator for Lab 16: Lambda Functions with API Gateway

This script estimates the monthly cost of running the serverless infrastructure
including Lambda functions, API Gateway, DynamoDB, and SNS.

AWS Pricing (as of 2024, US East 1):
- Lambda: $0.20 per 1M requests, $0.0000166667 per GB-second
- API Gateway: $3.50 per million REST API calls
- DynamoDB: $1.25 per million write requests, $0.25 per million read requests
- SNS: $0.50 per million publishes
- CloudWatch Logs: $0.50 per GB ingested
- Data Transfer: $0.09 per GB (out to internet)
"""

import argparse
from typing import Dict, Tuple


class CostCalculator:
    """Calculate AWS costs for Lab 16 serverless infrastructure"""

    # AWS Pricing (US East 1)
    LAMBDA_REQUEST_COST = 0.20 / 1_000_000  # per request
    LAMBDA_GB_SECOND_COST = 0.0000166667  # per GB-second
    LAMBDA_FREE_REQUESTS = 1_000_000  # per month
    LAMBDA_FREE_GB_SECONDS = 400_000  # per month

    API_GATEWAY_COST = 3.50 / 1_000_000  # per request
    API_GATEWAY_FREE = 1_000_000  # first million free (first 12 months)

    DYNAMODB_WRITE_COST = 1.25 / 1_000_000  # per write request
    DYNAMODB_READ_COST = 0.25 / 1_000_000  # per read request
    DYNAMODB_STORAGE_COST = 0.25  # per GB-month
    DYNAMODB_FREE_WRITES = 25  # units (25 WCU)
    DYNAMODB_FREE_READS = 25  # units (25 RCU)
    DYNAMODB_FREE_STORAGE = 25  # GB

    SNS_PUBLISH_COST = 0.50 / 1_000_000  # per publish
    SNS_FREE_REQUESTS = 1_000  # first 1000 free

    CLOUDWATCH_LOGS_COST = 0.50  # per GB ingested
    CLOUDWATCH_FREE_GB = 5  # GB per month

    DATA_TRANSFER_COST = 0.09  # per GB out to internet

    def __init__(self, usage_tier: str = "light"):
        """
        Initialize calculator with usage tier

        Args:
            usage_tier: One of 'light', 'medium', 'heavy'
        """
        self.usage_tier = usage_tier
        self.usage_params = self._get_usage_params()

    def _get_usage_params(self) -> Dict:
        """Get usage parameters based on tier"""
        tiers = {
            "light": {
                "api_requests": 10_000,  # per month
                "lambda_executions": 10_000,
                "avg_duration_ms": 200,
                "memory_mb": 256,
                "dynamodb_writes": 5_000,
                "dynamodb_reads": 15_000,
                "storage_gb": 1,
                "sns_messages": 1_000,
                "log_gb": 0.5,
                "data_transfer_gb": 1,
            },
            "medium": {
                "api_requests": 500_000,
                "lambda_executions": 500_000,
                "avg_duration_ms": 300,
                "memory_mb": 512,
                "dynamodb_writes": 250_000,
                "dynamodb_reads": 750_000,
                "storage_gb": 10,
                "sns_messages": 50_000,
                "log_gb": 5,
                "data_transfer_gb": 10,
            },
            "heavy": {
                "api_requests": 5_000_000,
                "lambda_executions": 5_000_000,
                "avg_duration_ms": 500,
                "memory_mb": 1024,
                "dynamodb_writes": 2_500_000,
                "dynamodb_reads": 7_500_000,
                "storage_gb": 50,
                "sns_messages": 500_000,
                "log_gb": 20,
                "data_transfer_gb": 50,
            },
        }
        return tiers.get(self.usage_tier, tiers["light"])

    def calculate_lambda_cost(self) -> Tuple[float, Dict]:
        """Calculate Lambda costs"""
        params = self.usage_params

        # Request cost
        billable_requests = max(0, params["lambda_executions"] - self.LAMBDA_FREE_REQUESTS)
        request_cost = billable_requests * self.LAMBDA_REQUEST_COST

        # Compute cost (GB-seconds)
        duration_seconds = params["avg_duration_ms"] / 1000
        memory_gb = params["memory_mb"] / 1024
        gb_seconds = params["lambda_executions"] * duration_seconds * memory_gb

        billable_gb_seconds = max(0, gb_seconds - self.LAMBDA_FREE_GB_SECONDS)
        compute_cost = billable_gb_seconds * self.LAMBDA_GB_SECOND_COST

        total_cost = request_cost + compute_cost

        details = {
            "executions": params["lambda_executions"],
            "request_cost": request_cost,
            "compute_cost": compute_cost,
            "gb_seconds": gb_seconds,
            "billable_gb_seconds": billable_gb_seconds,
        }

        return total_cost, details

    def calculate_api_gateway_cost(self) -> Tuple[float, Dict]:
        """Calculate API Gateway costs"""
        params = self.usage_params

        # Free tier typically applies only to new accounts for 12 months
        # For this calculator, we'll include it but note it
        billable_requests = max(0, params["api_requests"] - self.API_GATEWAY_FREE)
        cost = billable_requests * self.API_GATEWAY_COST

        details = {
            "requests": params["api_requests"],
            "billable_requests": billable_requests,
            "free_tier_note": "First 1M requests free for 12 months (new accounts)",
        }

        return cost, details

    def calculate_dynamodb_cost(self) -> Tuple[float, Dict]:
        """Calculate DynamoDB costs"""
        params = self.usage_params

        # On-demand pricing
        write_cost = params["dynamodb_writes"] * self.DYNAMODB_WRITE_COST
        read_cost = params["dynamodb_reads"] * self.DYNAMODB_READ_COST

        # Storage cost
        billable_storage = max(0, params["storage_gb"] - self.DYNAMODB_FREE_STORAGE)
        storage_cost = billable_storage * self.DYNAMODB_STORAGE_COST

        total_cost = write_cost + read_cost + storage_cost

        details = {
            "writes": params["dynamodb_writes"],
            "reads": params["dynamodb_reads"],
            "storage_gb": params["storage_gb"],
            "write_cost": write_cost,
            "read_cost": read_cost,
            "storage_cost": storage_cost,
        }

        return total_cost, details

    def calculate_sns_cost(self) -> Tuple[float, Dict]:
        """Calculate SNS costs"""
        params = self.usage_params

        billable_messages = max(0, params["sns_messages"] - self.SNS_FREE_REQUESTS)
        cost = billable_messages * self.SNS_PUBLISH_COST

        details = {
            "messages": params["sns_messages"],
            "billable_messages": billable_messages,
        }

        return cost, details

    def calculate_cloudwatch_cost(self) -> Tuple[float, Dict]:
        """Calculate CloudWatch Logs costs"""
        params = self.usage_params

        billable_gb = max(0, params["log_gb"] - self.CLOUDWATCH_FREE_GB)
        cost = billable_gb * self.CLOUDWATCH_LOGS_COST

        details = {
            "log_gb": params["log_gb"],
            "billable_gb": billable_gb,
        }

        return cost, details

    def calculate_data_transfer_cost(self) -> Tuple[float, Dict]:
        """Calculate data transfer costs"""
        params = self.usage_params

        # First 1 GB per month is free
        billable_gb = max(0, params["data_transfer_gb"] - 1)
        cost = billable_gb * self.DATA_TRANSFER_COST

        details = {
            "data_transfer_gb": params["data_transfer_gb"],
            "billable_gb": billable_gb,
        }

        return cost, details

    def generate_report(self) -> None:
        """Generate and print cost estimation report"""
        print("=" * 80)
        print(f"AWS Cost Estimation Report - Lab 16: Lambda + API Gateway")
        print(f"Usage Tier: {self.usage_tier.upper()}")
        print("=" * 80)
        print()

        # Calculate all costs
        lambda_cost, lambda_details = self.calculate_lambda_cost()
        api_cost, api_details = self.calculate_api_gateway_cost()
        dynamodb_cost, dynamodb_details = self.calculate_dynamodb_cost()
        sns_cost, sns_details = self.calculate_sns_cost()
        cloudwatch_cost, cloudwatch_details = self.calculate_cloudwatch_cost()
        data_transfer_cost, data_transfer_details = self.calculate_data_transfer_cost()

        # Lambda
        print("AWS Lambda")
        print("-" * 80)
        print(f"  Executions:        {lambda_details['executions']:,}")
        print(f"  GB-seconds:        {lambda_details['gb_seconds']:,.2f}")
        print(f"  Request cost:      ${lambda_details['request_cost']:.4f}")
        print(f"  Compute cost:      ${lambda_details['compute_cost']:.4f}")
        print(f"  Total Lambda:      ${lambda_cost:.2f}/month")
        print()

        # API Gateway
        print("API Gateway")
        print("-" * 80)
        print(f"  Requests:          {api_details['requests']:,}")
        print(f"  Total API Gateway: ${api_cost:.2f}/month")
        print(f"  Note: {api_details['free_tier_note']}")
        print()

        # DynamoDB
        print("DynamoDB")
        print("-" * 80)
        print(f"  Write requests:    {dynamodb_details['writes']:,}")
        print(f"  Read requests:     {dynamodb_details['reads']:,}")
        print(f"  Storage:           {dynamodb_details['storage_gb']} GB")
        print(f"  Write cost:        ${dynamodb_details['write_cost']:.4f}")
        print(f"  Read cost:         ${dynamodb_details['read_cost']:.4f}")
        print(f"  Storage cost:      ${dynamodb_details['storage_cost']:.4f}")
        print(f"  Total DynamoDB:    ${dynamodb_cost:.2f}/month")
        print()

        # SNS
        print("SNS")
        print("-" * 80)
        print(f"  Messages:          {sns_details['messages']:,}")
        print(f"  Total SNS:         ${sns_cost:.2f}/month")
        print()

        # CloudWatch Logs
        print("CloudWatch Logs")
        print("-" * 80)
        print(f"  Log data:          {cloudwatch_details['log_gb']:.2f} GB")
        print(f"  Total CloudWatch:  ${cloudwatch_cost:.2f}/month")
        print()

        # Data Transfer
        print("Data Transfer")
        print("-" * 80)
        print(f"  Transfer out:      {data_transfer_details['data_transfer_gb']:.2f} GB")
        print(f"  Total Transfer:    ${data_transfer_cost:.2f}/month")
        print()

        # Total
        total_monthly = (
            lambda_cost
            + api_cost
            + dynamodb_cost
            + sns_cost
            + cloudwatch_cost
            + data_transfer_cost
        )

        print("=" * 80)
        print(f"TOTAL ESTIMATED COST: ${total_monthly:.2f}/month")
        print(f"                      ${total_monthly * 12:.2f}/year")
        print("=" * 80)
        print()

        # Breakdown
        print("Cost Breakdown:")
        print(f"  Lambda:            {lambda_cost/total_monthly*100:5.1f}%  (${lambda_cost:.2f})")
        print(
            f"  API Gateway:       {api_cost/total_monthly*100:5.1f}%  (${api_cost:.2f})"
        )
        print(
            f"  DynamoDB:          {dynamodb_cost/total_monthly*100:5.1f}%  (${dynamodb_cost:.2f})"
        )
        print(f"  SNS:               {sns_cost/total_monthly*100:5.1f}%  (${sns_cost:.2f})")
        print(
            f"  CloudWatch:        {cloudwatch_cost/total_monthly*100:5.1f}%  (${cloudwatch_cost:.2f})"
        )
        print(
            f"  Data Transfer:     {data_transfer_cost/total_monthly*100:5.1f}%  (${data_transfer_cost:.2f})"
        )
        print()

        # Optimization tips
        print("Cost Optimization Tips:")
        print("-" * 80)
        print("  1. Use Lambda provisioned concurrency only for critical functions")
        print("  2. Implement API Gateway caching to reduce Lambda invocations")
        print("  3. Use DynamoDB on-demand for variable workloads (already included)")
        print("  4. Monitor and set CloudWatch Logs retention policies")
        print("  5. Optimize Lambda memory settings based on actual usage")
        print("  6. Use API Gateway request throttling to prevent unexpected costs")
        print("  7. Compress responses to reduce data transfer costs")
        print("  8. Consider reserved capacity for predictable workloads")
        print()


def main():
    """Main function"""
    parser = argparse.ArgumentParser(
        description="Calculate AWS costs for Lab 16: Lambda + API Gateway"
    )
    parser.add_argument(
        "--tier",
        choices=["light", "medium", "heavy"],
        default="light",
        help="Usage tier (default: light)",
    )

    args = parser.parse_args()

    calculator = CostCalculator(usage_tier=args.tier)
    calculator.generate_report()


if __name__ == "__main__":
    main()
