import 'package:flutter/material.dart';
import '../models/alert_item.dart';
import '../models/parking_data.dart';

class AlertService {
  List<AlertItem> buildAlerts(ParkingData data) {
    final alerts = <AlertItem>[];

    if (data.gas) {
      alerts.add(AlertItem(
        title: 'Gas detected!',
        message: 'The gas sensor detected gas in the garage.',
        icon: Icons.local_fire_department,
        color: Colors.red,
      ));
    }

    if (!data.isOnline) {
      alerts.add(AlertItem(
        title: 'Module offline',
        message: 'The parking module has not reported for over 30 seconds.',
        icon: Icons.wifi_off,
        color: Colors.orange,
      ));
    }

    if (data.slot1 && data.slot2 && data.slot3) {
      alerts.add(AlertItem(
        title: 'Parking full',
        message: 'All 3 parking slots are occupied.',
        icon: Icons.block,
        color: Colors.blue,
      ));
    }

    return alerts;
  }
}