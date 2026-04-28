import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/firebase_service.dart';

class RouteOverlay extends StatelessWidget {
  const RouteOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: context.read<FirebaseService>().activeRoutes,
      builder: (context, snapshot) {
        final routes = snapshot.data ?? [];

        if (routes.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          color: const Color(0xFF1A1A2E).withOpacity(0.95),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'ACTIVE ROUTES',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                ...routes.take(3).map((route) => _buildRouteCard(route)),
              ],
            ),
          ),
        ).animate().slideX(begin: 0.3, end: 0);
      },
    );
  }

  Widget _buildRouteCard(Map<String, dynamic> route) {
    final waypoints = route['waypoints'] as List? ?? [];
    final duration = route['estimatedDurationMinutes'] as int? ?? 0;
    final distance = route['distanceKm'] as double? ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF00E5FF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route, size: 16, color: Color(0xFF00E5FF)),
              const SizedBox(width: 4),
              Text(
                '${waypoints.length} stops',
                style: const TextStyle(fontSize: 11, color: Color(0xFF00E5FF)),
              ),
              const Spacer(),
              Text(
                '$duration min',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${distance.toStringAsFixed(1)} km',
            style: const TextStyle(fontSize: 10, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}
