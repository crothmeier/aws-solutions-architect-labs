#!/usr/bin/env python3
"""Cost Calculator for Lab 18: Step Functions"""
import argparse

class Lab18CostCalculator:
    STANDARD_TRANSITIONS = 0.025 / 1000  # per state transition
    EXPRESS_REQUESTS = 1.00 / 1_000_000  # per request
    EXPRESS_DURATION = 0.00001667  # per GB-second

    def calculate(self, tier="light"):
        params = {
            "light": {"executions": 1000, "avg_transitions": 8},
            "medium": {"executions": 50000, "avg_transitions": 10},
            "heavy": {"executions": 500000, "avg_transitions": 12}
        }[tier]

        total_transitions = params["executions"] * params["avg_transitions"]
        cost = total_transitions * self.STANDARD_TRANSITIONS

        print("=" * 60)
        print(f"Lab 18 Cost Estimate - Tier: {tier.upper()}")
        print("=" * 60)
        print(f"Executions:        {params['executions']:,}")
        print(f"Avg Transitions:   {params['avg_transitions']}")
        print(f"Total Transitions: {total_transitions:,}")
        print(f"Monthly Cost:      ${cost:.2f}")
        print(f"Annual Cost:       ${cost * 12:.2f}")
        print("=" * 60)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--tier", choices=["light", "medium", "heavy"], default="light")
    calc = Lab18CostCalculator()
    calc.calculate(parser.parse_args().tier)
