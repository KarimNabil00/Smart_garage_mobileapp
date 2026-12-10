class ParkingData {
  final bool slot1; // Left
  final bool slot2; // Middle
  final bool slot3; // Right
  final bool gas;
  final int lastSeen; // unix time in seconds

  ParkingData({
    required this.slot1,
    required this.slot2,
    required this.slot3,
    required this.gas,
    required this.lastSeen,
  });

  bool get isOnline {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (now - lastSeen) < 30;
  }

  // How many slots are free (0 to 3)
  int get freeSlots =>
      [slot1, slot2, slot3].where((occupied) => !occupied).length;

  factory ParkingData.fromMap(Map<dynamic, dynamic> map) {
    final sensors = Map<dynamic, dynamic>.from(map['sensors'] ?? {});
    final status = Map<dynamic, dynamic>.from(map['status'] ?? {});

    return ParkingData(
      slot1: sensors['slot1'] ?? false,
      slot2: sensors['slot2'] ?? false,
      slot3: sensors['slot3'] ?? false,
      gas: sensors['gas'] ?? false,
      lastSeen: (status['lastSeen'] ?? 0).toInt(),
    );
  }
}