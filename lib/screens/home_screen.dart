import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alert_item.dart';
import '../models/parking_data.dart';
import '../services/alert_service.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../widgets/status_banner.dart';
import 'alerts_screen.dart';
import 'control_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _pages = const [
    DashboardScreen(),
    ControlScreen(),
    AlertsScreen(),
    SettingsScreen(),
  ];

  final _db = DatabaseService();
  final _alertService = AlertService();
  late final Stream<bool> _connectionStream = _db.connectionStream();

  StreamSubscription<ParkingData?>? _sub;
  Timer? _timer;
  ParkingData? _latest;

  // Titles of alerts active right now (so we popup only once per alert)
  Set<String> _activeAlerts = {};

  @override
  void initState() {
    super.initState();
    _sub = _db.parkingStream().listen((data) {
      _latest = data;
      _checkAlerts();
      if (mounted) setState(() {}); // refresh the offline banner
    });
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkAlerts();
      if (mounted) setState(() {});
    });
  }

  void _checkAlerts() {
    final data = _latest;
    if (data == null || !mounted) return;

    final alerts = _alertService.buildAlerts(data);
    final currentTitles = alerts.map((a) => a.title).toSet();

    final newAlerts =
        alerts.where((a) => !_activeAlerts.contains(a.title)).toList();

    _activeAlerts = currentTitles;

    if (newAlerts.isNotEmpty) _showPopup(newAlerts);
  }

  void _showPopup(List<AlertItem> alerts) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: alerts
              .map((a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(a.icon, color: a.color, size: 36),
                    title: Text(a.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: a.color)),
                    subtitle: Text(a.message),
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Dismiss'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _index = 2); // go to the Alerts tab
            },
            child: const Text('View alerts'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On the Control tab, warn if the module is offline
    final moduleOffline = _latest != null && !_latest!.isOnline;
    final showOfflineWarning = _index == 1 && moduleOffline;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Parking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          // No internet banner
          StreamBuilder<bool>(
            stream: _connectionStream,
            builder: (context, snapshot) {
              final disconnected = snapshot.hasData && snapshot.data == false;
              if (!disconnected) return const SizedBox.shrink();
              return const StatusBanner(
                icon: Icons.cloud_off,
                text: 'No internet connection. Data may be outdated.',
                color: Colors.red,
              );
            },
          ),
          // Module offline banner (Control tab only)
          if (showOfflineWarning)
            const StatusBanner(
              icon: Icons.wifi_off,
              text: 'Module is offline. Commands will not be applied now.',
              color: Colors.orange,
            ),
          Expanded(child: IndexedStack(index: _index, children: _pages)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.toggle_on), label: 'Control'),
          NavigationDestination(icon: Icon(Icons.warning_amber), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}