import 'dart:async';
import 'package:flutter/material.dart';
import '../models/parking_data.dart';
import '../services/database_service.dart';
import '../widgets/info_card.dart';
import '../widgets/slot_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _db = DatabaseService();
  late final Stream<ParkingData?> _stream = _db.parkingStream();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Rebuild every 5 seconds so "online/offline" updates even if no new data arrives
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ParkingData?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
              child: Text('Could not load data. Check your internet.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(
              child: Text('No data found. Waiting for the parking module...'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color:
                  data.isOnline ? Colors.green.shade100 : Colors.grey.shade300,
              child: ListTile(
                leading: Icon(
                  data.isOnline ? Icons.wifi : Icons.wifi_off,
                  color: data.isOnline ? Colors.green : Colors.grey,
                ),
                title: Text(
                    data.isOnline ? 'Module is ONLINE' : 'Module is OFFLINE'),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: SlotCard(name: 'Left', occupied: data.slot1)),
                const SizedBox(width: 8),
                Expanded(child: SlotCard(name: 'Middle', occupied: data.slot2)),
                const SizedBox(width: 8),
                Expanded(child: SlotCard(name: 'Right', occupied: data.slot3)),
              ],
            ),
            const SizedBox(height: 16),
            InfoCard(
              icon: Icons.local_parking,
              title: 'Free slots',
              value: '${data.freeSlots} / 3',
              color: data.freeSlots == 0 ? Colors.red : Colors.green,
            ),
            InfoCard(
              icon: Icons.local_fire_department,
              title: 'Gas',
              value: data.gas ? 'DETECTED' : 'Normal',
              color: data.gas ? Colors.red : Colors.green,
            ),
          ],
        );
      },
    );
  }
}