import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';

import '../models/distress_payload.dart';

/// Firebase service for Command Center
/// Handles real-time sync with distress payloads and route optimization
class FirebaseService extends ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final List<DistressPayload> _cachedPayloads = [];
  final StreamController<List<DistressPayload>> _payloadsController =
      StreamController<List<DistressPayload>>.broadcast();

  Stream<List<DistressPayload>> get distressPayloadsStream => _payloadsController.stream;
  Stream<int> get activeSignalsCount => _payloadsController.stream.map((list) => list.length);

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Listen to distress payloads
    _db.child('distress_payloads').onChildAdded.listen((event) {
      _processPayload(event.snapshot);
    });

    _db.child('distress_payloads').onChildChanged.listen((event) {
      _updatePayload(event.snapshot);
    });

    _db.child('distress_payloads').onChildRemoved.listen((event) {
      _removePayload(event.snapshot.key);
    });

    _initialized = true;
    notifyListeners();
  }

  void _processPayload(DatabaseSnapshot snapshot) {
    final data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return;

    try {
      final payload = DistressPayload.fromJson(
        Map<String, dynamic>.from(data as Map),
      );

      // Add severity data if available
      final severityIndex = data['severityIndex'] as double? ?? 0.0;
      final priorityLevel = data['priorityLevel'] as int? ?? 4;

      final enrichedPayload = DistressPayload(
        id: payload.id,
        latitude: payload.latitude,
        longitude: payload.longitude,
        timestamp: payload.timestamp,
        deviceId: payload.deviceId,
        vitals: payload.vitals,
        neededSupplies: payload.neededSupplies,
        hopCount: payload.hopCount,
      );

      // Add to cache with severity
      _cachedPayloads.add(enrichedPayload);
      _payloadsController.add(List.from(_cachedPayloads));
    } catch (e) {
      debugPrint('Error processing payload: $e');
    }
  }

  void _updatePayload(DatabaseSnapshot snapshot) {
    final key = snapshot.key;
    if (key == null) return;

    final index = _cachedPayloads.indexWhere((p) => p.id == key);
    if (index == -1) return;

    _processPayload(snapshot);
  }

  void _removePayload(String? key) {
    if (key == null) return;

    _cachedPayloads.removeWhere((p) => p.id == key);
    _payloadsController.add(List.from(_cachedPayloads));
  }

  /// Request route optimization
  Future<void> requestRouteOptimization() async {
    await _db.child('route_requests').push().set({
      'requestedAt': ServerValue.timestamp,
      'status': 'pending',
    });
  }

  /// Get active routes
  Stream<List<Map<String, dynamic>>> get activeRoutes {
    return _db.child('active_routes').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];

      return data.entries.map((entry) {
        return {
          'id': entry.key,
          ...Map<String, dynamic>.from(entry.value as Map),
        };
      }).toList();
    });
  }

  @override
  void dispose() {
    _payloadsController.close();
    super.dispose();
  }
}
