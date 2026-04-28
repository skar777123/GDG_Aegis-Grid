/**
 * Vertex AI Client
 *
 * Interfaces with Google Cloud Vertex AI for triage calculations.
 * For hackathon demo, this mocks the AI response with the severity formula.
 */

import { TriageResult } from './types';

// Triage weights (must match Python implementation)
const ALPHA = 0.5;  // Vital criticality
const BETA = 0.3;   // Resource scarcity
const GAMMA = 0.2;  // Time decay

/**
 * Calculate triage result for a distress payload.
 * This is the TypeScript implementation matching the Python version.
 */
export async function triagePayload(payload: any): Promise<TriageResult> {
  // Extract vitals
  const vitals = payload.vitals || {};

  // Calculate vital criticality score (0-10)
  let vitalCriticality = 0;
  if (vitals.isUnconscious) vitalCriticality += 4;
  if (vitals.hasDifficultyBreathing) vitalCriticality += 3;
  if (vitals.isBleeding) vitalCriticality += 2;
  if (vitals.hasBurns) vitalCriticality += 1;
  if (vitals.hasBrokenBones) vitalCriticality += 1;
  vitalCriticality = Math.min(vitalCriticality, 10);

  // Calculate resource metrics
  const supplies = payload.neededSupplies || [];
  let resourceScarcity = 0;
  let minDepletion = 24;

  if (supplies.length > 0) {
    const avgDepletion = supplies.reduce(
      (sum: number, s: any) => sum + (s.hoursUntilDepletion || 24),
      0
    ) / supplies.length;

    minDepletion = Math.min(...supplies.map((s: any) => s.hoursUntilDepletion || 24));
    resourceScarcity = 10 / Math.max(avgDepletion, 1);
  }

  // Calculate severity index: S = α(V) + β(R) + γ(1/T)
  const timeComponent = minDepletion <= 0 ? 10 : Math.min(10 / minDepletion, 10);

  const severityIndex = Math.min(
    10,
    ALPHA * vitalCriticality +
    BETA * resourceScarcity +
    GAMMA * timeComponent
  );

  // Determine priority level
  let priorityLevel: number;
  if (severityIndex >= 8) priorityLevel = 1;  // Immediate
  else if (severityIndex >= 5) priorityLevel = 2;  // Delayed
  else if (severityIndex >= 2) priorityLevel = 3;  // Minor
  else priorityLevel = 4;  // Expectant

  // Generate recommendations
  const recommendations: string[] = [];

  if (vitalCriticality >= 7) {
    recommendations.push('Dispatch advanced medical team immediately');
    recommendations.push('Prepare trauma bay at nearest facility');
  }

  for (const supply of supplies) {
    if (supply.type === 'insulin') {
      recommendations.push('Include refrigerated storage for insulin');
    } else if (supply.type === 'blood') {
      recommendations.push('Coordinate blood bank transport');
    } else if (supply.type === 'water') {
      recommendations.push('Deploy water purification units');
    }
  }

  if (severityIndex >= 8) {
    recommendations.push('Consider air evacuation');
  } else {
    recommendations.push('Ground ambulance sufficient');
  }

  return {
    payloadId: payload.id,
    severityIndex: Math.round(severityIndex * 100) / 100,
    priorityLevel,
    recommendedActions: recommendations,
    calculatedAt: new Date().toISOString(),
  };
}

/**
 * Verify that payload contains no demographic data.
 */
export function verifyNoDemographics(payload: any): boolean {
  const demographicFields = [
    'income_level',
    'income',
    'race',
    'ethnicity',
    'neighborhood',
    'zip_code',
    'credit_score',
    'insurance_type',
    'employment_status',
  ];

  for (const field of demographicFields) {
    if (payload[field] !== undefined) {
      console.warn(`Demographic field found in payload: ${field}`);
      return false;
    }
  }

  return true;
}
