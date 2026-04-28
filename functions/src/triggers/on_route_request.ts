/**
 * Trigger: On Route Request Created
 *
 * When a route optimization request is created, this function:
 * 1. Collects high-priority distress locations
 * 2. Calls Google Maps Routes API for optimization
 * 3. Returns optimized supply delivery route
 */

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { optimizeRoute } from '../services/maps_client';

const rtdb = admin.database();

export const onRouteRequestCreated = functions.database
  .ref('/route_requests/{requestId}')
  .onCreate(async (snapshot, context) => {
    const requestId = context.params.requestId;
    const request = snapshot.val();

    console.log(`Processing route request: ${requestId}`);

    try {
      // Step 1: Get high-priority payloads from triage queue
      const triageSnapshot = await rtdb.ref('/triage_queue').once('value');
      const triageData = triageSnapshot.val() || {};

      // Filter for high priority (level 1-2)
      const highPriorityLocations = Object.values(triageData as any)
        .filter((item: any) => item.priorityLevel <= 2)
        .map((item: any) => ({
          payloadId: item.payloadId,
          latitude: item.location.latitude,
          longitude: item.location.longitude,
          severityIndex: item.severityIndex,
        }))
        .slice(0, 10); // Limit to 10 stops for route optimization

      if (highPriorityLocations.length === 0) {
        console.log('No high-priority locations for routing');
        await snapshot.ref.update({
          status: 'completed',
          message: 'No high-priority locations',
          routes: [],
        });
        return { success: true, routes: [] };
      }

      // Step 2: Call Google Maps Route Optimization
      const optimizedRoute = await optimizeRoute(highPriorityLocations);

      // Step 3: Save optimized route
      await snapshot.ref.update({
        status: 'completed',
        route: optimizedRoute,
        locationsCount: highPriorityLocations.length,
        calculatedAt: admin.database.ServerValue.TIMESTAMP,
      });

      // Step 4: Update command center with new route
      await rtdb.ref('/active_routes').push({
        requestId,
        ...optimizedRoute,
        createdAt: admin.database.ServerValue.TIMESTAMP,
      });

      console.log(`Route optimization complete: ${optimizedRoute.waypoints.length} waypoints`);

      return { success: true, route: optimizedRoute };
    } catch (error) {
      console.error(`Error optimizing route ${requestId}:`, error);

      await snapshot.ref.update({
        status: 'failed',
        error: error instanceof Error ? error.message : 'Unknown error',
      });

      return { success: false, error: String(error) };
    }
  });
