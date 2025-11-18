#!/usr/bin/env python3
"""
Lab 11 Cost Calculator
Estimates monthly AWS costs for S3 Lifecycle Management Lab
"""

import argparse
from dataclasses import dataclass
from typing import Dict


@dataclass
class StorageConfig:
    """Configuration for storage estimation"""
    standard_gb: float = 100
    standard_ia_gb: float = 50
    glacier_ir_gb: float = 30
    glacier_gb: float = 20
    deep_archive_gb: float = 10

    # Request counts (monthly)
    put_requests: int = 10000
    get_requests: int = 50000
    lifecycle_transitions: int = 1000

    # Data transfer (GB/month)
    data_transfer_out: float = 10

    # KMS usage
    kms_requests: int = 10000


class CostCalculator:
    """Calculate AWS S3 and related service costs"""

    # S3 Storage Costs (us-east-1, per GB/month)
    STORAGE_COSTS = {
        'standard': 0.023,
        'standard_ia': 0.0125,
        'intelligent_tiering': 0.023,  # Automatic optimization
        'glacier_ir': 0.004,
        'glacier': 0.0036,
        'deep_archive': 0.00099,
    }

    # S3 Request Costs (per 1,000 requests)
    REQUEST_COSTS = {
        'put': 0.005,  # PUT, COPY, POST, LIST
        'get': 0.0004,  # GET, SELECT
        'lifecycle': 0.01,  # Lifecycle transitions
        'glacier_ir_retrieval': 0.03,  # Per 1,000 requests
        'glacier_retrieval_standard': 0.05,  # Per 1,000 requests
    }

    # Data Transfer Costs (per GB)
    DATA_TRANSFER_COSTS = {
        'out_first_gb': 0.0,  # First 1 GB free
        'out_10tb': 0.09,  # Up to 10 TB
        'out_40tb': 0.085,  # Next 40 TB
        'out_100tb': 0.07,  # Next 100 TB
    }

    # KMS Costs
    KMS_KEY_COST = 1.0  # Per key per month
    KMS_REQUEST_COST = 0.03  # Per 10,000 requests

    # Intelligent-Tiering Costs
    INTELLIGENT_TIERING_MONITORING = 0.0025  # Per 1,000 objects

    def __init__(self, config: StorageConfig):
        self.config = config

    def calculate_storage_costs(self) -> Dict[str, float]:
        """Calculate storage costs for all storage classes"""
        costs = {
            'S3 Standard': self.config.standard_gb * self.STORAGE_COSTS['standard'],
            'S3 Standard-IA': self.config.standard_ia_gb * self.STORAGE_COSTS['standard_ia'],
            'S3 Glacier Instant Retrieval': self.config.glacier_ir_gb * self.STORAGE_COSTS['glacier_ir'],
            'S3 Glacier Flexible Retrieval': self.config.glacier_gb * self.STORAGE_COSTS['glacier'],
            'S3 Glacier Deep Archive': self.config.deep_archive_gb * self.STORAGE_COSTS['deep_archive'],
        }
        return costs

    def calculate_request_costs(self) -> Dict[str, float]:
        """Calculate request costs"""
        costs = {
            'PUT/COPY/POST requests': (self.config.put_requests / 1000) * self.REQUEST_COSTS['put'],
            'GET/SELECT requests': (self.config.get_requests / 1000) * self.REQUEST_COSTS['get'],
            'Lifecycle transitions': (self.config.lifecycle_transitions / 1000) * self.REQUEST_COSTS['lifecycle'],
        }
        return costs

    def calculate_data_transfer_costs(self) -> Dict[str, float]:
        """Calculate data transfer costs"""
        transfer = self.config.data_transfer_out
        cost = 0.0

        if transfer > 1:
            # First 1 GB is free
            billable = transfer - 1
            if billable <= 10240:  # Up to 10 TB
                cost = billable * self.DATA_TRANSFER_COSTS['out_10tb']
            # Add more tiers if needed

        return {'Data Transfer Out': cost}

    def calculate_kms_costs(self) -> Dict[str, float]:
        """Calculate KMS costs"""
        costs = {
            'KMS Key Storage': self.KMS_KEY_COST,
            'KMS API Requests': (self.config.kms_requests / 10000) * self.KMS_REQUEST_COST,
        }
        return costs

    def calculate_total(self) -> Dict[str, any]:
        """Calculate total costs"""
        storage = self.calculate_storage_costs()
        requests = self.calculate_request_costs()
        transfer = self.calculate_data_transfer_costs()
        kms = self.calculate_kms_costs()

        total_storage = sum(storage.values())
        total_requests = sum(requests.values())
        total_transfer = sum(transfer.values())
        total_kms = sum(kms.values())
        total = total_storage + total_requests + total_transfer + total_kms

        return {
            'storage': storage,
            'requests': requests,
            'transfer': transfer,
            'kms': kms,
            'totals': {
                'Storage': total_storage,
                'Requests': total_requests,
                'Data Transfer': total_transfer,
                'KMS': total_kms,
                'Total': total,
            }
        }


def print_cost_estimate(costs: Dict[str, any], config: StorageConfig):
    """Print formatted cost estimate"""
    print("\n" + "="*70)
    print("AWS S3 LIFECYCLE MANAGEMENT - MONTHLY COST ESTIMATE")
    print("="*70)

    print("\nCONFIGURATION:")
    print(f"  S3 Standard:              {config.standard_gb:>10.2f} GB")
    print(f"  S3 Standard-IA:           {config.standard_ia_gb:>10.2f} GB")
    print(f"  S3 Glacier IR:            {config.glacier_ir_gb:>10.2f} GB")
    print(f"  S3 Glacier:               {config.glacier_gb:>10.2f} GB")
    print(f"  S3 Deep Archive:          {config.deep_archive_gb:>10.2f} GB")
    print(f"  PUT Requests:             {config.put_requests:>10,}")
    print(f"  GET Requests:             {config.get_requests:>10,}")
    print(f"  Lifecycle Transitions:    {config.lifecycle_transitions:>10,}")
    print(f"  Data Transfer Out:        {config.data_transfer_out:>10.2f} GB")

    print("\n" + "-"*70)
    print("STORAGE COSTS:")
    print("-"*70)
    for name, cost in costs['storage'].items():
        print(f"  {name:<35} ${cost:>8.2f}")
    print(f"  {'SUBTOTAL':<35} ${costs['totals']['Storage']:>8.2f}")

    print("\n" + "-"*70)
    print("REQUEST COSTS:")
    print("-"*70)
    for name, cost in costs['requests'].items():
        print(f"  {name:<35} ${cost:>8.2f}")
    print(f"  {'SUBTOTAL':<35} ${costs['totals']['Requests']:>8.2f}")

    print("\n" + "-"*70)
    print("DATA TRANSFER COSTS:")
    print("-"*70)
    for name, cost in costs['transfer'].items():
        print(f"  {name:<35} ${cost:>8.2f}")
    print(f"  {'SUBTOTAL':<35} ${costs['totals']['Data Transfer']:>8.2f}")

    print("\n" + "-"*70)
    print("KMS COSTS:")
    print("-"*70)
    for name, cost in costs['kms'].items():
        print(f"  {name:<35} ${cost:>8.2f}")
    print(f"  {'SUBTOTAL':<35} ${costs['totals']['KMS']:>8.2f}")

    print("\n" + "="*70)
    print(f"TOTAL MONTHLY COST:                      ${costs['totals']['Total']:>8.2f}")
    print(f"TOTAL ANNUAL COST:                       ${costs['totals']['Total']*12:>8.2f}")
    print("="*70)

    # Cost optimization tips
    print("\nCOST OPTIMIZATION TIPS:")
    print("  1. Use lifecycle policies to automatically transition to cheaper storage")
    print("  2. Enable S3 Intelligent-Tiering for unpredictable access patterns")
    print("  3. Delete old versions that are no longer needed")
    print("  4. Use S3 Storage Class Analysis to optimize transitions")
    print("  5. Consider S3 Batch Operations for large-scale changes")
    print("  6. Monitor KMS API calls - use S3 Bucket Keys to reduce costs")
    print("  7. Compress objects before uploading to reduce storage and transfer")

    print("\nNOTES:")
    print("  - Prices based on us-east-1 region")
    print("  - Actual costs may vary based on usage patterns")
    print("  - Glacier retrieval costs not included (depends on usage)")
    print("  - Standard-IA has minimum 30-day storage charge")
    print("  - Standard-IA has retrieval fees: $0.01/GB")
    print("  - Lab usage typically costs <$1/month with minimal data")
    print()


def main():
    parser = argparse.ArgumentParser(description='Calculate S3 Lifecycle costs')
    parser.add_argument('--standard', type=float, default=100,
                       help='S3 Standard storage in GB (default: 100)')
    parser.add_argument('--standard-ia', type=float, default=50,
                       help='S3 Standard-IA storage in GB (default: 50)')
    parser.add_argument('--glacier-ir', type=float, default=30,
                       help='S3 Glacier IR storage in GB (default: 30)')
    parser.add_argument('--glacier', type=float, default=20,
                       help='S3 Glacier storage in GB (default: 20)')
    parser.add_argument('--deep-archive', type=float, default=10,
                       help='S3 Deep Archive storage in GB (default: 10)')
    parser.add_argument('--put-requests', type=int, default=10000,
                       help='PUT requests per month (default: 10000)')
    parser.add_argument('--get-requests', type=int, default=50000,
                       help='GET requests per month (default: 50000)')
    parser.add_argument('--transfer', type=float, default=10,
                       help='Data transfer out in GB (default: 10)')

    args = parser.parse_args()

    config = StorageConfig(
        standard_gb=args.standard,
        standard_ia_gb=args.standard_ia,
        glacier_ir_gb=args.glacier_ir,
        glacier_gb=args.glacier,
        deep_archive_gb=args.deep_archive,
        put_requests=args.put_requests,
        get_requests=args.get_requests,
        data_transfer_out=args.transfer,
    )

    calculator = CostCalculator(config)
    costs = calculator.calculate_total()
    print_cost_estimate(costs, config)


if __name__ == '__main__':
    main()
