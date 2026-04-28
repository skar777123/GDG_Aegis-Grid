import 'dart:async';
import 'dart:convert';
import 'package:uuid/uuid.dart';

import '../models/distress_payload.dart';

/// Mesh networking service using Google Nearby Connections API
/// Handles P2P_CLUSTER topology for offline device communication
class MeshService {
  static final MeshService _instance = MeshService._internal();
  factory MeshService() => _instance;
  MeshService._internal();

  final String _deviceId = const Uuid().v4();
  final List<DistressPayload> _pendingPayloads = [];
  final List<String> _connectedPeers = [];

  StreamController<String> _statusController = StreamController<String>.broadcast();
  Stream<String> get connectionStatusStream => _statusController.stream;

  List<String> get connectedPeers => List.unmodifiable(_connectedPeers);
  List<DistressPayload> get pendingPayloads => List.unmodifiable(_pendingPayloads);

  bool _isInitialized = false;
  bool _isOnline = false;

  /// Initialize the mesh networking service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // In production, this would initialize Google Nearby Connections
      // For now, we simulate the initialization
      _emitStatus('Searching for peers...');

      // Simulate peer discovery
      Timer(const Duration(seconds: 2), () {
        _emitStatus('Peer found - Connecting...');
      });

      Timer(const Duration(seconds: 4), () {
        _emitStatus('Connected to mesh');
      });

      _isInitialized = true;
    } catch (e) {
      _emitStatus('Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Get unique device ID (anonymized - no PII)
  Future<String> getDeviceId() async => _deviceId;

  /// Check if device has internet connectivity
  Future<bool> checkInternetConnectivity() async {
    // In production, check actual network status
    // For demo, randomly determine if online
    return _isOnline;
  }

  /// Set online status (for demo purposes)
  void setOnlineStatus(bool online) {
    _isOnline = online;
    _emitStatus(online ? 'Online - Syncing to cloud' : 'Offline - Mesh only');
  }

  /// Broadcast distress payload to nearby devices
  Future<void> broadcastPayload(DistressPayload payload) async {
    _pendingPayloads.add(payload);

    // In production: Use Nearby Connections to broadcast
    // await NearbyConnections().startAdvertising(...)

    _emitStatus('Broadcasting SOS...');

    // Simulate broadcast delay
    await Future.delayed(const Duration(milliseconds: 500));

    // If online, sync to Firebase immediately
    if (_isOnline) {
      await _syncToFirebase(payload);
    } else {
      // Otherwise, broadcast via mesh
      await _broadcastViaMesh(payload);
    }
  }

  /// Receive payload from another device
  void receivePayload(DistressPayload payload) {
    // Increment hop count
    final updatedPayload = payload.copyWith(hopCount: payload.hopCount + 1);

    _pendingPayloads.add(updatedPayload);

    // Relay if we have connections
    if (_connectedPeers.isNotEmpty || _isOnline) {
      _relayPayload(updatedPayload);
    }
  }

  /// Relay payload through mesh
  Future<void> _relayPayload(DistressPayload payload) async {
    if (_isOnline) {
      await _syncToFirebase(payload);
    } else {
      await _broadcastViaMesh(payload);
    }
  }

  /// Sync payload to Firebase (bridge node only)
  Future<void> _syncToFirebase(DistressPayload payload) async {
    // In production:
    // await FirebaseDatabase.instance.ref('distress_payloads/${payload.id}').set(payload.toJson());

    print('[Firebase] Synced payload: ${payload.id}');
    _emitStatus('Synced to cloud');
  }

  /// Broadcast via mesh (offline devices)
  Future<void> _broadcastViaMesh(DistressPayload payload) async {
    // In production: Use Nearby Connections P2P_CLUSTER
    // Convert to JSON for transmission
    final jsonData = jsonEncode(payload.toJson());

    // Simulate mesh broadcast
    print('[Mesh] Broadcasting: $jsonData');
    _emitStatus('Broadcasting via mesh...');
  }

  /// Connect to a peer device
  Future<void> connectToPeer(String peerId) async {
    if (!_connectedPeers.contains(peerId)) {
      _connectedPeers.add(peerId);
      _emitStatus('Connected to peer: ${peerId.substring(0, 8)}...');
    }
  }

  /// Disconnect from a peer
  Future<void> disconnectFromPeer(String peerId) async {
    _connectedPeers.remove(peerId);
    _emitStatus('Disconnected from peer');
  }

  void _emitStatus(String status) {
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  /// Dispose resources
  void dispose() {
    _statusController.close();
  }
}
