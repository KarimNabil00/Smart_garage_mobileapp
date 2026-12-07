class ParkingData {
  final bool slot1;
  final bool slot2;
  final bool gas;
  final int lastSeen; // unix time in seconds

  ParkingData({
    required this.slot1,
    required this.slot2,
    required this.gas,
    required this.lastSeen,
  });

  bool get isOnline {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (now - lastSeen) < 30;
  }

  factory ParkingData.fromMap(Map<dynamic, dynamic> map) {
    final sensors = Map<dynamic, dynamic>.from(map['sensors'] ?? {});
    final status = Map<dynamic, dynamic>.from(map['status'] ?? {});

    return ParkingData(
      slot1: sensors['slot1'] ?? false,
      slot2: sensors['slot2'] ?? false,
      gas: sensors['gas'] ?? false,
      lastSeen: (status['lastSeen'] ?? 0).toInt(),
    );
  }
}