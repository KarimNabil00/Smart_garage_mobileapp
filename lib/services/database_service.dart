import 'package:firebase_database/firebase_database.dart';
import '../models/commands_data.dart';
import '../models/parking_data.dart';
import '../models/settings_data.dart';

class DatabaseService {
  final DatabaseReference _ref =
      FirebaseDatabase.instance.ref('devices/parking');

  // Live sensors + status
  Stream<ParkingData?> parkingStream() {
    return _ref.onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return null;
      return ParkingData.fromMap(value as Map);
    });
  }

  // Live commands
  Stream<CommandsData> commandsStream() {
    return _ref.child('commands').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) {
        return CommandsData(
            entranceGate: 'CLOSE', exitGate: 'CLOSE', buzzer: false);
      }
      return CommandsData.fromMap(value as Map);
    });
  }

  // Live settings
  Stream<SettingsData> settingsStream() {
    return _ref.child('settings').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) {
        return SettingsData(armed: true, autoCloseSeconds: 0);
      }
      return SettingsData.fromMap(value as Map);
    });
  }

    // true = app is connected to Firebase, false = no internet
  Stream<bool> connectionStream() {
    return FirebaseDatabase.instance
        .ref('.info/connected')
        .onValue
        .map((event) => event.snapshot.value == true);
  }

  // Send commands
  Future<void> setEntranceGate(String state) =>
      _ref.child('commands/entranceGate').set(state);

  Future<void> setExitGate(String state) =>
      _ref.child('commands/exitGate').set(state);

  Future<void> setBuzzer(bool on) => _ref.child('commands/buzzer').set(on);

  // Change settings
  Future<void> setArmed(bool value) => _ref.child('settings/armed').set(value);

  Future<void> setAutoClose(int seconds) =>
      _ref.child('settings/autoCloseSeconds').set(seconds);
}