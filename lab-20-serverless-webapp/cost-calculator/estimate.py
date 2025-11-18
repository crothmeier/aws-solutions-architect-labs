#!/usr/bin/env python3
"""Cost Calculator for Lab 20: Complete Serverless Web Application"""

import argparse

class Lab20CostCalculator:
    # AWS Pricing (US East 1)
    CLOUDFRONT_REQUEST = 0.0075 / 10000  # per 10,000 requests
    CLOUDFRONT_DATA = 0.085  # per GB
    API_GW_REQUESTS = 3.50 / 1_000_000
    LAMBDA_REQUESTS = 0.20 / 1_000_000
    LAMBDA_GB_SECOND = 0.0000166667
    DYNAMODB_WRITE = 1.25 / 1_000_000
    DYNAMODB_READ = 0.25 / 1_000_000
    DYNAMODB_STORAGE = 0.25  # per GB
    COGNITO_MAU = 0.0055  # per MAU after 50K free
    S3_STORAGE = 0.023  # per GB

    def calculate(self, tier="light"):
        params = {
            "light": {
                "users": 100,
                "api_requests": 10000,
                "lambda_exec": 10000,
                "cloudfront_requests": 50000,
                "data_transfer_gb": 5,
                "storage_gb": 1
            },
            "medium": {
                "users": 1000,
                "api_requests": 500000,
                "lambda_exec": 500000,
                "cloudfront_requests": 2000000,
                "data_transfer_gb": 50,
                "storage_gb": 10
            },
            "heavy": {
                "users": 10000,
                "api_requests": 5000000,
                "lambda_exec": 5000000,
                "cloudfront_requests": 20000000,
                "data_transfer_gb": 500,
                "storage_gb": 100
            }
        }[tier]

        # CloudFront
        cf_requests = params["cloudfront_requests"] * self.CLOUDFRONT_REQUEST
        cf_data = params["data_transfer_gb"] * self.CLOUDFRONT_DATA
        cloudfront_total = cf_requests + cf_data

        # API Gateway (1M free)
        api_cost = max(0, params["api_requests"] - 1_000_000) * self.API_GW_REQUESTS

        # Lambda (1M requests, 400K GB-seconds free)
        lambda_requests = max(0, params["lambda_exec"] - 1_000_000) * self.LAMBDA_REQUESTS
        gb_seconds = params["lambda_exec"] * 0.2 * (256/1024)  # 200ms, 256MB
        lambda_compute = max(0, gb_seconds - 400_000) * self.LAMBDA_GB_SECOND
        lambda_total = lambda_requests + lambda_compute

        # DynamoDB (estimate 20% writes, 80% reads)
        dynamo_writes = params["api_requests"] * 0.2 * self.DYNAMODB_WRITE
        dynamo_reads = params["api_requests"] * 0.8 * self.DYNAMODB_READ
        dynamo_storage = params["storage_gb"] * self.DYNAMODB_STORAGE
        dynamodb_total = dynamo_writes + dynamo_reads + dynamo_storage

        # Cognito (50K MAU free)
        cognito_cost = max(0, params["users"] - 50000) * self.COGNITO_MAU

        # S3
        s3_cost = params["storage_gb"] * self.S3_STORAGE

        total = cloudfront_total + api_cost + lambda_total + dynamodb_total + cognito_cost + s3_cost

        print("=" * 70)
        print(f"Lab 20 Cost Estimate - Complete Serverless Web App ({tier.upper()})")
        print("=" * 70)
        print(f"\nCloudFront:")
        print(f"  Requests:       ${cf_requests:.2f}")
        print(f"  Data Transfer:  ${cf_data:.2f}")
        print(f"  Total:          ${cloudfront_total:.2f}")
        print(f"\nAPI Gateway:      ${api_cost:.2f}")
        print(f"\nLambda:")
        print(f"  Requests:       ${lambda_requests:.4f}")
        print(f"  Compute:        ${lambda_compute:.4f}")
        print(f"  Total:          ${lambda_total:.2f}")
        print(f"\nDynamoDB:")
        print(f"  Writes:         ${dynamo_writes:.4f}")
        print(f"  Reads:          ${dynamo_reads:.4f}")
        print(f"  Storage:        ${dynamo_storage:.2f}")
        print(f"  Total:          ${dynamodb_total:.2f}")
        print(f"\nCognito:          ${cognito_cost:.2f}")
        print(f"S3 Storage:       ${s3_cost:.2f}")
        print("\n" + "=" * 70)
        print(f"TOTAL MONTHLY:    ${total:.2f}")
        print(f"TOTAL ANNUAL:     ${total * 12:.2f}")
        print("=" * 70)
        print("\nOptimization Tips:")
        print("  - Use CloudFront caching to reduce API calls")
        print("  - Optimize Lambda memory for cost/performance")
        print("  - Use DynamoDB on-demand for variable workloads")
        print("  - Enable S3 Intelligent-Tiering")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--tier", choices=["light", "medium", "heavy"], default="light")
    calc = Lab20CostCalculator()
    calc.calculate(parser.parse_args().tier)
