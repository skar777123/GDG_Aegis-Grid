/**
 * Aegis-Grid Firebase Cloud Functions
 *
 * Handles:
 * - Distress payload processing
 * - Vertex AI triage integration
 * - Route optimization via Google Maps
 * - Real-time database updates
 */

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

import { onDistressPayloadCreated } from './triggers/on_distress_payload';
import { onRouteRequestCreated } from './triggers/on_route_request';

// Initialize Firebase Admin
admin.initializeApp();

// Firestore and Realtime DB references
export const db = admin.firestore();
export const rtdb = admin.database();

// Export triggers
export {
  onDistressPayloadCreated,
  onRouteRequestCreated,
};

// Health check endpoint
export const healthCheck = functions.https.onRequest((req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'aegis-grid-cloud-functions',
  });
});
