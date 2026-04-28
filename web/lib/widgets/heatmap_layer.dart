import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Heatmap layer widget for distress signal visualization
class HeatmapLayer extends StatelessWidget {
  final List<Map<String, double>> heatPoints;

  const HeatmapLayer({super.key, required this.heatPoints});

  @override
  Widget build(BuildContext context) {
    // Generate gradient circles for heatmap effect
    return Stack(
      children: heatPoints.map((point) {
        final severity = point['severity'] ?? 5.0;
        return Positioned(
          left: point['lng'] ?? 0,
          top: point['lat'] ?? 0,
          child: _buildHeatCircle(severity),
        );
      }).toList(),
    );
  }

  Widget _buildHeatCircle(double severity) {
    final color = _getHeatColor(severity);
    final radius = 50 * (severity / 10);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.6),
            color.withOpacity(0.3),
            color.withOpacity(0),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Color _getHeatColor(double severity) {
    if (severity >= 8) return Colors.red;
    if (severity >= 5) return Colors.orange;
    if (severity >= 2) return Colors.yellow;
    return Colors.green;
  }
}
