"""
Aegis-Grid Triage Engine Configuration

Environment variables and settings for the Vertex AI service.
"""

import os
from dataclasses import dataclass
from typing import Optional


@dataclass
class TriageConfig:
    """Configuration for the triage engine."""

    # Google Cloud settings
    project_id: str
    location: str = "us-central1"

    # Triage weights (must sum to 1.0)
    alpha: float = 0.5  # Vital criticality weight
    beta: float = 0.3   # Resource scarcity weight
    gamma: float = 0.2  # Time decay weight

    # Priority thresholds
    critical_threshold: float = 8.0
    high_threshold: float = 5.0
    moderate_threshold: float = 2.0

    # Service settings
    max_batch_size: int = 100
    request_timeout_seconds: int = 30

    @classmethod
    def from_environment(cls) -> "TriageConfig":
        """Load configuration from environment variables."""
        return cls(
            project_id=os.getenv("GOOGLE_CLOUD_PROJECT", "aegis-grid-demo"),
            location=os.getenv("GOOGLE_CLOUD_LOCATION", "us-central1"),
            alpha=float(os.getenv("TRIAGE_ALPHA", "0.5")),
            beta=float(os.getenv("TRIAGE_BETA", "0.3")),
            gamma=float(os.getenv("TRIAGE_GAMMA", "0.2")),
        )

    def validate(self) -> bool:
        """Validate configuration."""
        weights_sum = self.alpha + self.beta + self.gamma
        if abs(weights_sum - 1.0) > 0.001:
            raise ValueError(f"Weights must sum to 1.0, got {weights_sum}")

        if not (0 <= self.alpha <= 1):
            raise ValueError(f"Alpha must be between 0 and 1, got {self.alpha}")
        if not (0 <= self.beta <= 1):
            raise ValueError(f"Beta must be between 0 and 1, got {self.beta}")
        if not (0 <= self.gamma <= 1):
            raise ValueError(f"Gamma must be between 0 and 1, got {self.gamma}")

        return True


# Default configuration instance
default_config = TriageConfig.from_environment()
