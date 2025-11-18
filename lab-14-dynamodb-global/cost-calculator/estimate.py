#!/usr/bin/env python3
"""Lab 14 Cost Calculator - DynamoDB"""

import argparse

class DynamoDBCostCalculator:
    # On-Demand Pricing (us-east-1)
    WRITE_REQUEST_UNIT = 1.25 / 1_000_000  # $1.25 per million writes
    READ_REQUEST_UNIT = 0.25 / 1_000_000    # $0.25 per million reads
    STORAGE_GB = 0.25  # Per GB/month

    # Provisioned Pricing
    WCU_HOUR = 0.00065  # Per hour per WCU
    RCU_HOUR = 0.00013  # Per hour per RCU

    # DAX Pricing
    DAX_T3_SMALL_HOUR = 0.04  # Per node per hour

    def __init__(self, mode='on-demand', writes=1_000_000, reads=1_000_000,
                 storage_gb=10, wcu=10, rcu=10, dax_nodes=0):
        self.mode = mode
        self.writes = writes
        self.reads = reads
        self.storage_gb = storage_gb
        self.wcu = wcu
        self.rcu = rcu
        self.dax_nodes = dax_nodes

    def calculate(self):
        storage_cost = self.storage_gb * self.STORAGE_GB

        if self.mode == 'on-demand':
            write_cost = self.writes * self.WRITE_REQUEST_UNIT
            read_cost = self.reads * self.READ_REQUEST_UNIT
            capacity_cost = write_cost + read_cost
        else:
            write_cost = self.wcu * self.WCU_HOUR * 730  # hours/month
            read_cost = self.rcu * self.RCU_HOUR * 730
            capacity_cost = write_cost + read_cost

        dax_cost = self.dax_nodes * self.DAX_T3_SMALL_HOUR * 730

        total = storage_cost + capacity_cost + dax_cost

        return {
            'Capacity (Read/Write)': capacity_cost,
            'Storage': storage_cost,
            'DAX Cluster': dax_cost,
            'Total': total
        }

def main():
    parser = argparse.ArgumentParser(description='Calculate DynamoDB costs')
    parser.add_argument('--mode', default='on-demand', choices=['on-demand', 'provisioned'])
    parser.add_argument('--writes', type=int, default=1_000_000, help='Monthly writes')
    parser.add_argument('--reads', type=int, default=1_000_000, help='Monthly reads')
    parser.add_argument('--storage', type=int, default=10, help='Storage in GB')
    parser.add_argument('--dax-nodes', type=int, default=0, help='DAX cluster nodes')
    args = parser.parse_args()

    calc = DynamoDBCostCalculator(args.mode, args.writes, args.reads, args.storage, dax_nodes=args.dax_nodes)
    costs = calc.calculate()

    print("\n" + "="*70)
    print("DYNAMODB - MONTHLY COST ESTIMATE")
    print("="*70)
    print(f"\nConfiguration:")
    print(f"  Capacity Mode: {args.mode}")
    print(f"  Writes: {args.writes:,}")
    print(f"  Reads: {args.reads:,}")
    print(f"  Storage: {args.storage} GB")
    print(f"  DAX Nodes: {args.dax_nodes}")

    print(f"\nCosts:")
    for key, value in costs.items():
        print(f"  {key:<30} ${value:>8.2f}")

    print("="*70 + "\n")

if __name__ == '__main__':
    main()
