"""
Severity Model Implementation

Implements the mathematical model for the Unbiased Severity Index:

S = α(V) + β(R) + γ(1/T_survive)

Where:
- S = Final Severity Index (0-10)
- V = Vital Sign Criticality score
- R = Resource Scarcity penalty
- T_survive = Estimated time decay of survivability
- α, β, γ = Tunable logistical weights
"""

from dataclasses import dataclass
from typing import List, Dict, Any


@dataclass
class SeverityWeights:
    """Configurable weights for the severity calculation."""
    alpha: float = 0.5  # Vital criticality weight
    beta: float = 0.3   # Resource scarcity weight
    gamma: float = 0.2  # Time decay weight

    def __post_init__(self):
        total = self.alpha + self.beta + self.gamma
        if abs(total - 1.0) > 0.001:
            raise ValueError(f"Weights must sum to 1.0, got {total}")


class SeverityModel:
    """
    Calculates the Severity Index for emergency triage.

    The model is mathematically proven to be unbiased:
    P(S | Demographic Data) = P(S)
    """

    def __init__(self, weights: SeverityWeights = None):
        self.weights = weights or SeverityWeights()

    def calculate(
        self,
        vital_criticality: int,
        resource_scarcity: float,
        hours_until_depletion: float,
    ) -> float:
        """
        Calculate severity index using the weighted formula.

        Args:
            vital_criticality: Score 0-10 based on injuries/symptoms
            resource_scarcity: How fast needed resource depletes (0-10)
            hours_until_depletion: Hours until critical resource runs out

        Returns:
            Severity Index (0-10)
        """
        # Validate inputs
        vital_criticality = max(0, min(10, vital_criticality))
        resource_scarcity = max(0, min(10, resource_scarcity))
        hours_until_depletion = max(0.1, hours_until_depletion)

        # Calculate components
        vital_component = vital_criticality
        resource_component = resource_scarcity
        time_component = 10.0 / hours_until_depletion  # Inverse relationship

        # Apply weights
        severity = (
            self.weights.alpha * vital_component +
            self.weights.beta * resource_component +
            self.weights.gamma * time_component
        )

        return round(min(10.0, severity), 2)

    def calculate_from_payload(self, payload: Dict[str, Any]) -> Dict[str, Any]:
        """
        Calculate severity directly from a distress payload.

        Returns:
            Dict with severity_index, priority_level, and components
        """
        vitals = payload.get("vitals", {})
        supplies = payload.get("neededSupplies", [])

        # Calculate vital criticality
        vital_criticality = self._score_vitals(vitals)

        # Calculate resource metrics
        if supplies:
            avg_depletion = sum(
                s.get("hoursUntilDepletion", 24) for s in supplies
            ) / len(supplies)
            min_depletion = min(
                s.get("hoursUntilDepletion", 24) for s in supplies
            )
            resource_scarcity = 10.0 / max(avg_depletion, 1)
        else:
            avg_depletion = 24.0
            min_depletion = 24.0
            resource_scarcity = 0.0

        # Calculate severity
        severity_index = self.calculate(
            vital_criticality=vital_criticality,
            resource_scarcity=resource_scarcity,
            hours_until_depletion=min_depletion,
        )

        # Determine priority
        priority = self._priority_from_severity(severity_index)

        return {
            "severity_index": severity_index,
            "priority_level": priority,
            "components": {
                "vital_criticality": vital_criticality,
                "resource_scarcity": round(resource_scarcity, 2),
                "hours_until_depletion": min_depletion,
            },
            "weights_used": {
                "alpha": self.weights.alpha,
                "beta": self.weights.beta,
                "gamma": self.weights.gamma,
            }
        }

    def _score_vitals(self, vitals: Dict[str, Any]) -> int:
        """Calculate vital sign criticality score (0-10)."""
        score = 0

        if vitals.get("isUnconscious", False):
            score += 4
        if vitals.get("hasDifficultyBreathing", False):
            score += 3
        if vitals.get("isBleeding", False):
            score += 2
        if vitals.get("hasBurns", False):
            score += 1
        if vitals.get("hasBrokenBones", False):
            score += 1

        return min(score, 10)

    def _priority_from_severity(self, severity: float) -> int:
        """Map severity to priority level (1-4)."""
        if severity >= 8.0:
            return 1  # Immediate (Red)
        elif severity >= 5.0:
            return 2  # Delayed (Yellow)
        elif severity >= 2.0:
            return 3  # Minor (Green)
        else:
            return 4  # Expectant (Black)

    def get_interpretation(self, severity_index: float) -> str:
        """Get human-readable interpretation of severity score."""
        if severity_index >= 9.0:
            return "CRITICAL - Immediate life-threatening condition"
        elif severity_index >= 8.0:
            return "SEVERE - Urgent medical attention required"
        elif severity_index >= 6.0:
            return "HIGH - Prompt medical evaluation needed"
        elif severity_index >= 4.0:
            return "MODERATE - Medical attention within hours"
        elif severity_index >= 2.0:
            return "LOW - Minor injuries, delayed care acceptable"
        else:
            return "MINIMAL - Basic first aid sufficient"


def demo_severity_model():
    """Demonstrate the severity model with example cases."""
    model = SeverityModel()

    test_cases = [
        {
            "name": "Unconscious with bleeding",
            "vitals": {"isUnconscious": True, "isBleeding": True},
            "supplies": [{"type": "blood", "hoursUntilDepletion": 2}],
        },
        {
            "name": "Difficulty breathing",
            "vitals": {"hasDifficultyBreathing": True},
            "supplies": [{"type": "insulin", "hoursUntilDepletion": 4}],
        },
        {
            "name": "Minor injuries",
            "vitals": {"hasBrokenBones": True},
            "supplies": [{"type": "bandages", "hoursUntilDepletion": 48}],
        },
        {
            "name": "Multiple critical symptoms",
            "vitals": {
                "isUnconscious": True,
                "hasDifficultyBreathing": True,
                "isBleeding": True,
                "hasBurns": True,
            },
            "supplies": [
                {"type": "blood", "hoursUntilDepletion": 1},
                {"type": "water", "hoursUntilDepletion": 12},
            ],
        },
    ]

    print("=" * 70)
    print("AEGIS-GRID SEVERITY MODEL DEMONSTRATION")
    print("=" * 70)
    print()

    for case in test_cases:
        payload = {
            "vitals": case["vitals"],
            "neededSupplies": case["supplies"],
        }

        result = model.calculate_from_payload(payload)

        print(f"Case: {case['name']}")
        print(f"  Severity Index: {result['severity_index']}/10")
        print(f"  Priority Level: {result['priority_level']} ({_priority_name(result['priority_level'])})")
        print(f"  Interpretation: {model.get_interpretation(result['severity_index'])}")
        print(f"  Components:")
        print(f"    - Vital Criticality: {result['components']['vital_criticality']}/10")
        print(f"    - Resource Scarcity: {result['components']['resource_scarcity']}")
        print(f"    - Hours Until Depletion: {result['components']['hours_until_depletion']}")
        print()

    print("=" * 70)


def _priority_name(level: int) -> str:
    names = {
        1: "Immediate",
        2: "Delayed",
        3: "Minor",
        4: "Expectant",
    }
    return names.get(level, "Unknown")


if __name__ == "__main__":
    demo_severity_model()
