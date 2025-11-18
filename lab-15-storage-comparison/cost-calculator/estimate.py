#!/usr/bin/env python3
"""Lab 15 Cost Calculator - Storage Comparison"""

import argparse

class StorageCostCalculator:
    # EBS Costs (us-east-1, per GB/month)
    EBS_GP3 = 0.08
    EBS_IO2 = 0.125
    EBS_IO2_IOPS = 0.065  # Per provisioned IOPS
    EBS_ST1 = 0.045
    EBS_SC1 = 0.015

    # EFS Costs (per GB/month)
    EFS_STANDARD = 0.30
    EFS_IA = 0.025

    # EC2 Costs (t3.small, per hour)
    EC2_T3_SMALL = 0.0208

    def __init__(self, ebs_gp3_gb=100, ebs_io2_gb=100, ebs_io2_iops=10000,
                 ebs_st1_gb=500, ebs_sc1_gb=500, efs_gb=100, instances=2):
        self.ebs_gp3_gb = ebs_gp3_gb
        self.ebs_io2_gb = ebs_io2_gb
        self.ebs_io2_iops = ebs_io2_iops
        self.ebs_st1_gb = ebs_st1_gb
        self.ebs_sc1_gb = ebs_sc1_gb
        self.efs_gb = efs_gb
        self.instances = instances

    def calculate(self):
        ebs_gp3_cost = self.ebs_gp3_gb * self.EBS_GP3
        ebs_io2_cost = (self.ebs_io2_gb * self.EBS_IO2) + (self.ebs_io2_iops * self.EBS_IO2_IOPS)
        ebs_st1_cost = self.ebs_st1_gb * self.EBS_ST1
        ebs_sc1_cost = self.ebs_sc1_gb * self.EBS_SC1
        efs_cost = self.efs_gb * self.EFS_STANDARD
        ec2_cost = self.instances * self.EC2_T3_SMALL * 730  # hours/month

        total = ebs_gp3_cost + ebs_io2_cost + ebs_st1_cost + ebs_sc1_cost + efs_cost + ec2_cost

        return {
            'EBS gp3': ebs_gp3_cost,
            'EBS io2 (storage + IOPS)': ebs_io2_cost,
            'EBS st1': ebs_st1_cost,
            'EBS sc1': ebs_sc1_cost,
            'EFS Standard': efs_cost,
            'EC2 Instances': ec2_cost,
            'Total': total
        }

def main():
    parser = argparse.ArgumentParser(description='Calculate storage costs')
    parser.add_argument('--gp3', type=int, default=100, help='gp3 volume size (GB)')
    parser.add_argument('--io2', type=int, default=100, help='io2 volume size (GB)')
    parser.add_argument('--io2-iops', type=int, default=10000, help='io2 provisioned IOPS')
    parser.add_argument('--st1', type=int, default=500, help='st1 volume size (GB)')
    parser.add_argument('--sc1', type=int, default=500, help='sc1 volume size (GB)')
    parser.add_argument('--efs', type=int, default=100, help='EFS size (GB)')
    parser.add_argument('--instances', type=int, default=2, help='Number of EC2 instances')
    args = parser.parse_args()

    calc = StorageCostCalculator(args.gp3, args.io2, args.io2_iops, args.st1, args.sc1, args.efs, args.instances)
    costs = calc.calculate()

    print("\n" + "="*70)
    print("STORAGE COMPARISON - MONTHLY COST ESTIMATE")
    print("="*70)
    print(f"\nConfiguration:")
    print(f"  EBS gp3: {args.gp3} GB")
    print(f"  EBS io2: {args.io2} GB @ {args.io2_iops} IOPS")
    print(f"  EBS st1: {args.st1} GB")
    print(f"  EBS sc1: {args.sc1} GB")
    print(f"  EFS: {args.efs} GB")
    print(f"  EC2 Instances: {args.instances}")

    print(f"\nCosts:")
    for key, value in costs.items():
        print(f"  {key:<30} ${value:>8.2f}")

    print("="*70 + "\n")

if __name__ == '__main__':
    main()
