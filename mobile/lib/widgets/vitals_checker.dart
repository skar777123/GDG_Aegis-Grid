import 'package:flutter/material.dart';

import '../models/distress_payload.dart';

class VitalsChecker extends StatefulWidget {
  final VitalSigns vitals;
  final Function(VitalSigns) onVitalsChanged;

  const VitalsChecker({
    super.key,
    required this.vitals,
    required this.onVitalsChanged,
  });

  @override
  State<VitalsChecker> createState() => _VitalsCheckerState();
}

class _VitalsCheckerState extends State<VitalsChecker> {
  void _toggleVital(String vital) {
    VitalSigns newVitals;
    switch (vital) {
      case 'bleeding':
        newVitals = VitalSigns(
          isBleeding: !widget.vitals.isBleeding,
          hasDifficultyBreathing: widget.vitals.hasDifficultyBreathing,
          isUnconscious: widget.vitals.isUnconscious,
          hasBurns: widget.vitals.hasBurns,
          hasBrokenBones: widget.vitals.hasBrokenBones,
          additionalSymptoms: widget.vitals.additionalSymptoms,
        );
        break;
      case 'breathing':
        newVitals = VitalSigns(
          isBleeding: widget.vitals.isBleeding,
          hasDifficultyBreathing: !widget.vitals.hasDifficultyBreathing,
          isUnconscious: widget.vitals.isUnconscious,
          hasBurns: widget.vitals.hasBurns,
          hasBrokenBones: widget.vitals.hasBrokenBones,
          additionalSymptoms: widget.vitals.additionalSymptoms,
        );
        break;
      case 'unconscious':
        newVitals = VitalSigns(
          isBleeding: widget.vitals.isBleeding,
          hasDifficultyBreathing: widget.vitals.hasDifficultyBreathing,
          isUnconscious: !widget.vitals.isUnconscious,
          hasBurns: widget.vitals.hasBurns,
          hasBrokenBones: widget.vitals.hasBrokenBones,
          additionalSymptoms: widget.vitals.additionalSymptoms,
        );
        break;
      case 'burns':
        newVitals = VitalSigns(
          isBleeding: widget.vitals.isBleeding,
          hasDifficultyBreathing: widget.vitals.hasDifficultyBreathing,
          isUnconscious: widget.vitals.isUnconscious,
          hasBurns: !widget.vitals.hasBurns,
          hasBrokenBones: widget.vitals.hasBrokenBones,
          additionalSymptoms: widget.vitals.additionalSymptoms,
        );
        break;
      case 'bones':
        newVitals = VitalSigns(
          isBleeding: widget.vitals.isBleeding,
          hasDifficultyBreathing: widget.vitals.hasDifficultyBreathing,
          isUnconscious: widget.vitals.isUnconscious,
          hasBurns: widget.vitals.hasBurns,
          hasBrokenBones: !widget.vitals.hasBrokenBones,
          additionalSymptoms: widget.vitals.additionalSymptoms,
        );
        break;
      default:
        return;
    }
    widget.onVitalsChanged(newVitals);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1A1A2E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'INJURY ASSESSMENT',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getSeverityColor(widget.vitals.criticalityScore),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Severity: ${widget.vitals.criticalityScore}/10',
                    style: const TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildVitalTile(
              icon: Icons.bloodtype,
              label: 'Bleeding',
              vital: 'bleeding',
              isActive: widget.vitals.isBleeding,
            ),
            _buildVitalTile(
              icon: Icons.air,
              label: 'Difficulty Breathing',
              vital: 'breathing',
              isActive: widget.vitals.hasDifficultyBreathing,
            ),
            _buildVitalTile(
              icon: Icons.remove_red_eye,
              label: 'Unconscious',
              vital: 'unconscious',
              isActive: widget.vitals.isUnconscious,
            ),
            _buildVitalTile(
              icon: Icons.local_fire_department,
              label: 'Burns',
              vital: 'burns',
              isActive: widget.vitals.hasBurns,
            ),
            _buildVitalTile(
              icon: Icons.accessibility_new,
              label: 'Broken Bones',
              vital: 'bones',
              isActive: widget.vitals.hasBrokenBones,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalTile({
    required IconData icon,
    required String label,
    required String vital,
    required bool isActive,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: isActive ? Colors.red : Colors.white54),
      title: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.white70,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: Transform.scale(
        scale: 0.8,
        child: Switch(
          value: isActive,
          onChanged: (_) => _toggleVital(vital),
          activeColor: Colors.red,
        ),
      ),
    );
  }

  Color _getSeverityColor(int score) {
    if (score >= 7) return Colors.red;
    if (score >= 4) return Colors.orange;
    if (score >= 1) return Colors.yellow;
    return Colors.green;
  }
}
