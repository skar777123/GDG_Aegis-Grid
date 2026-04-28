import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/distress_payload.dart';
import '../services/mesh_service.dart';
import '../services/offline_storage_service.dart';
import '../widgets/zkp_animation.dart';
import '../widgets/supply_selector.dart';
import '../widgets/vitals_checker.dart';

class VictimScreen extends StatefulWidget {
  const VictimScreen({super.key});

  @override
  State<VictimScreen> createState() => _VictimScreenState();
}

class _VictimScreenState extends State<VictimScreen> {
  bool _sosActive = false;
  bool _locationObtained = false;
  double? _latitude;
  double? _longitude;
  VitalSigns _vitals = VitalSigns();
  List<SupplyNeed> _selectedSupplies = [];
  bool _showZkpAnimation = false;
  String _meshStatus = 'Initializing...';
  int _connectedPeers = 0;

  @override
  void initState() {
    super.initState();
    _checkLocation();
    _updateMeshStatus();
  }

  Future<void> _checkLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationObtained = true;
      });
    } catch (e) {
      // Location unavailable - mesh will relay
      setState(() {
        _locationObtained = false;
      });
    }
  }

  void _updateMeshStatus() {
    final meshService = context.read<MeshService>();
    meshService.connectionStatusStream.listen((status) {
      if (mounted) {
        setState(() {
          _meshStatus = status;
          _connectedPeers = meshService.connectedPeers.length;
        });
      }
    });
  }

  Future<void> _sendSOS() async {
    if (!_sosActive) {
      // Start SOS
      setState(() {
        _sosActive = true;
        _showZkpAnimation = true;
      });

      // Show ZKP animation for demo
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() {
          _showZkpAnimation = false;
        });
      }

      // Create and broadcast distress payload
      final payload = DistressPayload(
        id: const Uuid().v4(),
        latitude: _latitude ?? 0.0,
        longitude: _longitude ?? 0.0,
        timestamp: DateTime.now(),
        deviceId: await meshService.getDeviceId(),
        vitals: _vitals,
        neededSupplies: _selectedSupplies,
      );

      await context.read<MeshService>().broadcastPayload(payload);

      // Store offline
      await context.read<OfflineStorageService>().savePayload(payload);

      // Show confirmation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('SOS broadcast sent! ID: ${payload.id}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // Stop SOS
      setState(() {
        _sosActive = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Icon(
                  _meshStatus.contains('Online') ? Icons.wifi : Icons.bluetooth,
                  color: _meshStatus.contains('Online') || _connectedPeers > 0
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_connectedPeers peers',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // SOS Button
                _buildSOSButton(),
                const SizedBox(height: 24),

                // Status indicator
                _buildStatusCard(),
                const SizedBox(height: 16),

                // Vitals checker
                VitalsChecker(
                  vitals: _vitals,
                  onVitalsChanged: (vitals) {
                    setState(() {
                      _vitals = vitals;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Supply selector
                SupplySelector(
                  selectedSupplies: _selectedSupplies,
                  onSuppliesChanged: (supplies) {
                    setState(() {
                      _selectedSupplies = supplies;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Location status
                _buildLocationCard(),
              ],
            ),
          ),

          // ZKP Animation Overlay
          if (_showZkpAnimation)
            const ZKPAnimationOverlay(),
        ],
      ),
    );
  }

  Widget _buildSOSButton() {
    return GestureDetector(
      onTap: _sendSOS,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _sosActive ? Colors.red.withOpacity(0.3) : Colors.red.withOpacity(0.1),
          border: Border.all(
            color: _sosActive ? Colors.red : Colors.red.withOpacity(0.5),
            width: _sosActive ? 4 : 2,
          ),
          boxShadow: _sosActive
              ? [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'SOS',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _sosActive ? 'TAP TO STOP' : 'TAP TO SEND',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ).animate()
          .scale(
            duration: _sosActive ? 500.ms : 200.ms,
            begin: _sosActive ? const Offset(0.95, 0.95) : const Offset(1.0, 1.0),
            end: _sosActive ? const Offset(1.0, 1.0) : const Offset(0.95, 0.95),
          )
          .then()
          .scale(
            duration: _sosActive ? 500.ms : 200.ms,
            begin: _sosActive ? const Offset(1.0, 1.0) : const Offset(0.95, 0.95),
            end: _sosActive ? const Offset(0.95, 0.95) : const Offset(1.0, 1.0),
          ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      color: const Color(0xFF1A1A2E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MESH STATUS',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _connectedPeers > 0 ? Icons.check_circle : Icons.warning,
                  color: _connectedPeers > 0 ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _meshStatus,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            if (_connectedPeers > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Connected to $_connectedPeers device(s)',
                style: const TextStyle(fontSize: 12, color: Colors.green),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Card(
      color: const Color(0xFF1A1A2E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'LOCATION STATUS',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _locationObtained ? Icons.location_on : Icons.location_off,
                  color: _locationObtained ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _locationObtained
                      ? 'GPS acquired'
                      : 'No GPS - Will relay via mesh',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            if (_locationObtained && _latitude != null) ...[
              const SizedBox(height: 4),
              Text(
                '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
