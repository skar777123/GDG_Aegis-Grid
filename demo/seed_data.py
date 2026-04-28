#!/usr/bin/env python3
"""
Aegis-Grid Demo Data Seeder

Generates realistic distress payload data for hackathon demonstration.
Populates Firebase with sample distress signals across a disaster area.
"""

import json
import random
from datetime import datetime, timedelta
from typing import List, Dict
import uuid


# Disaster area coordinates (San Francisco Bay Area - example)
DISASTER_CENTER = (37.7749, -122.4194)
DISASTER_RADIUS_KM = 15.0


def generate_distress_payload(severity_override: float = None) -> Dict:
    """Generate a single distress payload with realistic data."""

    # Random location within disaster area
    lat_offset = random.uniform(-0.1, 0.1)
    lng_offset = random.uniform(-0.1, 0.1)
    latitude = DISASTER_CENTER[0] + lat_offset
    longitude = DISASTER_CENTER[1] + lng_offset

    # Random vitals
    vitals = {
        "isBleeding": random.random() < 0.4,
        "hasDifficultyBreathing": random.random() < 0.3,
        "isUnconscious": random.random() < 0.2,
        "hasBurns": random.random() < 0.15,
        "hasBrokenBones": random.random() < 0.25,
    }

    # Random supply needs
    supply_types = ["water", "food", "insulin", "blood", "antibiotics", "bandages"]
    num_supplies = random.randint(1, 3)
    needed_supplies = [
        {
            "type": random.choice(supply_types),
            "quantityNeeded": random.randint(1, 5),
            "hoursUntilDepletion": random.uniform(1, 48),
        }
        for _ in range(num_supplies)
    ]

    # Calculate severity
    if severity_override:
        severity = severity_override
    else:
        severity = 0
        if vitals["isUnconscious"]:
            severity += 4
        if vitals["hasDifficultyBreathing"]:
            severity += 3
        if vitals["isBleeding"]:
            severity += 2
        if vitals["hasBurns"]:
            severity += 1
        if vitals["hasBrokenBones"]:
            severity += 1
        severity = min(severity + random.uniform(-1, 1), 10)

    # Determine priority
    if severity >= 8:
        priority = 1
    elif severity >= 5:
        priority = 2
    elif severity >= 2:
        priority = 3
    else:
        priority = 4

    return {
        "id": str(uuid.uuid4()),
        "latitude": latitude,
        "longitude": longitude,
        "timestamp": (datetime.utcnow() - timedelta(minutes=random.randint(0, 120))).isoformat(),
        "deviceId": f"device_{random.randint(1000, 9999)}",
        "vitals": vitals,
        "neededSupplies": needed_supplies,
        "hopCount": random.randint(0, 5),
        "severityIndex": round(severity, 2),
        "priorityLevel": priority,
        "triageProcessed": True,
    }


def generate_demo_dataset(num_payloads: int = 50) -> List[Dict]:
    """Generate a dataset of distress payloads with realistic distribution."""

    payloads = []

    # Ensure good distribution of severities
    severity_distribution = [
        (9.0, 10.0, 0.15),  # 15% critical
        (6.0, 8.9, 0.25),   # 25% high
        (3.0, 5.9, 0.35),   # 35% moderate
        (0.0, 2.9, 0.25),   # 25% low
    ]

    for min_sev, max_sev, proportion in severity_distribution:
        count = int(num_payloads * proportion)
        for _ in range(count):
            severity = random.uniform(min_sev, max_sev)
            payload = generate_distress_payload(severity_override=severity)
            payloads.append(payload)

    # Shuffle to mix severities
    random.shuffle(payloads)

    return payloads


def export_to_json(payloads: List[Dict], filename: str = "demo_data.json"):
    """Export payloads to JSON file."""
    with open(filename, "w") as f:
        json.dump(payloads, f, indent=2)
    print(f"Exported {len(payloads)} payloads to {filename}")


def export_to_csv(payloads: List[Dict], filename: str = "demo_data.csv"):
    """Export payloads to CSV for analysis."""
    import csv

    if not payloads:
        return

    fieldnames = [
        "id", "latitude", "longitude", "timestamp", "deviceId",
        "severityIndex", "priorityLevel", "hopCount",
        "isBleeding", "hasDifficultyBreathing", "isUnconscious",
        "hasBurns", "hasBrokenBones", "supplyCount"
    ]

    with open(filename, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()

        for payload in payloads:
            row = {
                "id": payload["id"],
                "latitude": payload["latitude"],
                "longitude": payload["longitude"],
                "timestamp": payload["timestamp"],
                "deviceId": payload["deviceId"],
                "severityIndex": payload["severityIndex"],
                "priorityLevel": payload["priorityLevel"],
                "hopCount": payload["hopCount"],
                "isBleeding": payload["vitals"]["isBleeding"],
                "hasDifficultyBreathing": payload["vitals"]["hasDifficultyBreathing"],
                "isUnconscious": payload["vitals"]["isUnconscious"],
                "hasBurns": payload["vitals"]["hasBurns"],
                "hasBrokenBones": payload["vitals"]["hasBrokenBones"],
                "supplyCount": len(payload["neededSupplies"]),
            }
            writer.writerow(row)

    print(f"Exported {len(payloads)} payloads to {filename}")


def print_summary(payloads: List[Dict]):
    """Print summary statistics."""
    print("\n" + "=" * 50)
    print("DEMO DATA SUMMARY")
    print("=" * 50)

    total = len(payloads)
    critical = sum(1 for p in payloads if p["severityIndex"] >= 8)
    high = sum(1 for p in payloads if 5 <= p["severityIndex"] < 8)
    moderate = sum(1 for p in payloads if 2 <= p["severityIndex"] < 5)
    low = sum(1 for p in payloads if p["severityIndex"] < 2)

    print(f"Total Payloads: {total}")
    print(f"  Critical (8-10): {critical} ({critical/total*100:.1f}%)")
    print(f"  High (5-7.9):    {high} ({high/total*100:.1f}%)")
    print(f"  Moderate (2-4.9): {moderate} ({moderate/total*100:.1f}%)")
    print(f"  Low (0-1.9):     {low} ({low/total*100:.1f}%)")

    avg_severity = sum(p["severityIndex"] for p in payloads) / total
    print(f"\nAverage Severity: {avg_severity:.2f}/10")

    print("\nGeographic Coverage:")
    lats = [p["latitude"] for p in payloads]
    lngs = [p["longitude"] for p in payloads]
    print(f"  Lat range: {min(lats):.4f} to {max(lats):.4f}")
    print(f"  Lng range: {min(lngs):.4f} to {max(lngs):.4f}")
    print("=" * 50)


def main():
    """Main entry point."""
    print("AEGIS-GRID DEMO DATA GENERATOR")
    print("-" * 50)

    # Generate dataset
    payloads = generate_demo_dataset(num_payloads=50)

    # Print summary
    print_summary(payloads)

    # Export
    export_to_json(payloads)
    export_to_csv(payloads)

    print("\n✅ Demo data generation complete!")
    print("\nTo import into Firebase:")
    print("  firebase import demo_data.json --database")


if __name__ == "__main__":
    main()
