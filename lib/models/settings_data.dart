class SettingsData {
  final bool armed;
  final int autoCloseSeconds; // 0 = off

  SettingsData({required this.armed, required this.autoCloseSeconds});

  factory SettingsData.fromMap(Map<dynamic, dynamic> map) {
    return SettingsData(
      armed: map['armed'] ?? true,
      autoCloseSeconds: (map['autoCloseSeconds'] ?? 0).toInt(),
    );
  }
}