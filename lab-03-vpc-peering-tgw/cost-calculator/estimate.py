#!/usr/bin/env python3
"""
Cost Calculator for Lab 03: VPC Peering and Transit Gateway
Compares costs between VPC Peering and Transit Gateway
"""

import json
from datetime import datetime

class Lab03CostCalculator:
    def __init__(self, region="us-east-1", hours_per_month=730):
        self.region = region
        self.hours_per_month = hours_per_month

        # Pricing (us-east-1, 2024)
        self.pricing = {
            "tgw_attachment_hour": 0.05,  # per attachment per hour
            "tgw_data_processing": 0.02,  # per GB
            "vpc_peering_data_same_region": 0.01,  # per GB
            "vpc_peering_data_cross_region": 0.02,  # per GB
            "ec2_t3_micro": 0.0104,  # per hour
            "ebs_gp3_storage": 0.08,  # per GB-month
        }

    def calculate_vpc_peering_costs(self, vpc_count=3, data_gb=100):
        """Calculate VPC Peering costs"""
        # Peering connections: Free
        # Only pay for data transfer

        # For 3 VPCs in mesh: 3 peering connections
        peering_connections = (vpc_count * (vpc_count - 1)) // 2

        data_cost = data_gb * self.pricing["vpc_peering_data_same_region"]

        return {
            "VPC Peering": {
                "vpc_count": vpc_count,
                "peering_connections": peering_connections,
                "connection_cost": 0.00,  # Free
                "data_transferred_gb": data_gb,
                "data_cost_per_gb": f"${self.pricing['vpc_peering_data_same_region']:.4f}",
                "monthly_data_cost": data_cost,
                "total_monthly_cost": data_cost,
            }
        }

    def calculate_transit_gateway_costs(self, vpc_count=3, data_gb=100):
        """Calculate Transit Gateway costs"""
        # TGW itself: Free
        # Attachments: $0.05/hour each
        # Data processing: $0.02/GB

        attachment_cost_per_hour = self.pricing["tgw_attachment_hour"] * vpc_count
        monthly_attachment_cost = attachment_cost_per_hour * self.hours_per_month

        data_processing_cost = data_gb * self.pricing["tgw_data_processing"]

        total_monthly = monthly_attachment_cost + data_processing_cost

        return {
            "Transit Gateway": {
                "vpc_count": vpc_count,
                "attachments": vpc_count,
                "attachment_hourly_cost": f"${attachment_cost_per_hour:.4f}",
                "monthly_attachment_cost": monthly_attachment_cost,
                "data_processed_gb": data_gb,
                "data_processing_rate": f"${self.pricing['tgw_data_processing']:.4f}/GB",
                "monthly_data_cost": data_processing_cost,
                "total_monthly_cost": total_monthly,
            }
        }

    def calculate_ec2_costs(self, instance_count=3):
        """Calculate EC2 costs"""
        hourly_cost = self.pricing["ec2_t3_micro"] * instance_count
        monthly_cost = hourly_cost * self.hours_per_month

        return {
            "EC2 Instances": {
                "count": instance_count,
                "monthly_cost": monthly_cost,
            }
        }

    def generate_comparison(self):
        """Generate cost comparison"""
        vpc_peering = self.calculate_vpc_peering_costs()
        tgw = self.calculate_transit_gateway_costs()
        ec2 = self.calculate_ec2_costs()

        vpc_peering_total = vpc_peering["VPC Peering"]["total_monthly_cost"]
        tgw_total = tgw["Transit Gateway"]["total_monthly_cost"]
        ec2_total = ec2["EC2 Instances"]["monthly_cost"]

        return {
            "lab": "Lab 03: VPC Peering vs Transit Gateway",
            "region": self.region,
            "calculation_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "vpc_peering_costs": vpc_peering,
            "transit_gateway_costs": tgw,
            "ec2_costs": ec2,
            "summary": {
                "vpc_peering_total": f"${vpc_peering_total + ec2_total:.2f}",
                "transit_gateway_total": f"${tgw_total + ec2_total:.2f}",
                "cost_difference": f"${tgw_total - vpc_peering_total:.2f}",
                "percentage_increase": f"{((tgw_total - vpc_peering_total) / vpc_peering_total * 100):.0f}%",
            },
            "breakeven_analysis": {
                "vpc_count_3": {
                    "vpc_peering": f"${vpc_peering_total:.2f}",
                    "transit_gateway": f"${tgw_total:.2f}",
                    "winner": "VPC Peering",
                },
                "vpc_count_10": {
                    "vpc_peering": f"${10 * 9 / 2 * 1:.2f} (45 connections)",
                    "transit_gateway": f"${10 * 0.05 * 730:.2f} (10 attachments)",
                    "winner": "Transit Gateway (complexity)",
                },
                "vpc_count_20": {
                    "vpc_peering": f"${20 * 19 / 2 * 2:.2f} (190 connections!)",
                    "transit_gateway": f"${20 * 0.05 * 730:.2f} (20 attachments)",
                    "winner": "Transit Gateway",
                },
            },
            "recommendations": [
                "VPC Peering: Best for 2-5 VPCs with simple connectivity",
                "Transit Gateway: Best for 10+ VPCs or complex routing",
                "Consider management overhead: VPC Peering needs N(N-1)/2 connections",
                "TGW provides transitive routing; VPC Peering does not",
                "For cost-sensitive labs: Use VPC Peering",
                "For production with many VPCs: Use Transit Gateway",
            ],
        }

def main():
    print("=" * 80)
    print("Lab 03: VPC Peering vs Transit Gateway - Cost Comparison")
    print("=" * 80)
    print()

    calculator = Lab03CostCalculator()
    comparison = calculator.generate_comparison()

    print(f"Lab: {comparison['lab']}")
    print(f"Region: {comparison['region']}")
    print()

    print("VPC PEERING COSTS (3 VPCs):")
    print("-" * 80)
    vpc_peering = comparison["vpc_peering_costs"]["VPC Peering"]
    print(f"  Peering Connections: {vpc_peering['peering_connections']} (FREE)")
    print(f"  Data Transfer: {vpc_peering['data_transferred_gb']} GB @ {vpc_peering['data_cost_per_gb']}/GB")
    print(f"  Total Monthly: ${vpc_peering['total_monthly_cost']:.2f}")
    print()

    print("TRANSIT GATEWAY COSTS (3 VPCs):")
    print("-" * 80)
    tgw = comparison["transit_gateway_costs"]["Transit Gateway"]
    print(f"  Attachments: {tgw['attachments']} @ {tgw['attachment_hourly_cost']}/hour")
    print(f"  Monthly Attachment Cost: ${tgw['monthly_attachment_cost']:.2f}")
    print(f"  Data Processing: {tgw['data_processed_gb']} GB @ {tgw['data_processing_rate']}")
    print(f"  Monthly Data Cost: ${tgw['monthly_data_cost']:.2f}")
    print(f"  Total Monthly: ${tgw['total_monthly_cost']:.2f}")
    print()

    print("COST SUMMARY:")
    print("=" * 80)
    summary = comparison["summary"]
    print(f"  VPC Peering Total:      {summary['vpc_peering_total']}/month")
    print(f"  Transit Gateway Total:  {summary['transit_gateway_total']}/month")
    print(f"  Difference:             {summary['cost_difference']}/month")
    print(f"  TGW is {summary['percentage_increase']} more expensive")
    print("=" * 80)
    print()

    print("BREAKEVEN ANALYSIS:")
    print("-" * 80)
    for vpc_count, data in comparison["breakeven_analysis"].items():
        print(f"\n  {vpc_count.replace('_', ' ').title()}:")
        print(f"    VPC Peering: {data['vpc_peering']}")
        print(f"    Transit Gateway: {data['transit_gateway']}")
        print(f"    Winner: {data['winner']}")
    print()

    print("RECOMMENDATIONS:")
    print("-" * 80)
    for rec in comparison["recommendations"]:
        print(f"  • {rec}")
    print()

    # Save to JSON
    with open('lab-03-cost-comparison.json', 'w') as f:
        json.dump(comparison, f, indent=2)
    print(f"Saved to: lab-03-cost-comparison.json")

if __name__ == "__main__":
    main()
