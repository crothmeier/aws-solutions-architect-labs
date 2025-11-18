#!/usr/bin/env python3
"""Cost Calculator for Lab 19: EventBridge"""
import argparse

def calculate(tier="light"):
    params = {
        "light": {"events": 100000},
        "medium": {"events": 5000000},
        "heavy": {"events": 50000000}
    }[tier]

    # First 1M events free
    billable = max(0, params["events"] - 1_000_000)
    cost = billable / 1_000_000 * 1.00

    print(f"Lab 19 Cost Estimate - {tier.upper()}")
    print("=" * 50)
    print(f"Events/month: {params['events']:,}")
    print(f"Billable:     {billable:,}")
    print(f"Monthly Cost: ${cost:.2f}")
    print(f"Annual Cost:  ${cost * 12:.2f}")
    print("=" * 50)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--tier", choices=["light","medium","heavy"], default="light")
    calculate(parser.parse_args().tier)
