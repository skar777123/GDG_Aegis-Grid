import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Command Center Screen - Shows map with distress signals
/// In production, this would integrate with Firebase and Google Maps API
class CommandCenterScreen extends StatefulWidget {
  const CommandCenterScreen({super.key});

  @override
  State<CommandCenterScreen> createState() => _CommandCenterScreenState();
}

class _CommandCenterScreenState extends State<CommandCenterScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};

  // Mock distress locations for demo
  final List<Map<String, double>> _mockDistressLocations = [
    {'lat': 37.7749, 'lng': -122.4194, 'severity': 8.5},
    {'lat': 37.7849, 'lng': -122.4094, 'severity': 6.2},
    {'lat': 37.7649, 'lng': -122.4294, 'severity': 9.1},
    {'lat': 37.7549, 'lng': -122.4394, 'severity': 4.5},
    {'lat': 37.7949, 'lng': -122.3994, 'severity': 7.8},
  ];

  @override
  void initState() {
    super.initState();
    _loadDistressSignals();
  }

  void _loadDistressSignals() {
    setState(() {
      for (var i = 0; i < _mockDistressLocations.length; i++) {
        final location = _mockDistressLocations[i];
        final markerId = MarkerId('distress_$i');
        final severity = location['severity']!;

        _markers.add(
          Marker(
            markerId: markerId,
            position: LatLng(location['lat']!, location['lng']!),
            infoWindow: InfoWindow(
              title: 'SOS Signal',
              snippet: 'Severity: ${severity.toStringAsFixed(1)}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _getSeverityHue(severity),
            ),
          ),
        );

        // Add heatmap circle
        _circles.add(
          Circle(
            circleId: CircleId('heatmap_$i'),
            center: LatLng(location['lat']!, location['lng']!),
            radius: 500 * (severity / 10),
            fillColor: _getSeverityColor(severity).withOpacity(0.3),
            strokeColor: _getSeverityColor(severity).withOpacity(0.6),
            strokeWidth: 2,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Command Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDistressSignals,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.7749, -122.4194),
              zoom: 12,
            ),
            markers: _markers,
            circles: _circles,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            mapType: MapType.hybrid,
          ),

          // Stats overlay
          Positioned(
            top: 16,
            left: 16,
            child: Card(
              color: const Color(0xFF1A1A2E).withOpacity(0.9),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ACTIVE SIGNALS',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_markers.length}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00E5FF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Legend overlay
          Positioned(
            bottom: 16,
            right: 16,
            child: Card(
              color: const Color(0xFF1A1A2E).withOpacity(0.9),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildLegendItem('Critical (8-10)', Colors.red),
                    const SizedBox(height: 4),
                    _buildLegendItem('High (5-7)', Colors.orange),
                    const SizedBox(height: 4),
                    _buildLegendItem('Moderate (1-4)', Colors.yellow),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
      ],
    );
  }

  Color _getSeverityColor(double severity) {
    if (severity >= 8) return Colors.red;
    if (severity >= 5) return Colors.orange;
    return Colors.yellow;
  }

  double _getSeverityHue(double severity) {
    if (severity >= 8) return BitmapDescriptor.hueRed;
    if (severity >= 5) return BitmapDescriptor.hueOrange;
    return BitmapDescriptor.hueYellow;
  }
}
