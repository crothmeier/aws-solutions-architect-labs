#!/usr/bin/env python3
"""Lab 13 Cost Calculator - RDS Multi-AZ"""

import argparse

class RDSCostCalculator:
    # Monthly costs (us-east-1, approximate)
    INSTANCE_COSTS = {
        'db.t3.micro': 14.00,
        'db.t3.small': 28.00,
        'db.t3.medium': 56.00,
        'db.t3.large': 112.00,
    }
    STORAGE_GP3 = 0.115  # Per GB/month
    BACKUP_STORAGE = 0.095  # Per GB/month (after free tier)
    MULTI_AZ_MULTIPLIER = 2  # Double cost for primary + standby

    def __init__(self, instance_class='db.t3.medium', storage_gb=100,
                 multi_az=True, replicas=2, backup_gb=0):
        self.instance_class = instance_class
        self.storage_gb = storage_gb
        self.multi_az = multi_az
        self.replicas = replicas
        self.backup_gb = backup_gb

    def calculate(self):
        # Primary instance cost
        primary_cost = self.INSTANCE_COSTS.get(self.instance_class, 56.00)
        if self.multi_az:
            primary_cost *= self.MULTI_AZ_MULTIPLIER

        # Storage cost (Multi-AZ = 2x storage)
        storage_cost = self.storage_gb * self.STORAGE_GP3
        if self.multi_az:
            storage_cost *= 2

        # Read replicas
        replica_instance_cost = self.INSTANCE_COSTS.get('db.t3.small', 28.00) * self.replicas
        replica_storage_cost = self.storage_gb * self.STORAGE_GP3 * self.replicas

        # Backup storage (first 100GB free)
        backup_cost = max(0, self.backup_gb - 100) * self.BACKUP_STORAGE

        total = primary_cost + storage_cost + replica_instance_cost + replica_storage_cost + backup_cost

        return {
            'Primary Instance': primary_cost,
            'Primary Storage': storage_cost,
            'Read Replica Instances': replica_instance_cost,
            'Read Replica Storage': replica_storage_cost,
            'Backup Storage': backup_cost,
            'Total': total
        }

def main():
    parser = argparse.ArgumentParser(description='Calculate RDS Multi-AZ costs')
    parser.add_argument('--instance', default='db.t3.medium', help='Instance class')
    parser.add_argument('--storage', type=int, default=100, help='Storage in GB')
    parser.add_argument('--replicas', type=int, default=2, help='Number of read replicas')
    args = parser.parse_args()

    calc = RDSCostCalculator(args.instance, args.storage, True, args.replicas)
    costs = calc.calculate()

    print("\n" + "="*70)
    print("RDS MULTI-AZ - MONTHLY COST ESTIMATE")
    print("="*70)
    print(f"\nConfiguration:")
    print(f"  Instance: {args.instance} (Multi-AZ)")
    print(f"  Storage: {args.storage} GB (GP3)")
    print(f"  Read Replicas: {args.replicas}")

    print(f"\nCosts:")
    for key, value in costs.items():
        print(f"  {key:<30} ${value:>8.2f}")

    print(f"\nTotal Monthly Cost:               ${costs['Total']:>8.2f}")
    print(f"Total Annual Cost:                ${costs['Total']*12:>8.2f}")
    print("="*70 + "\n")

if __name__ == '__main__':
    main()
