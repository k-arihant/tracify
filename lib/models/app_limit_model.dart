class AppLimit {
  final String packageName;
  final String appName;
  final int dailyLimitMinutes;
  final bool isEnabled;

  AppLimit({
    required this.packageName,
    required this.appName,
    required this.dailyLimitMinutes,
    this.isEnabled = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'packageName': packageName,
      'appName': appName,
      'dailyLimitMinutes': dailyLimitMinutes,
      'isEnabled': isEnabled,
    };
  }

  factory AppLimit.fromMap(Map<String, dynamic> map) {
    return AppLimit(
      packageName: map['packageName'] ?? '',
      appName: map['appName'] ?? '',
      dailyLimitMinutes: map['dailyLimitMinutes'] ?? 0,
      isEnabled: map['isEnabled'] ?? true,
    );
  }
}
