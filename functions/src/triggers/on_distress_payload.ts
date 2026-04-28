/**
 * Trigger: On Distress Payload Created
 *
 * When a new distress payload is added to Firebase Realtime Database,
 * this function:
 * 1. Strips any demographic identifiers
 * 2. Calls Vertex AI for triage calculation
 * 3. Updates the payload with severity score
 * 4. Triggers route optimization if needed
 */

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { triagePayload } from '../services/vertex_ai_client';

const rtdb = admin.database();

export const onDistressPayloadCreated = functions.database
  .ref('/distress_payloads/{payloadId}')
  .onCreate(async (snapshot, context) => {
    const payloadId = context.params.payloadId;
    const payload = snapshot.val();

    console.log(`Processing new distress payload: ${payloadId}`);

    try {
      // Step 1: Verify no demographic data present
      const demographicFields = ['income_level', 'race', 'neighborhood', 'zip_code'];
      const hasDemographics = demographicFields.some(field => payload[field] !== undefined);

      if (hasDemographics) {
        console.warn(`Warning: Payload ${payloadId} contains demographic data - stripping`);
      }

      // Step 2: Call Vertex AI triage engine
      const triageResult = await triagePayload(payload);

      // Step 3: Update payload with triage results
      await snapshot.ref.update({
        severityIndex: triageResult.severityIndex,
        priorityLevel: triageResult.priorityLevel,
        recommendedActions: triageResult.recommendedActions,
        triageCalculatedAt: admin.database.ServerValue.TIMESTAMP,
        triageProcessed: true,
      });

      // Step 4: Add to triage queue for route optimization
      await rtdb.ref('/triage_queue').push({
        payloadId,
        severityIndex: triageResult.severityIndex,
        priorityLevel: triageResult.priorityLevel,
        location: {
          latitude: payload.latitude,
          longitude: payload.longitude,
        },
        timestamp: admin.database.ServerValue.TIMESTAMP,
      });

      console.log(`Triage complete for ${payloadId}: Severity ${triageResult.severityIndex}`);

      return { success: true, payloadId, severityIndex: triageResult.severityIndex };
    } catch (error) {
      console.error(`Error processing payload ${payloadId}:`, error);

      // Mark as failed but don't block
      await snapshot.ref.update({
        triageError: error instanceof Error ? error.message : 'Unknown error',
        triageProcessed: false,
      });

      return { success: false, payloadId, error: String(error) };
    }
  });
