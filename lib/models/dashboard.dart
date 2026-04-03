class RecentActivity {
  final String title;
  final String description;
  final String time;

  const RecentActivity({
    required this.title,
    required this.description,
    required this.time,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> j) => RecentActivity(
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        time: j['time'] ?? '',
      );
}

class DashboardStats {
  final int totalChats;
  final int totalMessages;
  final int streakDays;
  final List<RecentActivity> recentActivity;

  const DashboardStats({
    required this.totalChats,
    required this.totalMessages,
    required this.streakDays,
    required this.recentActivity,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalChats: j['total_chats'] ?? 0,
        totalMessages: j['total_messages'] ?? 0,
        streakDays: j['streak_days'] ?? 0,
        recentActivity: (j['recent_activity'] as List? ?? [])
            .map((a) => RecentActivity.fromJson(a))
            .toList(),
      );
}
