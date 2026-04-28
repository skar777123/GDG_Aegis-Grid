import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/firebase_service.dart';
import '../widgets/heatmap_layer.dart';
import '../widgets/stats_panel.dart';
import '../widgets/route_overlay.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    _listenToDistressSignals();
  }

  void _listenToDistressSignals() {
    final firebaseService = context.read<FirebaseService>();

    // Listen to real-time distress payloads
    firebaseService.distressPayloadsStream.listen((payloads) {
      if (!mounted) return;

      setState(() {
        _markers.clear();
        _circles.clear();

        for (final payload in payloads) {
          final markerId = MarkerId(payload.id);
          final severity = payload.severityIndex;

          _markers.add(
            Marker(
              markerId: markerId,
              position: LatLng(payload.latitude, payload.longitude),
              infoWindow: InfoWindow(
                title: 'SOS: ${payload.id}',
                snippet: 'Severity: ${severity.toStringAsFixed(1)} | Priority: ${payload.priorityLevel}',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(_getSeverityHue(severity)),
            ),
          );

          // Add heatmap circle
          _circles.add(
            Circle(
              circleId: CircleId('heatmap_${payload.id}'),
              center: LatLng(payload.latitude, payload.longitude),
              radius: 500 * (severity / 10),
              fillColor: _getSeverityColor(severity).withOpacity(0.3),
              strokeColor: _getSeverityColor(severity).withOpacity(0.6),
              strokeWidth: 2,
            ),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.shield_outlined, color: Color(0xFF00E5FF)),
            const SizedBox(width: 12),
            const Text('AEGIS-GRID'),
            const VerticalDivider(width: 32, color: Colors.white24),
            const Text('Command Center', style: TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          StreamBuilder<int>(
            stream: context.read<FirebaseService>().activeSignalsCount,
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: count > 0 ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning,
                      size: 16,
                      color: count > 0 ? Colors.red : Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$count Active',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.7749, -122.4194),
              zoom: 11,
            ),
            markers: _markers,
            circles: _circles,
            onMapCreated: (controller) => _mapController = controller,
            mapType: MapType.hybrid,
            myLocationEnabled: true,
            trafficEnabled: true,
          ),

          // Left panel - Stats
          Positioned(
            top: 16,
            left: 16,
            child: StreamBuilder<List<dynamic>>(
              stream: context.read<FirebaseService>().distressPayloadsStream,
              builder: (context, snapshot) {
                final payloads = snapshot.data ?? [];
                return StatsPanel(payloads: payloads);
              },
            ),
          ),

          // Right panel - Active routes
          Positioned(
            top: 16,
            right: 16,
            child: const RouteOverlay(),
          ),

          // Bottom legend
          Positioned(
            bottom: 16,
            left: 16,
            child: _buildLegend(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRouteDialog(),
        backgroundColor: const Color(0xFF00E5FF),
        child: const Icon(Icons.add_location, color: Colors.black),
      ),
    );
  }

  Widget _buildLegend() {
    return Card(
      color: const Color(0xFF1A1A2E).withOpacity(0.9),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SEVERITY LEGEND',
              style: TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildLegendItem('Critical (8-10)', Colors.red),
            const SizedBox(height: 4),
            _buildLegendItem('High (5-7)', Colors.orange),
            const SizedBox(height: 4),
            _buildLegendItem('Moderate (2-4)', Colors.yellow),
            const SizedBox(height: 4),
            _buildLegendItem('Low (0-2)', Colors.green),
          ],
        ),
      ),
    ).animate().slideX(begin: 0.2, end: 0);
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      ],
    );
  }

  void _showAddRouteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Optimize Supply Route'),
        content: const Text('This will calculate the optimal route for supply delivery based on current distress signals.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<FirebaseService>().requestRouteOptimization();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Route optimization requested')),
              );
            },
            child: const Text('Optimize'),
          ),
        ],
      ),
    );
  }

  double _getSeverityHue(double severity) {
    if (severity >= 8) return BitmapDescriptor.hueRed;
    if (severity >= 5) return BitmapDescriptor.hueOrange;
    if (severity >= 2) return BitmapDescriptor.hueYellow;
    return BitmapDescriptor.hueGreen;
  }

  Color _getSeverityColor(double severity) {
    if (severity >= 8) return Colors.red;
    if (severity >= 5) return Colors.orange;
    if (severity >= 2) return Colors.yellow;
    return Colors.green;
  }
}
