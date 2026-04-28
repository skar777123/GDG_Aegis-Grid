import 'package:flutter/material.dart';

import '../models/distress_payload.dart';

class SupplySelector extends StatefulWidget {
  final List<SupplyNeed> selectedSupplies;
  final Function(List<SupplyNeed>) onSuppliesChanged;

  const SupplySelector({
    super.key,
    required this.selectedSupplies,
    required this.onSuppliesChanged,
  });

  @override
  State<SupplySelector> createState() => _SupplySelectorState();
}

class _SupplySelectorState extends State<SupplySelector> {
  final Map<SupplyType, String> _supplyLabels = {
    SupplyType.water: 'Water',
    SupplyType.food: 'Food',
    SupplyType.insulin: 'Insulin',
    SupplyType.blood: 'Blood',
    SupplyType.antibiotics: 'Antibiotics',
    SupplyType.bandages: 'Bandages',
    SupplyType.shelter: 'Shelter',
    SupplyType.other: 'Other',
  };

  final Map<SupplyType, IconData> _supplyIcons = {
    SupplyType.water: Icons.water_drop,
    SupplyType.food: Icons.lunch_dining,
    SupplyType.insulin: Icons.medication,
    SupplyType.blood: Icons.bloodtype,
    SupplyType.antibiotics: Icons.healing,
    SupplyType.bandages: Icons.bandage,
    SupplyType.shelter: Icons.home,
    SupplyType.other: Icons.help,
  };

  final Map<SupplyType, String> _urgencyHints = {
    SupplyType.water: '24 hrs',
    SupplyType.food: '72 hrs',
    SupplyType.insulin: '4 hrs',
    SupplyType.blood: '2 hrs',
    SupplyType.antibiotics: '12 hrs',
    SupplyType.bandages: '48 hrs',
    SupplyType.shelter: '24 hrs',
    SupplyType.other: '24 hrs',
  };

  void _toggleSupply(SupplyType type) {
    final existing = widget.selectedSupplies.where((s) => s.type == type).toList();
    List<SupplyNeed> newSupplies;

    if (existing.isEmpty) {
      // Add new supply
      newSupplies = [
        ...widget.selectedSupplies,
        SupplyNeed(
          type: type,
          hoursUntilDepletion: _getHoursForType(type),
        ),
      ];
    } else {
      // Remove existing
      newSupplies = widget.selectedSupplies.where((s) => s.type != type).toList();
    }

    widget.onSuppliesChanged(newSupplies);
  }

  double _getHoursForType(SupplyType type) {
    switch (type) {
      case SupplyType.insulin:
        return 4.0;
      case SupplyType.blood:
        return 2.0;
      case SupplyType.antibiotics:
        return 12.0;
      case SupplyType.water:
        return 24.0;
      case SupplyType.shelter:
        return 24.0;
      case SupplyType.bandages:
        return 48.0;
      case SupplyType.food:
        return 72.0;
      case SupplyType.other:
        return 24.0;
    }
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
            const Text(
              'NEEDED SUPPLIES',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _supplyLabels.entries.map((entry) {
                final isSelected = widget.selectedSupplies.any((s) => s.type == entry.key);
                return _buildSupplyChip(entry.key, entry.value, isSelected);
              }).toList(),
            ),
            if (widget.selectedSupplies.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(color: Colors.white24),
              const SizedBox(height: 8),
              ...widget.selectedSupplies.map((supply) => _buildSelectedSupply(supply)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSupplyChip(SupplyType type, String label, bool isSelected) {
    return GestureDetector(
      onTap: () => _toggleSupply(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _supplyIcons[type],
              size: 16,
              color: isSelected ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedSupply(SupplyNeed supply) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            _supplyIcons[supply.type],
            size: 20,
            color: const Color(0xFF00E5FF),
          ),
          const SizedBox(width: 8),
          Text(
            _supplyLabels[supply.type]!,
            style: const TextStyle(fontSize: 14),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _getUrgencyColor(supply.hoursUntilDepletion),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Urgent: ${_urgencyHints[supply.type]}',
              style: const TextStyle(fontSize: 10, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Color _getUrgencyColor(double hours) {
    if (hours <= 4) return Colors.red;
    if (hours <= 12) return Colors.orange;
    return Colors.yellow;
  }
}
