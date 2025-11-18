#!/usr/bin/env python3
"""Lab 07: ALB with ASG - Cost Calculator"""

import argparse
from datetime import datetime

class CostCalculator:
    def __init__(self, region='us-east-1'):
        self.region = region
        self.pricing = {
            'alb_base': 0.0225,  # per hour
            'lcu': 0.008,        # per LCU-hour
            'ec2': {
                't3.micro': 0.0104,
                't3.small': 0.0208,
                't3.medium': 0.0416,
            },
            'data_transfer': 0.09,
        }

    def calculate_alb_cost(self, lcu_hours=1):
        """Calculate ALB cost (base + LCU)"""
        base_monthly = self.pricing['alb_base'] * 730
        lcu_monthly = self.pricing['lcu'] * lcu_hours * 730
        return base_monthly + lcu_monthly

    def calculate_ec2_cost(self, instance_type, count, hours=730):
        return self.pricing['ec2'].get(instance_type, 0.0104) * count * hours

    def estimate_total(self, instance_type='t3.micro', instance_count=2, lcu_hours=1):
        costs = {
            'ALB (base + LCU)': self.calculate_alb_cost(lcu_hours),
            'EC2 Instances': self.calculate_ec2_cost(instance_type, instance_count),
            'Data Transfer': 2.0,  # estimate
        }
        return costs, sum(costs.values())

def print_estimate(calc, instance_type, instance_count, lcu_hours):
    print("\n" + "="*70)
    print("Lab 07: ALB with Auto Scaling - Cost Estimate")
    print("="*70)
    print(f"\nGenerated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"\nConfiguration:")
    print(f"  Instance Type: {instance_type}")
    print(f"  Instance Count: {instance_count}")
    print(f"  LCU Hours: {lcu_hours}")

    costs, total = calc.estimate_total(instance_type, instance_count, lcu_hours)

    print("\n" + "-"*70)
    print("Monthly Cost Breakdown:")
    print("-"*70)
    for service, cost in costs.items():
        print(f"{service:<30} ${cost:>10.2f}")
    print("-"*70)
    print(f"{'TOTAL':<30} ${total:>10.2f}")
    print("="*70)

    print("\n" + "-"*70)
    print("Cost Optimization Tips:")
    print("-"*70)
    print("1. Use ALB for multiple applications (shared cost)")
    print("2. Monitor LCU usage and optimize")
    print("3. Use Reserved Instances for baseline capacity")
    print("4. Enable access logs to S3 (minimal cost, valuable insights)")
    print("5. Consider NLB if you don't need Layer 7 features")

    annual = total * 12
    print("\n" + "-"*70)
    print(f"Annual Estimate:")
    print(f"  On-Demand: ${annual:.2f}")
    print(f"  With Savings Plans (40%): ${annual * 0.60:.2f}")
    print("="*70 + "\n")

def main():
    parser = argparse.ArgumentParser(description='Calculate Lab 07 costs')
    parser.add_argument('--instance-type', default='t3.micro')
    parser.add_argument('--instance-count', type=int, default=2)
    parser.add_argument('--lcu-hours', type=float, default=1)
    args = parser.parse_args()

    calc = CostCalculator()
    print_estimate(calc, args.instance_type, args.instance_count, args.lcu_hours)

if __name__ == '__main__':
    main()
