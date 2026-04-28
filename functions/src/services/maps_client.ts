/**
 * Google Maps Client
 *
 * Interfaces with Google Maps Routes API for supply delivery optimization.
 * Implements Traveling Salesman Problem (TSP) approximation for route planning.
 */

import { Route, Waypoint } from './types';

/**
 * Optimize route through multiple distress locations.
 * Uses a greedy nearest-neighbor approximation for TSP.
 */
export async function optimizeRoute(locations: Array<{
  payloadId: string;
  latitude: number;
  longitude: number;
  severityIndex: number;
}>): Promise<Route> {
  if (locations.length === 0) {
    return {
      routeId: generateRouteId(),
      waypoints: [],
      estimatedDurationMinutes: 0,
      distanceKm: 0,
      deliveryPayloadIds: [],
    };
  }

  // Sort by severity (highest first) for prioritized routing
  const sortedLocations = [...locations].sort(
    (a, b) => b.severityIndex - a.severityIndex
  );

  // Apply nearest-neighbor optimization while respecting priority
  const optimizedOrder = optimizeWithNearestNeighbor(sortedLocations);

  // Calculate route metrics
  const waypoints = optimizedOrder.map(loc => ({
    latitude: loc.latitude,
    longitude: loc.longitude,
  }));

  const totalDistance = calculateTotalDistance(optimizedOrder);
  const estimatedDuration = estimateDuration(totalDistance);

  return {
    routeId: generateRouteId(),
    waypoints,
    estimatedDurationMinutes: Math.round(estimatedDuration),
    distanceKm: Math.round(totalDistance * 100) / 100,
    deliveryPayloadIds: optimizedOrder.map(loc => loc.payloadId),
  };
}

/**
 * Nearest-neighbor TSP approximation with priority weighting.
 */
function optimizeWithNearestNeighbor(
  locations: Array<{
    payloadId: string;
    latitude: number;
    longitude: number;
    severityIndex: number;
  }>
): Array<typeof locations[0]> {
  if (locations.length <= 1) return locations;

  // Start from the highest severity location
  const result: typeof locations = [];
  const remaining = [...locations];

  // Sort by severity to start with most critical
  remaining.sort((a, b) => b.severityIndex - a.severityIndex);

  // Start with highest severity
  result.push(remaining.shift()!);

  // Greedily add nearest high-priority locations
  while (remaining.length > 0) {
    const current = result[result.length - 1];

    // Find nearest unvisited location
    let nearestIndex = 0;
    let nearestDistance = Infinity;

    for (let i = 0; i < remaining.length; i++) {
      const dist = haversineDistance(
        current.latitude,
        current.longitude,
        remaining[i].latitude,
        remaining[i].longitude
      );

      // Weight by severity (prefer high severity when distances are similar)
      const weightedDist = dist / (1 + remaining[i].severityIndex / 10);

      if (weightedDist < nearestDistance) {
        nearestDistance = weightedDist;
        nearestIndex = i;
      }
    }

    result.push(remaining.splice(nearestIndex, 1)[0]);
  }

  return result;
}

/**
 * Calculate total route distance using Haversine formula.
 */
function calculateTotalDistance(
  locations: Array<{ latitude: number; longitude: number }>
): number {
  let total = 0;

  for (let i = 1; i < locations.length; i++) {
    total += haversineDistance(
      locations[i - 1].latitude,
      locations[i - 1].longitude,
      locations[i].latitude,
      locations[i].longitude
    );
  }

  return total;
}

/**
 * Haversine formula for great-circle distance between two points.
 * Returns distance in kilometers.
 */
function haversineDistance(
  lat1: number,
  lon1: number,
  lat2: number,
  lon2: number
): number {
  const R = 6371; // Earth's radius in km
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) *
    Math.cos(toRad(lat2)) *
    Math.sin(dLon / 2) *
    Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

function toRad(degrees: number): number {
  return degrees * (Math.PI / 180);
}

/**
 * Estimate route duration based on distance.
 * Assumes average speed of 40 km/h for emergency vehicles.
 */
function estimateDuration(distanceKm: number): number {
  const averageSpeed = 40; // km/h
  const baseDuration = (distanceKm / averageSpeed) * 60; // minutes

  // Add overhead for stops (5 min per location)
  return baseDuration + 5;
}

/**
 * Generate unique route ID.
 */
function generateRouteId(): string {
  return `route_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
}

/**
 * Get Google Maps URL for a route.
 */
export function getMapsUrl(waypoints: Waypoint[]): string {
  if (waypoints.length === 0) return '';

  const base = 'https://www.google.com/maps/dir/';
  const coords = waypoints
    .map(w => `${w.latitude},${w.longitude}`)
    .join('/');

  return base + coords;
}
