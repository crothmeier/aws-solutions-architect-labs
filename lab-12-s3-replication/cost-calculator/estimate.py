#!/usr/bin/env python3
"""Lab 12 Cost Calculator - S3 Replication and Transfer Acceleration"""

import argparse

class S3ReplicationCostCalculator:
    # Storage costs (per GB/month)
    STORAGE_STANDARD = 0.023
    STORAGE_STANDARD_IA = 0.0125

    # Replication costs
    CRR_TRANSFER = 0.02  # Per GB
    SRR_TRANSFER = 0.01  # Per GB (same region)
    REPLICATION_PUT = 0.005  # Per 1,000 requests

    # Transfer Acceleration
    ACCELERATION_FEE = 0.04  # Per GB (US/EU)
    ACCELERATION_FEE_OTHER = 0.08  # Per GB (other regions)

    # Replication Time Control
    RTC_PER_GB = 0.015

    def __init__(self, storage_gb=100, replicate_gb=50, accelerated_gb=10):
        self.storage_gb = storage_gb
        self.replicate_gb = replicate_gb
        self.accelerated_gb = accelerated_gb

    def calculate(self):
        # Storage in both regions
        source_storage = self.storage_gb * self.STORAGE_STANDARD
        dest_storage = self.storage_gb * self.STORAGE_STANDARD_IA

        # Replication costs
        crr_transfer = self.replicate_gb * self.CRR_TRANSFER
        replication_requests = (self.replicate_gb / 1) * (self.REPLICATION_PUT / 1000)

        # Transfer Acceleration
        acceleration = self.accelerated_gb * self.ACCELERATION_FEE

        total = source_storage + dest_storage + crr_transfer + replication_requests + acceleration

        return {
            'Source Storage': source_storage,
            'Destination Storage': dest_storage,
            'CRR Transfer': crr_transfer,
            'Replication Requests': replication_requests,
            'Transfer Acceleration': acceleration,
            'Total': total
        }

def main():
    parser = argparse.ArgumentParser(description='Calculate S3 Replication costs')
    parser.add_argument('--storage', type=float, default=100, help='Storage in GB')
    parser.add_argument('--replicate', type=float, default=50, help='GB to replicate')
    parser.add_argument('--accelerate', type=float, default=10, help='GB using acceleration')
    args = parser.parse_args()

    calc = S3ReplicationCostCalculator(args.storage, args.replicate, args.accelerate)
    costs = calc.calculate()

    print("\n" + "="*70)
    print("S3 REPLICATION - MONTHLY COST ESTIMATE")
    print("="*70)
    print(f"\nConfiguration:")
    print(f"  Storage per region: {args.storage} GB")
    print(f"  Data replicated: {args.replicate} GB/month")
    print(f"  Transfer Acceleration: {args.accelerate} GB/month")

    print(f"\nCosts:")
    for key, value in costs.items():
        print(f"  {key:<30} ${value:>8.2f}")

    print(f"\nTotal Monthly Cost:               ${costs['Total']:>8.2f}")
    print(f"Total Annual Cost:                ${costs['Total']*12:>8.2f}")
    print("="*70 + "\n")

if __name__ == '__main__':
    main()
