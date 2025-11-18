#!/usr/bin/env python3
"""
Cost Calculator for Lab 01: Basic VPC
Estimates monthly AWS costs for the lab resources
"""

import json
from datetime import datetime

class Lab01CostCalculator:
    """Calculate estimated costs for Lab 01 resources"""

    def __init__(self, region="us-east-1", hours_per_month=730):
        self.region = region
        self.hours_per_month = hours_per_month

        # Pricing (us-east-1, as of 2024)
        self.pricing = {
            "vpc": 0.00,  # Free
            "internet_gateway": 0.00,  # Free
            "subnet": 0.00,  # Free
            "route_table": 0.00,  # Free
            "security_group": 0.00,  # Free
            "ec2_t3_micro": 0.0104,  # per hour
            "ebs_gp3_storage": 0.08,  # per GB-month
            "data_transfer_out": 0.09,  # per GB (first 10TB)
            "data_transfer_in": 0.00,  # Free
        }

    def calculate_vpc_costs(self):
        """Calculate VPC-related costs"""
        return {
            "VPC": 0.00,
            "Internet Gateway": 0.00,
            "Subnets (4)": 0.00,
            "Route Tables": 0.00,
            "Security Groups": 0.00,
        }

    def calculate_ec2_costs(self, instance_count=2):
        """Calculate EC2 instance costs"""
        instance_cost_per_hour = self.pricing["ec2_t3_micro"]
        monthly_instance_cost = instance_cost_per_hour * self.hours_per_month

        return {
            "EC2 Instances": {
                "instance_type": "t3.micro",
                "count": instance_count,
                "hourly_rate": f"${instance_cost_per_hour:.4f}",
                "monthly_cost_per_instance": f"${monthly_instance_cost:.2f}",
                "total_monthly_cost": monthly_instance_cost * instance_count,
            }
        }

    def calculate_storage_costs(self, ebs_volume_gb=8, instance_count=2):
        """Calculate EBS storage costs"""
        storage_cost_per_gb = self.pricing["ebs_gp3_storage"]
        total_storage = ebs_volume_gb * instance_count
        monthly_storage_cost = total_storage * storage_cost_per_gb

        return {
            "EBS Storage": {
                "volume_type": "gp3",
                "volume_size_per_instance": f"{ebs_volume_gb} GB",
                "instance_count": instance_count,
                "total_storage": f"{total_storage} GB",
                "cost_per_gb": f"${storage_cost_per_gb:.4f}",
                "monthly_cost": monthly_storage_cost,
            }
        }

    def calculate_data_transfer_costs(self, gb_out_per_month=5):
        """Calculate data transfer costs"""
        data_transfer_cost = gb_out_per_month * self.pricing["data_transfer_out"]

        return {
            "Data Transfer": {
                "data_transfer_out": f"{gb_out_per_month} GB",
                "data_transfer_in": "Free",
                "cost_per_gb_out": f"${self.pricing['data_transfer_out']:.2f}",
                "monthly_cost": data_transfer_cost,
            }
        }

    def generate_cost_estimate(self):
        """Generate complete cost estimate"""
        vpc_costs = self.calculate_vpc_costs()
        ec2_costs = self.calculate_ec2_costs()
        storage_costs = self.calculate_storage_costs()
        data_transfer_costs = self.calculate_data_transfer_costs()

        # Calculate totals
        total_ec2 = ec2_costs["EC2 Instances"]["total_monthly_cost"]
        total_storage = storage_costs["EBS Storage"]["monthly_cost"]
        total_data_transfer = data_transfer_costs["Data Transfer"]["monthly_cost"]
        total_monthly = total_ec2 + total_storage + total_data_transfer

        # Hourly cost estimate
        hourly_cost = total_monthly / self.hours_per_month

        estimate = {
            "lab": "Lab 01: Basic VPC",
            "region": self.region,
            "calculation_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "assumptions": {
                "hours_per_month": self.hours_per_month,
                "instance_type": "t3.micro",
                "instance_count": 2,
                "ebs_volume_size": "8 GB per instance",
                "data_transfer_out": "5 GB per month",
            },
            "cost_breakdown": {
                "vpc_costs": vpc_costs,
                "ec2_costs": ec2_costs,
                "storage_costs": storage_costs,
                "data_transfer_costs": data_transfer_costs,
            },
            "summary": {
                "total_monthly_cost": f"${total_monthly:.2f}",
                "total_hourly_cost": f"${hourly_cost:.4f}",
                "total_daily_cost": f"${hourly_cost * 24:.2f}",
            },
            "notes": [
                "VPC components (VPC, Subnets, IGW, Route Tables, Security Groups) are free",
                "Costs assume resources running 24/7 for entire month",
                "First 10TB of data transfer out is $0.09/GB",
                "Data transfer in is free",
                "Prices are for us-east-1 region",
                "AWS Free Tier: 750 hours/month of t2.micro/t3.micro for first 12 months",
                "To minimize costs: Deploy only when studying, cleanup after use",
            ],
            "cost_optimization_tips": [
                "Use AWS Free Tier: 750 hours/month of t3.micro instances free for first year",
                "Deploy lab only when actively studying (few hours) instead of leaving running",
                "Estimated cost for 2-hour study session: $0.02-0.04",
                "Always run cleanup script after completing lab",
                "Consider using t4g.micro (ARM-based) for additional savings",
            ]
        }

        return estimate

def main():
    """Main function"""
    print("=" * 70)
    print("Lab 01: Basic VPC - Cost Estimator")
    print("=" * 70)
    print()

    calculator = Lab01CostCalculator()
    estimate = calculator.generate_cost_estimate()

    # Print formatted output
    print(f"Lab: {estimate['lab']}")
    print(f"Region: {estimate['region']}")
    print(f"Calculation Date: {estimate['calculation_date']}")
    print()

    print("ASSUMPTIONS:")
    print("-" * 70)
    for key, value in estimate['assumptions'].items():
        print(f"  {key.replace('_', ' ').title()}: {value}")
    print()

    print("COST BREAKDOWN:")
    print("-" * 70)

    # VPC Costs
    print("\n  VPC Components (FREE):")
    for component, cost in estimate['cost_breakdown']['vpc_costs'].items():
        print(f"    - {component}: ${cost:.2f}")

    # EC2 Costs
    print("\n  EC2 Instances:")
    ec2_info = estimate['cost_breakdown']['ec2_costs']['EC2 Instances']
    print(f"    - Instance Type: {ec2_info['instance_type']}")
    print(f"    - Count: {ec2_info['count']}")
    print(f"    - Hourly Rate: {ec2_info['hourly_rate']}")
    print(f"    - Monthly Cost per Instance: {ec2_info['monthly_cost_per_instance']}")
    print(f"    - Total Monthly Cost: ${ec2_info['total_monthly_cost']:.2f}")

    # Storage Costs
    print("\n  EBS Storage:")
    storage_info = estimate['cost_breakdown']['storage_costs']['EBS Storage']
    print(f"    - Volume Type: {storage_info['volume_type']}")
    print(f"    - Total Storage: {storage_info['total_storage']}")
    print(f"    - Cost per GB: {storage_info['cost_per_gb']}")
    print(f"    - Monthly Cost: ${storage_info['monthly_cost']:.2f}")

    # Data Transfer
    print("\n  Data Transfer:")
    dt_info = estimate['cost_breakdown']['data_transfer_costs']['Data Transfer']
    print(f"    - Data Out: {dt_info['data_transfer_out']}")
    print(f"    - Data In: {dt_info['data_transfer_in']}")
    print(f"    - Monthly Cost: ${dt_info['monthly_cost']:.2f}")

    print()
    print("COST SUMMARY:")
    print("=" * 70)
    print(f"  Hourly Cost:  {estimate['summary']['total_hourly_cost']}")
    print(f"  Daily Cost:   {estimate['summary']['total_daily_cost']}")
    print(f"  Monthly Cost: {estimate['summary']['total_monthly_cost']}")
    print("=" * 70)
    print()

    print("NOTES:")
    print("-" * 70)
    for note in estimate['notes']:
        print(f"  • {note}")
    print()

    print("COST OPTIMIZATION TIPS:")
    print("-" * 70)
    for tip in estimate['cost_optimization_tips']:
        print(f"  • {tip}")
    print()

    # Export to JSON
    with open('lab-01-cost-estimate.json', 'w') as f:
        json.dump(estimate, f, indent=2)
    print(f"Detailed estimate saved to: lab-01-cost-estimate.json")
    print()

if __name__ == "__main__":
    main()
