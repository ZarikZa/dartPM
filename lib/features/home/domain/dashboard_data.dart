class DashboardData {
  const DashboardData({
    required this.studentName,
    required this.group,
    required this.completedTasks,
    required this.totalTasks,
    required this.notices,
    required this.serverTime,
    required this.tokenAttached,
    required this.tokenPreview,
  });

  final String studentName;
  final String group;
  final int completedTasks;
  final int totalTasks;
  final List<String> notices;
  final DateTime serverTime;
  final bool tokenAttached;
  final String tokenPreview;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final noticesRaw = json['notices'] as List<dynamic>? ?? const <dynamic>[];
    return DashboardData(
      studentName: json['studentName'] as String? ?? 'Неизвестный пользователь',
      group: json['group'] as String? ?? 'Неизвестная группа',
      completedTasks: json['completedTasks'] as int? ?? 0,
      totalTasks: json['totalTasks'] as int? ?? 0,
      notices: noticesRaw.map((e) => e.toString()).toList(),
      serverTime:
          DateTime.tryParse(json['serverTime'] as String? ?? '') ??
          DateTime.now(),
      tokenAttached: json['tokenAttached'] as bool? ?? false,
      tokenPreview: json['tokenPreview'] as String? ?? 'none',
    );
  }
}
