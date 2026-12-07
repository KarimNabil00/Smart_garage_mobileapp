import 'package:flutter/material.dart';
import '../models/settings_data.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _db = DatabaseService();
  late final Stream<SettingsData> _stream = _db.settingsStream();

  // Value shown while the user is dragging the slider
  double? _dragValue;

  Future<void> _send(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save setting. Check internet.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SettingsData>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load settings.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final s = snapshot.data!;
        final sliderValue = _dragValue ?? s.autoCloseSeconds.toDouble();
        final seconds = sliderValue.round();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Armed switch
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.shield, size: 28),
                title: const Text('System armed',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: const Text('Turn the security system on or off'),
                value: s.armed,
                onChanged: (v) => _send(() => _db.setArmed(v)),
              ),
            ),

            // Auto-close slider
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.timer, size: 28),
                        SizedBox(width: 8),
                        Text('Auto-close gate',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(seconds == 0
                        ? 'Off: gates stay open until you close them'
                        : 'Gates close $seconds seconds after opening'),
                    Slider(
                      value: sliderValue,
                      min: 0,
                      max: 60,
                      divisions: 60,
                      label: seconds == 0 ? 'Off' : '$seconds s',
                      onChanged: (v) => setState(() => _dragValue = v),
                      onChangeEnd: (v) {
                        _send(() => _db.setAutoClose(v.round()));
                        setState(() => _dragValue = null);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}