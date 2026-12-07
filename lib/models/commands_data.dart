class CommandsData {
  final String entranceGate; // "OPEN" or "CLOSE"
  final String exitGate; // "OPEN" or "CLOSE"
  final bool buzzer;

  CommandsData({
    required this.entranceGate,
    required this.exitGate,
    required this.buzzer,
  });

  factory CommandsData.fromMap(Map<dynamic, dynamic> map) {
    return CommandsData(
      entranceGate: map['entranceGate'] ?? 'CLOSE',
      exitGate: map['exitGate'] ?? 'CLOSE',
      buzzer: map['buzzer'] ?? false,
    );
  }
}