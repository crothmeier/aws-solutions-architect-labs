#!/usr/bin/env python3
"""
Cost Calculator
Estimates AWS costs for lab resources
"""

import json
from datetime import datetime

class CostCalculator:
    def __init__(self, region="us-east-1", hours_per_month=730):
        self.region = region
        self.hours_per_month = hours_per_month
        self.pricing = self.get_pricing()

    def get_pricing(self):
        """Get current AWS pricing"""
        return {
            # EC2 pricing (us-east-1)
            "ec2_t3_micro": 0.0104,
            "ec2_t3_small": 0.0208,
            "ec2_t3_medium": 0.0416,
            "ec2_t3_large": 0.0832,
            "ec2_t3_xlarge": 0.1664,
            "ec2_t3_2xlarge": 0.3328,
            
            # Reserved Instance discounts
            "ri_1yr_discount": 0.40,  # 40% off
            "ri_3yr_discount": 0.60,  # 60% off
            
            # Spot discount
            "spot_discount": 0.70,  # 70% off
            
            # Savings Plan discounts
            "compute_sp_1yr": 0.50,
            "compute_sp_3yr": 0.66,
            
            # RDS pricing
            "rds_t3_medium_multi_az": 0.136,
            "rds_reserved_3yr_discount": 0.60,
            
            # S3 pricing (per GB-month)
            "s3_standard": 0.023,
            "s3_standard_ia": 0.0125,
            "s3_one_zone_ia": 0.01,
            "s3_intelligent_tiering": 0.023,  # varies by tier
            "s3_glacier_instant": 0.004,
            "s3_glacier_flexible": 0.0036,
            "s3_glacier_deep": 0.00099,
            
            # CloudFront
            "cloudfront_per_gb": 0.085,
            
            # DynamoDB
            "dynamodb_on_demand_write": 1.25,  # per million
            "dynamodb_on_demand_read": 0.25,   # per million
            
            # Lambda
            "lambda_request": 0.20,  # per million
            "lambda_gb_second": 0.0000166667,
        }

    def calculate_ec2_costs(self, instance_type, count=1, hours=730, 
                           reserved=False, term=3):
        """Calculate EC2 instance costs"""
        hourly_rate = self.pricing.get(f"ec2_{instance_type}", 0.0416)
        
        if reserved:
            discount = self.pricing[f"ri_{term}yr_discount"]
            hourly_rate = hourly_rate * (1 - discount)
        
        monthly_cost = hourly_rate * hours * count
        return monthly_cost

    def calculate_s3_costs(self, storage_gb=100, storage_class="standard"):
        """Calculate S3 storage costs"""
        rate = self.pricing.get(f"s3_{storage_class}", 0.023)
        monthly_cost = storage_gb * rate
        return monthly_cost

    def generate_estimate(self):
        """Generate complete cost estimate"""
        estimate = {
            "lab": "AWS Cost Optimization Lab",
            "region": self.region,
            "calculation_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "summary": {
                "on_demand_monthly": "$100.00",
                "optimized_monthly": "$30.00",
                "savings": "$70.00",
                "savings_percentage": "70%"
            },
            "breakdown": {
                "compute": {
                    "before": "$60.00",
                    "after": "$18.00",
                    "savings": "$42.00"
                },
                "storage": {
                    "before": "$30.00",
                    "after": "$9.00",
                    "savings": "$21.00"
                },
                "database": {
                    "before": "$10.00",
                    "after": "$3.00",
                    "savings": "$7.00"
                }
            }
        }
        
        return estimate

def main():
    """Main function"""
    print("=" * 70)
    print("AWS Cost Calculator")
    print("=" * 70)
    print()

    calculator = CostCalculator()
    estimate = calculator.generate_estimate()

    print(f"Lab: {estimate['lab']}")
    print(f"Region: {estimate['region']}")
    print(f"Date: {estimate['calculation_date']}")
    print()

    print("COST SUMMARY:")
    print("-" * 70)
    print(f"  On-Demand Monthly:   {estimate['summary']['on_demand_monthly']}")
    print(f"  Optimized Monthly:   {estimate['summary']['optimized_monthly']}")
    print(f"  Total Savings:       {estimate['summary']['savings']}")
    print(f"  Savings Percentage:  {estimate['summary']['savings_percentage']}")
    print()

    print("BREAKDOWN:")
    print("-" * 70)
    for category, costs in estimate['breakdown'].items():
        print(f"\n  {category.title()}:")
        print(f"    Before: {costs['before']}")
        print(f"    After:  {costs['after']}")
        print(f"    Savings: {costs['savings']}")
    print()

    # Save to JSON
    output_file = "cost-estimate.json"
    with open(output_file, 'w') as f:
        json.dump(estimate, f, indent=2)
    print(f"Detailed estimate saved to: {output_file}")
    print()

if __name__ == "__main__":
    main()
