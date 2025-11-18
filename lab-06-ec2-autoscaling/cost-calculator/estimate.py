#!/usr/bin/env python3
"""
Lab 06: EC2 Auto Scaling - Cost Calculator
Estimates monthly costs for Auto Scaling infrastructure
"""

import argparse
from datetime import datetime


class CostCalculator:
    """Calculate AWS costs for Lab 06 resources"""

    def __init__(self, region='us-east-1'):
        self.region = region
        # Pricing as of 2024 (prices may vary by region)
        self.pricing = {
            'ec2': {
                't3.micro': 0.0104,    # per hour
                't3.small': 0.0208,    # per hour
                't3.medium': 0.0416,   # per hour
                't2.micro': 0.0116,    # per hour
                't2.small': 0.023,     # per hour
                'c5.large': 0.085,     # per hour
                'r5.large': 0.126,     # per hour
                'm5.large': 0.096,     # per hour
            },
            'data_transfer': 0.09,      # per GB (out to internet, first 10TB)
            'cloudwatch_alarm': 0.10,   # per alarm per month
            'cloudwatch_metric': 0.30,  # per custom metric per month
        }

    def calculate_ec2_cost(self, instance_type, instance_count, hours_per_month=730):
        """Calculate EC2 instance costs"""
        hourly_rate = self.pricing['ec2'].get(instance_type, 0.0104)
        monthly_cost = hourly_rate * instance_count * hours_per_month
        return monthly_cost

    def calculate_autoscaling_cost(self, instance_type, min_instances, max_instances,
                                   avg_instances, scale_out_hours=0):
        """
        Calculate Auto Scaling costs

        Args:
            instance_type: EC2 instance type
            min_instances: Minimum number of instances
            max_instances: Maximum number of instances
            avg_instances: Average number of instances (typically min_instances for most of time)
            scale_out_hours: Hours per month at max capacity
        """
        # Base cost (instances running at minimum capacity)
        base_hours = 730 - scale_out_hours
        base_cost = self.calculate_ec2_cost(instance_type, avg_instances, base_hours)

        # Additional cost during scale-out
        if scale_out_hours > 0:
            additional_instances = max_instances - avg_instances
            scaleout_cost = self.calculate_ec2_cost(instance_type, additional_instances, scale_out_hours)
        else:
            scaleout_cost = 0

        return base_cost + scaleout_cost

    def calculate_cloudwatch_cost(self, alarm_count, custom_metrics=0):
        """Calculate CloudWatch costs"""
        alarm_cost = alarm_count * self.pricing['cloudwatch_alarm']
        metric_cost = custom_metrics * self.pricing['cloudwatch_metric']
        return alarm_cost + metric_cost

    def calculate_data_transfer(self, gb_per_month):
        """Calculate data transfer costs"""
        # First 1 GB is free, then $0.09/GB for first 10TB
        if gb_per_month <= 1:
            return 0
        return (gb_per_month - 1) * self.pricing['data_transfer']

    def estimate_total_cost(self, instance_type='t3.micro', min_instances=2,
                           max_instances=6, avg_instances=2, scale_out_hours=10,
                           data_transfer_gb=5):
        """Estimate total monthly cost for Lab 06"""

        costs = {
            'EC2 Instances (baseline)': self.calculate_autoscaling_cost(
                instance_type, min_instances, max_instances, avg_instances, scale_out_hours
            ),
            'CloudWatch Alarms': self.calculate_cloudwatch_cost(alarm_count=2),
            'Data Transfer': self.calculate_data_transfer(data_transfer_gb),
            'Auto Scaling': 0,  # Auto Scaling service is free
            'VPC': 0,  # VPC is free
        }

        total = sum(costs.values())

        return costs, total


def print_cost_estimate(calculator, instance_type, min_instances, max_instances,
                       avg_instances, scale_out_hours, data_transfer_gb):
    """Print formatted cost estimate"""

    print("\n" + "="*70)
    print("AWS Lab 06: EC2 Auto Scaling - Cost Estimate")
    print("="*70)
    print(f"\nGenerated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"Region: {calculator.region}")

    print("\n" + "-"*70)
    print("CONFIGURATION")
    print("-"*70)
    print(f"Instance Type:           {instance_type}")
    print(f"Min Instances:           {min_instances}")
    print(f"Max Instances:           {max_instances}")
    print(f"Avg Instances:           {avg_instances}")
    print(f"Scale-out Hours/Month:   {scale_out_hours}")
    print(f"Data Transfer (GB):      {data_transfer_gb}")

    costs, total = calculator.estimate_total_cost(
        instance_type, min_instances, max_instances,
        avg_instances, scale_out_hours, data_transfer_gb
    )

    print("\n" + "-"*70)
    print("MONTHLY COST BREAKDOWN")
    print("-"*70)

    for service, cost in costs.items():
        if cost > 0:
            print(f"{service:<30} ${cost:>10.2f}")

    print("-"*70)
    print(f"{'TOTAL MONTHLY COST':<30} ${total:>10.2f}")
    print("="*70)

    # Cost optimization tips
    print("\n" + "-"*70)
    print("COST OPTIMIZATION TIPS")
    print("-"*70)
    print("1. Reserved Instances:    Save up to 72% for baseline capacity")
    print("2. Savings Plans:         Flexible commitment-based discounts")
    print("3. Spot Instances:        Save up to 90% for flexible workloads (see Lab 10)")
    print("4. Right-sizing:          Monitor CPU and adjust instance types")
    print("5. Scheduled Scaling:     Scale down during off-peak hours")

    # Annual estimate
    annual_cost = total * 12
    print("\n" + "-"*70)
    print("ANNUAL ESTIMATES")
    print("-"*70)
    print(f"On-Demand (current):      ${annual_cost:.2f}")
    print(f"With 1-year Reserved:     ${annual_cost * 0.60:.2f} (40% savings)")
    print(f"With 3-year Reserved:     ${annual_cost * 0.40:.2f} (60% savings)")
    print(f"With Spot Instances:      ${annual_cost * 0.30:.2f} (70% savings)")
    print("="*70 + "\n")

    # Comparison with different instance types
    print("\n" + "-"*70)
    print("COST COMPARISON: DIFFERENT INSTANCE TYPES (Avg 2 instances)")
    print("-"*70)
    for itype in ['t3.micro', 't3.small', 't3.medium', 't2.micro']:
        _, cost = calculator.estimate_total_cost(
            itype, min_instances, max_instances, avg_instances, scale_out_hours, data_transfer_gb
        )
        print(f"{itype:<15} ${cost:>8.2f}/month    ${cost * 12:>8.2f}/year")
    print("="*70 + "\n")


def main():
    parser = argparse.ArgumentParser(
        description='Calculate AWS costs for Lab 06: EC2 Auto Scaling'
    )
    parser.add_argument('--region', default='us-east-1',
                       help='AWS region (default: us-east-1)')
    parser.add_argument('--instance-type', default='t3.micro',
                       help='EC2 instance type (default: t3.micro)')
    parser.add_argument('--min-instances', type=int, default=2,
                       help='Minimum number of instances (default: 2)')
    parser.add_argument('--max-instances', type=int, default=6,
                       help='Maximum number of instances (default: 6)')
    parser.add_argument('--avg-instances', type=int, default=2,
                       help='Average number of instances (default: 2)')
    parser.add_argument('--scale-out-hours', type=int, default=10,
                       help='Hours per month at max capacity (default: 10)')
    parser.add_argument('--data-transfer-gb', type=float, default=5,
                       help='Data transfer out in GB (default: 5)')

    args = parser.parse_args()

    calculator = CostCalculator(region=args.region)
    print_cost_estimate(
        calculator,
        args.instance_type,
        args.min_instances,
        args.max_instances,
        args.avg_instances,
        args.scale_out_hours,
        args.data_transfer_gb
    )


if __name__ == '__main__':
    main()
