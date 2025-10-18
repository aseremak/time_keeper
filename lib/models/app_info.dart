import 'dart:typed_data';

class AppInfo {
  final String packageName;
  final String appName;
  final int usageTimeInMinutes;
  final int? limitInMinutes;
  final bool isBlocked;
  final Uint8List? iconData;

  AppInfo({
    required this.packageName,
    required this.appName,
    this.usageTimeInMinutes = 0,
    this.limitInMinutes,
    this.isBlocked = false,
    this.iconData,
  });

  Map<String, dynamic> toJson() => {
        'packageName': packageName,
        'appName': appName,
        'usageTimeInMinutes': usageTimeInMinutes,
        'limitInMinutes': limitInMinutes,
        'isBlocked': isBlocked,
      };

  factory AppInfo.fromJson(Map<String, dynamic> json) => AppInfo(
        packageName: json['packageName'],
        appName: json['appName'],
        usageTimeInMinutes: json['usageTimeInMinutes'] ?? 0,
        limitInMinutes: json['limitInMinutes'],
        isBlocked: json['isBlocked'] ?? false,
      );

  AppInfo copyWith({
    String? packageName,
    String? appName,
    int? usageTimeInMinutes,
    int? limitInMinutes,
    bool? isBlocked,
    Uint8List? iconData,
  }) {
    return AppInfo(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      usageTimeInMinutes: usageTimeInMinutes ?? this.usageTimeInMinutes,
      limitInMinutes: limitInMinutes ?? this.limitInMinutes,
      isBlocked: isBlocked ?? this.isBlocked,
      iconData: iconData ?? this.iconData,
    );
  }

  bool get hasLimit => limitInMinutes != null;

  bool get isLimitExceeded =>
      hasLimit && usageTimeInMinutes >= limitInMinutes!;
}
