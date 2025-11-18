#!/usr/bin/env python3
"""Cost Calculator for Lab 17: Lambda with S3 Event Triggers and DynamoDB"""

import argparse

class Lab17CostCalculator:
    # AWS Pricing (US East 1)
    S3_STORAGE = 0.023  # per GB-month
    S3_PUT_REQUEST = 0.005 / 1000  # per request
    S3_GET_REQUEST = 0.0004 / 1000  # per request
    LAMBDA_REQUEST = 0.20 / 1_000_000
    LAMBDA_GB_SECOND = 0.0000166667
    DYNAMODB_WRITE = 1.25 / 1_000_000
    DYNAMODB_READ = 0.25 / 1_000_000
    DYNAMODB_STORAGE = 0.25  # per GB-month
    SQS_REQUEST = 0.40 / 1_000_000
    SNS_PUBLISH = 0.50 / 1_000_000

    def __init__(self, tier="light"):
        self.tier = tier
        self.params = self._get_params()

    def _get_params(self):
        tiers = {
            "light": {
                "s3_storage_gb": 10,
                "files_uploaded": 1000,
                "lambda_executions": 1000,
                "avg_duration_ms": 500,
                "memory_mb": 512,
                "dynamodb_writes": 1000,
                "dynamodb_reads": 3000,
                "dlq_messages": 10,
            },
            "medium": {
                "s3_storage_gb": 100,
                "files_uploaded": 50000,
                "lambda_executions": 50000,
                "avg_duration_ms": 800,
                "memory_mb": 512,
                "dynamodb_writes": 50000,
                "dynamodb_reads": 150000,
                "dlq_messages": 500,
            },
            "heavy": {
                "s3_storage_gb": 1000,
                "files_uploaded": 500000,
                "lambda_executions": 500000,
                "avg_duration_ms": 1000,
                "memory_mb": 1024,
                "dynamodb_writes": 500000,
                "dynamodb_reads": 1500000,
                "dlq_messages": 5000,
            },
        }
        return tiers.get(self.tier, tiers["light"])

    def calculate(self):
        p = self.params

        # S3 costs
        s3_storage = p["s3_storage_gb"] * self.S3_STORAGE
        s3_put = p["files_uploaded"] * self.S3_PUT_REQUEST
        s3_get = p["files_uploaded"] * 2 * self.S3_GET_REQUEST  # Lambda reads + copies
        s3_total = s3_storage + s3_put + s3_get

        # Lambda costs
        lambda_requests = max(0, p["lambda_executions"] - 1_000_000) * self.LAMBDA_REQUEST
        gb_seconds = p["lambda_executions"] * (p["avg_duration_ms"] / 1000) * (p["memory_mb"] / 1024)
        lambda_compute = max(0, gb_seconds - 400_000) * self.LAMBDA_GB_SECOND
        lambda_total = lambda_requests + lambda_compute

        # DynamoDB costs
        dynamodb_write = p["dynamodb_writes"] * self.DYNAMODB_WRITE
        dynamodb_read = p["dynamodb_reads"] * self.DYNAMODB_READ
        dynamodb_storage = (p["s3_storage_gb"] * 0.1) * self.DYNAMODB_STORAGE  # Metadata is smaller
        dynamodb_total = dynamodb_write + dynamodb_read + dynamodb_storage

        # SQS/SNS costs
        sqs_cost = p["dlq_messages"] * self.SQS_REQUEST
        sns_cost = p["dlq_messages"] * self.SNS_PUBLISH
        messaging_total = sqs_cost + sns_cost

        total = s3_total + lambda_total + dynamodb_total + messaging_total

        print("=" * 80)
        print(f"AWS Cost Estimation - Lab 17: Lambda + S3 + DynamoDB")
        print(f"Usage Tier: {self.tier.upper()}")
        print("=" * 80)
        print()
        print(f"S3 Costs:")
        print(f"  Storage ({p['s3_storage_gb']} GB):        ${s3_storage:.2f}")
        print(f"  PUT requests:           ${s3_put:.2f}")
        print(f"  GET requests:           ${s3_get:.2f}")
        print(f"  Total S3:               ${s3_total:.2f}/month")
        print()
        print(f"Lambda Costs:")
        print(f"  Executions:             {p['lambda_executions']:,}")
        print(f"  Request cost:           ${lambda_requests:.4f}")
        print(f"  Compute cost:           ${lambda_compute:.4f}")
        print(f"  Total Lambda:           ${lambda_total:.2f}/month")
        print()
        print(f"DynamoDB Costs:")
        print(f"  Write requests:         ${dynamodb_write:.4f}")
        print(f"  Read requests:          ${dynamodb_read:.4f}")
        print(f"  Storage:                ${dynamodb_storage:.4f}")
        print(f"  Total DynamoDB:         ${dynamodb_total:.2f}/month")
        print()
        print(f"Messaging (SQS/SNS):      ${messaging_total:.2f}/month")
        print()
        print("=" * 80)
        print(f"TOTAL ESTIMATED COST:     ${total:.2f}/month (${total * 12:.2f}/year)")
        print("=" * 80)
        print()
        print("Cost Optimization Tips:")
        print("  1. Use S3 Lifecycle policies to transition to cheaper storage classes")
        print("  2. Enable S3 Intelligent-Tiering for automatic cost optimization")
        print("  3. Optimize Lambda memory settings based on actual usage")
        print("  4. Use DynamoDB on-demand for variable workloads")
        print("  5. Set CloudWatch Logs retention to reduce costs")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Calculate costs for Lab 17")
    parser.add_argument("--tier", choices=["light", "medium", "heavy"], default="light")
    args = parser.parse_args()

    calc = Lab17CostCalculator(tier=args.tier)
    calc.calculate()
