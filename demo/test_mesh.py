#!/usr/bin/env python3
"""
Aegis-Grid Mesh Network Test Script

Simulates the "Killer Demo" scenario:
- Phone A and B in airplane mode (Bluetooth/WiFi on)
- Phone C connected to 5G as bridge
- SOS from A hops through B to reach C

Run this script to demonstrate mesh networking capabilities.
"""

import json
import time
import random
from datetime import datetime
from dataclasses import dataclass, asdict
from typing import List, Optional


@dataclass
class DistressPayload:
    """Distress signal payload."""
    id: str
    latitude: float
    longitude: float
    timestamp: str
    deviceId: str
    vitals: dict
    neededSupplies: list
    hopCount: int = 0
    severityIndex: Optional[float] = None


class MeshNode:
    """Simulates a device in the mesh network."""

    def __init__(self, name: str, is_bridge: bool = False):
        self.name = name
        self.is_bridge = is_bridge
        self.connected_peers: List['MeshNode'] = []
        self.received_payloads: List[DistressPayload] = []

    def connect_to(self, other: 'MeshNode'):
        """Establish bidirectional connection with another node."""
        if other not in self.connected_peers:
            self.connected_peers.append(other)
            other.connected_peers.append(self)
            print(f"[{self.name}] Connected to [{other.name}]")

    def disconnect_from(self, other: 'MeshNode'):
        """Disconnect from another node."""
        if other in self.connected_peers:
            self.connected_peers.remove(other)
            other.connected_peers.remove(self)
            print(f"[{self.name}] Disconnected from [{other.name}]")

    def broadcast(self, payload: DistressPayload):
        """Broadcast payload to all connected peers."""
        print(f"\n[{self.name}] Broadcasting SOS: {payload.id}")
        print(f"  Location: ({payload.latitude:.4f}, {payload.longitude:.4f})")
        print(f"  Vitals: Bleeding={payload.vitals.get('isBleeding', False)}, "
              f"Unconscious={payload.vitals.get('isUnconscious', False)}")

        for peer in self.connected_peers:
            peer.receive(payload, from_node=self)

    def receive(self, payload: DistressPayload, from_node: 'MeshNode'):
        """Receive payload from another node."""
        print(f"[{self.name}] Received from [{from_node.name}]: {payload.id} (hop #{payload.hopCount})")

        if payload.id in [p.id for p in self.received_payloads]:
            print(f"[{self.name}] Duplicate payload - ignoring")
            return

        self.received_payloads.append(payload)

        # Increment hop count
        payload.hopCount += 1

        # If bridge node, sync to "cloud"
        if self.is_bridge:
            print(f"[{self.name}] BRIDGE NODE - Syncing to Firebase...")
            self._sync_to_cloud(payload)
        else:
            # Relay to other peers
            time.sleep(0.5)  # Simulate processing delay
            self.broadcast(payload)

    def _sync_to_cloud(self, payload: DistressPayload):
        """Simulate syncing payload to Firebase."""
        print(f"[{self.name}] ☁️  SYNCED to Firebase!")
        print(f"  Payload ID: {payload.id}")
        print(f"  Hop Count: {payload.hopCount}")
        print(f"  Path: {' -> '.join(['Victim', 'Relay', 'Bridge'])}")

        # Calculate mock severity
        vitals = payload.vitals
        severity = 0
        if vitals.get('isUnconscious'):
            severity += 4
        if vitals.get('hasDifficultyBreathing'):
            severity += 3
        if vitals.get('isBleeding'):
            severity += 2

        payload.severityIndex = min(severity, 10.0)
        print(f"  Severity Index: {payload.severityIndex}/10 (Priority: {'IMMEDIATE' if severity >= 8 else 'DELAYED'})")


def run_demo():
    """Run the mesh network demonstration."""
    print("=" * 70)
    print("AEGIS-GRID MESH NETWORK DEMONSTRATION")
    print("=" * 70)
    print()

    # Create nodes
    print("📱 Setting up devices...")
    phone_a = MeshNode("Phone A (Victim)", is_bridge=False)
    phone_b = MeshNode("Phone B (Relay)", is_bridge=False)
    phone_c = MeshNode("Phone C (Bridge)", is_bridge=True)

    print(f"  - Phone A: Offline victim device")
    print(f"  - Phone B: Offline relay device")
    print(f"  - Phone C: Online bridge device (5G)")
    print()

    # Establish connections (simulating proximity)
    print("🔗 Establishing mesh connections...")
    phone_a.connect_to(phone_b)
    phone_b.connect_to(phone_c)
    print()

    # Create distress payload
    print("🆘 Creating SOS signal...")
    payload = DistressPayload(
        id=f"sos_{int(time.time())}",
        latitude=37.7749,
        longitude=-122.4194,
        timestamp=datetime.utcnow().isoformat(),
        deviceId="device_a_001",
        vitals={
            "isUnconscious": True,
            "hasDifficultyBreathing": True,
            "isBleeding": True,
            "hasBurns": False,
            "hasBrokenBones": False,
        },
        neededSupplies=[
            {"type": "blood", "hoursUntilDepletion": 2.0},
            {"type": "bandages", "hoursUntilDepletion": 12.0},
        ],
    )
    print(f"  SOS created with ID: {payload.id}")
    print()

    # Simulate the demo
    print("🚀 Starting mesh transmission...")
    print("-" * 70)

    # Phone A broadcasts
    time.sleep(1)
    phone_a.broadcast(payload)

    # Wait for propagation
    time.sleep(2)

    print("-" * 70)
    print()

    # Summary
    print("📊 TRANSMISSION SUMMARY")
    print("=" * 70)
    print(f"  Origin: Phone A (Victim - Offline)")
    print(f"  Relay: Phone B (Offline)")
    print(f"  Bridge: Phone C (Online - 5G)")
    print(f"  Total Hops: {payload.hopCount}")
    print(f"  Final Status: {'✅ SYNCED' if payload.severityIndex else '❌ FAILED'}")
    print(f"  Severity Index: {payload.severityIndex}/10")
    print()
    print("🎯 DEMO COMPLETE - Mesh networking successful!")
    print("=" * 70)

    return payload


if __name__ == "__main__":
    run_demo()
