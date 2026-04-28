import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/distress_payload.dart';

class StatsPanel extends StatelessWidget {
  final List<dynamic> payloads;

  const StatsPanel({super.key, required this.payloads});

  @override
  Widget build(BuildContext context) {
    // Calculate stats
    final total = payloads.length;
    final critical = payloads.where((p) => p.severityIndex >= 8).length;
    final high = payloads.where((p) => p.severityIndex >= 5 && p.severityIndex < 8).length;
    final moderate = payloads.where((p) => p.severityIndex >= 2 && p.severityIndex < 5).length;
    final low = payloads.where((p) => p.severityIndex < 2).length;

    return Card(
      color: const Color(0xFF1A1A2E).withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'DISTRESS SIGNALS',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatRow('Total Signals', total.toString(), const Color(0xFF00E5FF)),
            const SizedBox(height: 8),
            _buildStatRow('Critical', critical.toString(), Colors.red),
            const SizedBox(height: 4),
            _buildStatRow('High', high.toString(), Colors.orange),
            const SizedBox(height: 4),
            _buildStatRow('Moderate', moderate.toString(), Colors.yellow),
            const SizedBox(height: 4),
            _buildStatRow('Low', low.toString(), Colors.green),
            const SizedBox(height: 12),
            const Divider(color: Colors.white24),
            const SizedBox(height: 8),
            _buildTrendIndicator(),
          ],
        ),
      ),
    ).animate().slideX(begin: -0.3, end: 0);
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendIndicator() {
    final trend = payloads.length > 10 ? 'Increasing' : 'Stable';
    final trendColor = payloads.length > 10 ? Colors.orange : Colors.green;

    return Row(
      children: [
        Icon(
          payloads.length > 10 ? Icons.trending_up : Icons.trending_flat,
          size: 16,
          color: trendColor,
        ),
        const SizedBox(width: 4),
        Text(
          'Trend: $trend',
          style: TextStyle(fontSize: 10, color: trendColor),
        ),
      ],
    );
  }
}
