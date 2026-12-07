import 'package:flutter/material.dart';
import '../models/commands_data.dart';
import '../services/database_service.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  final _db = DatabaseService();
  late final Stream<CommandsData> _stream = _db.commandsStream();

  // Runs a command and shows a message if it fails
  Future<void> _send(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send command. Check internet.')),
      );
    }
  }

  // One card used for both doors
  Widget _gateCard({
    required String title,
    required IconData icon,
    required String current,
    required void Function(String) onChange,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 28),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'OPEN', label: Text('Open')),
                  ButtonSegment(value: 'CLOSE', label: Text('Close')),
                ],
                selected: {current},
                onSelectionChanged: (s) => onChange(s.first),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CommandsData>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load controls.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final cmd = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _gateCard(
              title: 'Entrance Door',
              icon: Icons.login,
              current: cmd.entranceGate,
              onChange: (v) => _send(() => _db.setEntranceGate(v)),
            ),
            _gateCard(
              title: 'Exit Door',
              icon: Icons.logout,
              current: cmd.exitGate,
              onChange: (v) => _send(() => _db.setExitGate(v)),
            ),

            // Buzzer control
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.notifications_active, size: 28),
                title: const Text('Buzzer',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                value: cmd.buzzer,
                onChanged: (v) => _send(() => _db.setBuzzer(v)),
              ),
            ),
          ],
        );
      },
    );
  }
}