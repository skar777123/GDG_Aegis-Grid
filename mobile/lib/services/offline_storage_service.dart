import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/distress_payload.dart';

/// Offline-first storage service using Hive
/// Stores distress payloads when network is unavailable
class OfflineStorageService extends ChangeNotifier {
  static const String _boxName = 'aegis_offline_storage';

  Box? _box;

  Future<void> initialize() async {
    _box ??= await Hive.openBox(_boxName);
  }

  /// Save distress payload locally
  Future<void> savePayload(DistressPayload payload) async {
    _box ??= await Hive.openBox(_boxName);
    await _box?.put(payload.id, payload.toJson());
    notifyListeners();
  }

  /// Get payload by ID
  DistressPayload? getPayload(String id) {
    final data = _box?.get(id);
    if (data != null) {
      return DistressPayload.fromJson(data);
    }
    return null;
  }

  /// Get all pending payloads
  List<DistressPayload> getAllPayloads() {
    final payloads = <DistressPayload>[];
    for (final key in _box?.keys ?? []) {
      final data = _box?.get(key);
      if (data != null) {
        payloads.add(DistressPayload.fromJson(data));
      }
    }
    return payloads;
  }

  /// Remove payload after successful sync
  Future<void> removePayload(String id) async {
    await _box?.delete(id);
    notifyListeners();
  }

  /// Clear all payloads
  Future<void> clearAll() async {
    await _box?.clear();
    notifyListeners();
  }

  /// Get unsynced payloads (for retry)
  List<DistressPayload> getUnsyncedPayloads() {
    return getAllPayloads();
  }

  /// Mark payload as synced
  Future<void> markAsSynced(String id) async {
    await removePayload(id);
  }

  /// Get storage stats
  Map<String, int> getStats() {
    return {
      'total_payloads': _box?.length ?? 0,
      'pending_sync': getUnsyncedPayloads().length,
    };
  }
}
