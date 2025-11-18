#!/usr/bin/env python3
"""
Cost Calculator for Lab 02: Multi-Tier VPC with NAT Gateway and Bastion Host
Estimates monthly AWS costs for the lab resources
"""

import json
from datetime import datetime

class Lab02CostCalculator:
    """Calculate estimated costs for Lab 02 resources"""

    def __init__(self, region="us-east-1", hours_per_month=730):
        self.region = region
        self.hours_per_month = hours_per_month

        # Pricing (us-east-1, as of 2024)
        self.pricing = {
            "nat_gateway_hour": 0.045,  # per NAT Gateway per hour
            "nat_gateway_data_processing": 0.045,  # per GB processed
            "ec2_t3_micro": 0.0104,  # per hour
            "ebs_gp3_storage": 0.08,  # per GB-month
            "elastic_ip": 0.00,  # Free when attached
            "data_transfer_out": 0.09,  # per GB (first 10TB)
        }

    def calculate_nat_gateway_costs(self, nat_count=2, data_gb_per_month=50):
        """Calculate NAT Gateway costs (most expensive component)"""
        hourly_cost = self.pricing["nat_gateway_hour"] * nat_count
        monthly_nat_cost = hourly_cost * self.hours_per_month

        data_processing_cost = data_gb_per_month * self.pricing["nat_gateway_data_processing"]

        total_monthly_cost = monthly_nat_cost + data_processing_cost

        return {
            "NAT Gateways": {
                "count": nat_count,
                "hourly_rate_per_gateway": f"${self.pricing['nat_gateway_hour']:.4f}",
                "total_hourly_cost": f"${hourly_cost:.4f}",
                "monthly_gateway_cost": f"${monthly_nat_cost:.2f}",
                "data_processed_gb": data_gb_per_month,
                "data_processing_rate": f"${self.pricing['nat_gateway_data_processing']:.4f}/GB",
                "monthly_data_processing_cost": f"${data_processing_cost:.2f}",
                "total_monthly_cost": total_monthly_cost,
            }
        }

    def calculate_ec2_costs(self, bastion_count=1, private_count=2):
        """Calculate EC2 instance costs"""
        total_instances = bastion_count + private_count
        instance_cost_per_hour = self.pricing["ec2_t3_micro"]
        monthly_instance_cost = instance_cost_per_hour * self.hours_per_month
        total_monthly_cost = monthly_instance_cost * total_instances

        return {
            "EC2 Instances": {
                "instance_type": "t3.micro",
                "bastion_count": bastion_count,
                "private_count": private_count,
                "total_count": total_instances,
                "hourly_rate": f"${instance_cost_per_hour:.4f}",
                "monthly_cost_per_instance": f"${monthly_instance_cost:.2f}",
                "total_monthly_cost": total_monthly_cost,
            }
        }

    def calculate_storage_costs(self, ebs_volume_gb=8, instance_count=3):
        """Calculate EBS storage costs"""
        total_storage = ebs_volume_gb * instance_count
        monthly_storage_cost = total_storage * self.pricing["ebs_gp3_storage"]

        return {
            "EBS Storage": {
                "volume_type": "gp3",
                "volume_size_per_instance": f"{ebs_volume_gb} GB",
                "instance_count": instance_count,
                "total_storage": f"{total_storage} GB",
                "cost_per_gb": f"${self.pricing['ebs_gp3_storage']:.4f}",
                "monthly_cost": monthly_storage_cost,
            }
        }

    def calculate_elastic_ip_costs(self, eip_count=2):
        """Calculate Elastic IP costs (free when attached to NAT Gateway)"""
        return {
            "Elastic IPs": {
                "count": eip_count,
                "status": "Attached to NAT Gateways",
                "monthly_cost": 0.00,
                "note": "Free when attached to resources",
            }
        }

    def calculate_data_transfer_costs(self, gb_out_per_month=5):
        """Calculate data transfer costs"""
        data_transfer_cost = gb_out_per_month * self.pricing["data_transfer_out"]

        return {
            "Data Transfer": {
                "data_transfer_out": f"{gb_out_per_month} GB",
                "cost_per_gb_out": f"${self.pricing['data_transfer_out']:.2f}",
                "monthly_cost": data_transfer_cost,
                "note": "Data transfer to internet (not within AWS)",
            }
        }

    def generate_cost_estimate(self):
        """Generate complete cost estimate"""
        nat_costs = self.calculate_nat_gateway_costs()
        ec2_costs = self.calculate_ec2_costs()
        storage_costs = self.calculate_storage_costs()
        eip_costs = self.calculate_elastic_ip_costs()
        data_transfer_costs = self.calculate_data_transfer_costs()

        # Calculate totals
        total_nat = nat_costs["NAT Gateways"]["total_monthly_cost"]
        total_ec2 = ec2_costs["EC2 Instances"]["total_monthly_cost"]
        total_storage = storage_costs["EBS Storage"]["monthly_cost"]
        total_eip = eip_costs["Elastic IPs"]["monthly_cost"]
        total_data_transfer = data_transfer_costs["Data Transfer"]["monthly_cost"]
        total_monthly = total_nat + total_ec2 + total_storage + total_eip + total_data_transfer

        # Hourly and daily costs
        hourly_cost = total_monthly / self.hours_per_month
        daily_cost = hourly_cost * 24

        # Cost for typical study session (2 hours)
        study_session_cost = hourly_cost * 2

        estimate = {
            "lab": "Lab 02: Multi-Tier VPC with NAT Gateway and Bastion Host",
            "region": self.region,
            "calculation_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "assumptions": {
                "hours_per_month": self.hours_per_month,
                "nat_gateway_count": 2,
                "bastion_hosts": 1,
                "private_instances": 2,
                "data_processed_gb": 50,
                "ebs_volume_size": "8 GB per instance",
            },
            "cost_breakdown": {
                "nat_costs": nat_costs,
                "ec2_costs": ec2_costs,
                "storage_costs": storage_costs,
                "eip_costs": eip_costs,
                "data_transfer_costs": data_transfer_costs,
            },
            "summary": {
                "total_monthly_cost": f"${total_monthly:.2f}",
                "total_daily_cost": f"${daily_cost:.2f}",
                "total_hourly_cost": f"${hourly_cost:.4f}",
                "two_hour_study_session": f"${study_session_cost:.2f}",
            },
            "cost_breakdown_percentage": {
                "NAT Gateways": f"{(total_nat/total_monthly)*100:.1f}%",
                "EC2 Instances": f"{(total_ec2/total_monthly)*100:.1f}%",
                "Storage": f"{(total_storage/total_monthly)*100:.1f}%",
                "Data Transfer": f"{(total_data_transfer/total_monthly)*100:.1f}%",
            },
            "notes": [
                "NAT Gateways are the most expensive component (~73% of total cost)",
                "Each NAT Gateway costs ~$32.85/month if running 24/7",
                "Data processing through NAT Gateway adds ~$2.25/month for 50 GB",
                "Elastic IPs are FREE when attached to NAT Gateways",
                "VPC components (VPC, Subnets, Route Tables, Security Groups) are FREE",
                "Costs assume resources running 24/7 for entire month",
            ],
            "cost_optimization_strategies": [
                {
                    "strategy": "Deploy only when needed",
                    "savings": "Deploy for 2-hour study sessions instead of 24/7",
                    "monthly_cost": f"${study_session_cost:.2f} per session",
                    "estimated_savings": "~$85/month",
                },
                {
                    "strategy": "Use single NAT Gateway (not HA)",
                    "savings": "Deploy only 1 NAT Gateway for lab purposes",
                    "monthly_cost": f"${total_monthly - (total_nat/2):.2f}",
                    "estimated_savings": f"~${total_nat/2:.2f}/month",
                    "trade_off": "No high availability (acceptable for labs)",
                },
                {
                    "strategy": "Use NAT Instance instead",
                    "savings": "Replace NAT Gateways with t3.micro NAT instance",
                    "monthly_cost": f"${total_monthly - total_nat + 7.59:.2f}",
                    "estimated_savings": f"~${total_nat - 7.59:.2f}/month",
                    "trade_off": "Manual management, lower bandwidth, no HA",
                },
                {
                    "strategy": "Use AWS Free Tier",
                    "savings": "750 hours/month of t3.micro instances free for first 12 months",
                    "monthly_cost": f"${total_monthly - total_ec2:.2f}",
                    "estimated_savings": f"~${total_ec2:.2f}/month",
                    "note": "Still need to pay for NAT Gateways",
                },
            ],
            "comparison_with_lab01": {
                "lab01_monthly_cost": "$15.17",
                "lab02_monthly_cost": f"${total_monthly:.2f}",
                "difference": f"+${total_monthly - 15.17:.2f}/month",
                "reason": "NAT Gateways add significant cost",
            },
        }

        return estimate

def main():
    """Main function"""
    print("=" * 80)
    print("Lab 02: Multi-Tier VPC with NAT Gateway - Cost Estimator")
    print("=" * 80)
    print()

    calculator = Lab02CostCalculator()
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

    # NAT Gateway Costs
    print("\n  NAT Gateways (MOST EXPENSIVE - 73% of total cost):")
    nat_info = estimate['cost_breakdown']['nat_costs']['NAT Gateways']
    print(f"    - Count: {nat_info['count']}")
    print(f"    - Hourly Rate per Gateway: {nat_info['hourly_rate_per_gateway']}")
    print(f"    - Total Hourly Cost: {nat_info['total_hourly_cost']}")
    print(f"    - Monthly Gateway Cost: {nat_info['monthly_gateway_cost']}")
    print(f"    - Data Processing Cost: {nat_info['monthly_data_processing_cost']}")
    print(f"    - Total Monthly Cost: ${nat_info['total_monthly_cost']:.2f}")

    # EC2 Costs
    print("\n  EC2 Instances:")
    ec2_info = estimate['cost_breakdown']['ec2_costs']['EC2 Instances']
    print(f"    - Instance Type: {ec2_info['instance_type']}")
    print(f"    - Bastion Hosts: {ec2_info['bastion_count']}")
    print(f"    - Private Instances: {ec2_info['private_count']}")
    print(f"    - Total Monthly Cost: ${ec2_info['total_monthly_cost']:.2f}")

    # Storage Costs
    print("\n  EBS Storage:")
    storage_info = estimate['cost_breakdown']['storage_costs']['EBS Storage']
    print(f"    - Total Storage: {storage_info['total_storage']}")
    print(f"    - Monthly Cost: ${storage_info['monthly_cost']:.2f}")

    # EIP Costs
    print("\n  Elastic IPs:")
    eip_info = estimate['cost_breakdown']['eip_costs']['Elastic IPs']
    print(f"    - Count: {eip_info['count']}")
    print(f"    - Status: {eip_info['status']}")
    print(f"    - Monthly Cost: ${eip_info['monthly_cost']:.2f} (FREE)")

    print()
    print("COST SUMMARY:")
    print("=" * 80)
    print(f"  Hourly Cost:                {estimate['summary']['total_hourly_cost']}")
    print(f"  Daily Cost:                 {estimate['summary']['total_daily_cost']}")
    print(f"  Monthly Cost (24/7):        {estimate['summary']['total_monthly_cost']}")
    print(f"  2-Hour Study Session:       {estimate['summary']['two_hour_study_session']}")
    print("=" * 80)
    print()

    print("COST BREAKDOWN BY PERCENTAGE:")
    print("-" * 80)
    for component, percentage in estimate['cost_breakdown_percentage'].items():
        print(f"  {component}: {percentage}")
    print()

    print("IMPORTANT NOTES:")
    print("-" * 80)
    for note in estimate['notes']:
        print(f"  • {note}")
    print()

    print("COST OPTIMIZATION STRATEGIES:")
    print("-" * 80)
    for i, strategy in enumerate(estimate['cost_optimization_strategies'], 1):
        print(f"\n  {i}. {strategy['strategy']}")
        print(f"     Savings: {strategy['savings']}")
        print(f"     Monthly Cost: {strategy['monthly_cost']}")
        print(f"     Estimated Savings: {strategy['estimated_savings']}")
        if 'trade_off' in strategy:
            print(f"     Trade-off: {strategy['trade_off']}")
        if 'note' in strategy:
            print(f"     Note: {strategy['note']}")
    print()

    print("COMPARISON WITH LAB 01:")
    print("-" * 80)
    comp = estimate['comparison_with_lab01']
    print(f"  Lab 01 Monthly Cost: {comp['lab01_monthly_cost']}")
    print(f"  Lab 02 Monthly Cost: {comp['lab02_monthly_cost']}")
    print(f"  Difference: {comp['difference']}")
    print(f"  Reason: {comp['reason']}")
    print()

    print("=" * 80)
    print("RECOMMENDATION:")
    print("=" * 80)
    print("  For learning purposes, deploy this lab ONLY when actively studying.")
    print("  A 2-hour study session costs only ~$0.24")
    print("  Always run cleanup.sh immediately after completing the lab!")
    print("=" * 80)
    print()

    # Export to JSON
    with open('lab-02-cost-estimate.json', 'w') as f:
        json.dump(estimate, f, indent=2)
    print(f"Detailed estimate saved to: lab-02-cost-estimate.json")
    print()

if __name__ == "__main__":
    main()
