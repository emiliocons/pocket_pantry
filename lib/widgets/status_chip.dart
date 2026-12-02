import 'package:flutter/material.dart';

import '../logic/pantry_rules.dart';

// Coloured label: Expired = red, Soon = orange, OK = green.
class StatusChip extends StatelessWidget {
  final ItemStatus status;
  const StatusChip({super.key, required this.status});

  Color get color => switch (status) {
        ItemStatus.expired => Colors.red,
        ItemStatus.soon => Colors.orange,
        ItemStatus.ok => Colors.green,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel(status),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}