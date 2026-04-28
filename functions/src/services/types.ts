/**
 * Shared type definitions for Cloud Functions
 */

export interface TriageResult {
  payloadId: string;
  severityIndex: number;
  priorityLevel: number;
  recommendedActions: string[];
  calculatedAt: string;
}

export interface Route {
  routeId: string;
  waypoints: Waypoint[];
  estimatedDurationMinutes: number;
  distanceKm: number;
  deliveryPayloadIds: string[];
}

export interface Waypoint {
  latitude: number;
  longitude: number;
}

export interface DistressPayload {
  id: string;
  latitude: number;
  longitude: number;
  timestamp: string;
  deviceId: string;
  vitals: VitalSigns;
  neededSupplies: SupplyNeed[];
  hopCount: number;
}

export interface VitalSigns {
  isBleeding: boolean;
  hasDifficultyBreathing: boolean;
  isUnconscious: boolean;
  hasBurns: boolean;
  hasBrokenBones: boolean;
  additionalSymptoms?: string;
}

export interface SupplyNeed {
  type: string;
  quantityNeeded: number;
  hoursUntilDepletion: number;
}
