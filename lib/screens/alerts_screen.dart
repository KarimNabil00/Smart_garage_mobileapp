import 'dart:async';
import 'package:flutter/material.dart';
import '../models/parking_data.dart';
import '../services/alert_service.dart';
import '../services/database_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final _db = DatabaseService();
  final _alertService = AlertService();
  late final Stream<ParkingData?> _stream = _db.parkingStream();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Re-check every 5 seconds so the "offline" alert appears by itself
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
              child: Text('Could not load alerts. Check your internet.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: Text('No data found for the parking module.'));
        }

        final alerts = _alertService.buildAlerts(data);

        // Empty state: everything is fine
        if (alerts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 80, color: Colors.green),
                SizedBox(height: 12),
                Text('No alerts. Everything is fine.',
                    style: TextStyle(fontSize: 18)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: alerts.length,
          itemBuilder: (context, i) {
            final a = alerts[i];
            return Card(
              color: a.color.withOpacity(0.15),
              child: ListTile(
                leading: Icon(a.icon, color: a.color, size: 36),
                title: Text(a.title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: a.color)),
                subtitle: Text(a.message),
              ),
            );
          },
        );
      },
    );
  }
}