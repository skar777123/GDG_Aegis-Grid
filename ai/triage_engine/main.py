"""
Aegis-Grid Triage Engine
Vertex AI service for unbiased emergency prioritization

This service calculates the Severity Index using the formula:
S = α(V) + β(R) + γ(1/T_survive)

Where:
- V = Vital Sign Criticality score
- R = Resource Scarcity penalty
- T_survive = Estimated time decay of survivability
"""

import os
import json
import logging
from datetime import datetime
from typing import Dict, List, Any, Optional

from google.cloud import aiplatform
from google.cloud.aiplatform import gapic as aiplatform_gapic

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Triage weights (tunable logistical parameters)
ALPHA = 0.5  # Weight for vital criticality
BETA = 0.3   # Weight for resource scarcity
GAMMA = 0.2  # Weight for time decay


class TriageEngine:
    """
    Unbiased triage engine that calculates severity scores
    without considering any demographic variables.
    """

    def __init__(self, project_id: Optional[str] = None, location: str = "us-central1"):
        self.project_id = project_id or os.getenv("GOOGLE_CLOUD_PROJECT")
        self.location = location

        # Initialize Vertex AI
        aiplatform.init(
            project=self.project_id,
            location=self.location,
        )

        logger.info(f"Initialized Triage Engine for project: {self.project_id}")

    def calculate_severity_index(
        self,
        vital_criticality: int,
        resource_scarcity: float,
        hours_until_depletion: float,
    ) -> float:
        """
        Calculate the Severity Index using the unbiased formula.

        S = α(V) + β(R) + γ(1/T_survive)

        Args:
            vital_criticality: Vital sign criticality score (0-10)
            resource_scarcity: Resource scarcity penalty (higher = more urgent)
            hours_until_depletion: Hours until critical resource depletion

        Returns:
            Severity Index score (0-10 scale)
        """
        # Vital component (normalized to 0-10)
        vital_component = vital_criticality

        # Resource scarcity component (already normalized)
        resource_component = min(resource_scarcity, 10.0)

        # Time decay component (inverse of survival time)
        if hours_until_depletion <= 0:
            time_component = 10.0  # Maximum urgency
        else:
            # Normalize: 1/T scaled to 0-10 range
            # T=1hr -> 10, T=10hr -> 1, T=24hr -> 0.42
            time_component = min(10.0 / hours_until_depletion, 10.0)

        # Calculate weighted severity
        severity = (
            ALPHA * vital_component +
            BETA * resource_component +
            GAMMA * time_component
        )

        return round(min(severity, 10.0), 2)

    def determine_priority_level(self, severity_index: float) -> int:
        """
        Map severity index to priority level (1-4).

        1 = Immediate (Red)
        2 = Delayed (Yellow)
        3 = Minor (Green)
        4 = Deceased/Expectant (Black)
        """
        if severity_index >= 8.0:
            return 1  # Immediate
        elif severity_index >= 5.0:
            return 2  # Delayed
        elif severity_index >= 2.0:
            return 3  # Minor
        else:
            return 4  # Expectant

    def generate_recommendations(
        self,
        vital_criticality: int,
        needed_supplies: List[Dict[str, Any]],
        severity_index: float,
    ) -> List[str]:
        """Generate recommended actions based on triage assessment."""
        recommendations = []

        # Vital-based recommendations
        if vital_criticality >= 7:
            recommendations.append("Dispatch advanced medical team immediately")
            recommendations.append("Prepare trauma bay at nearest facility")

        # Supply-based recommendations
        for supply in needed_supplies:
            supply_type = supply.get("type", "unknown")
            if supply_type == "insulin":
                recommendations.append("Include refrigerated storage for insulin")
            elif supply_type == "blood":
                recommendations.append("Coordinate blood bank transport")
            elif supply_type == "water":
                recommendations.append("Deploy water purification units")

        # Severity-based recommendations
        if severity_index >= 8.0:
            recommendations.append("Consider air evacuation")
        elif severity_index >= 5.0:
            recommendations.append("Ground ambulance sufficient")

        return recommendations

    def process_distress_payload(
        self,
        payload: Dict[str, Any],
    ) -> Dict[str, Any]:
        """
        Process a distress payload and return triage result.

        IMPORTANT: This method explicitly excludes demographic data
        from the severity calculation.
        """
        # Extract relevant fields (NO demographic data)
        vitals = payload.get("vitals", {})
        supplies = payload.get("neededSupplies", [])

        # Calculate vital criticality (0-10)
        vital_criticality = self._calculate_vital_score(vitals)

        # Calculate resource scarcity
        resource_scarcity = sum(
            s.get("hoursUntilDepletion", 24) for s in supplies
        ) / max(len(supplies), 1)

        # Get minimum hours until depletion
        min_depletion = min(
            (s.get("hoursUntilDepletion", 24) for s in supplies),
            default=24.0,
        )

        # Calculate severity index
        severity_index = self.calculate_severity_index(
            vital_criticality=vital_criticality,
            resource_scarcity=10.0 / max(resource_scarcity, 1),
            hours_until_depletion=min_depletion,
        )

        # Determine priority and recommendations
        priority = self.determine_priority_level(severity_index)
        recommendations = self.generate_recommendations(
            vital_criticality=vital_criticality,
            needed_supplies=supplies,
            severity_index=severity_index,
        )

        return {
            "payloadId": payload.get("id"),
            "severityIndex": severity_index,
            "priorityLevel": priority,
            "recommendedActions": recommendations,
            "calculatedAt": datetime.utcnow().isoformat(),
            # Explicitly NOT including: income_level, race, neighborhood, etc.
        }

    def _calculate_vital_score(self, vitals: Dict[str, Any]) -> int:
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


def main():
    """Main entry point for local testing."""
    # Initialize engine
    engine = TriageEngine(project_id="demo-project")

    # Test payload
    test_payload = {
        "id": "test-123",
        "vitals": {
            "isUnconscious": True,
            "hasDifficultyBreathing": True,
            "isBleeding": True,
            "hasBurns": False,
            "hasBrokenBones": False,
        },
        "neededSupplies": [
            {"type": "blood", "hoursUntilDepletion": 2.0},
            {"type": "bandages", "hoursUntilDepletion": 12.0},
        ],
    }

    # Process and print result
    result = engine.process_distress_payload(test_payload)
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
