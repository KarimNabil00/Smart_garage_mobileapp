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
  late final Stream<ParkingData?>_stream = _db.parkingStream();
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
        // 1. Error state
        if (snapshot.hasError) {
          return const Center(
              child: Text('Could not load data. Check your internet.'));
        }
        // 2. Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        // 3. Empty state
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: Text('No data found for the parking module.'));
        }

        // 4. Normal state
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Online / offline status
            Card(
              color: data.isOnline ? Colors.green.shade100 : Colors.grey.shade300,
              child: ListTile(
                leading: Icon(
                  data.isOnline ? Icons.wifi : Icons.wifi_off,
                  color: data.isOnline ? Colors.green : Colors.grey,
                ),
                title: Text(data.isOnline ? 'Module is ONLINE' : 'Module is OFFLINE'),
              ),
            ),
            const SizedBox(height: 16),

            // Parking slots
            Row(
              children: [
                Expanded(child: SlotCard(name: 'Slot 1', occupied: data.slot1)),
                const SizedBox(width: 12),
                Expanded(child: SlotCard(name: 'Slot 2', occupied: data.slot2)),
              ],
            ),
            const SizedBox(height: 16),

            // Sensors
            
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