import 'package:flutter/material.dart';

class SlotCard extends StatelessWidget {
  final String name;
  final bool occupied;

  const SlotCard({super.key, required this.name, required this.occupied});

  @override
  Widget build(BuildContext context) {
    final color = occupied ? Colors.red : Colors.green;
    return Card(
      color: color.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car, size: 40, color: color),
            const SizedBox(height: 8),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(occupied ? 'Occupied' : 'Free', style: TextStyle(color: color)),
          ],
        ),
      ),
    );
  }
}