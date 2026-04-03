import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/dashboard.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardStats? _stats;
  List<Map<String, dynamic>>? _sentimentHistory;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiService().getDashboardStats(),
        ApiService().getSentimentHistory(limit: 20).catchError((_) => <String, dynamic>{}),
      ]);
      final stats = results[0] as DashboardStats;
      final sentRaw = results[1] as Map<String, dynamic>;
      final hist = (sentRaw['history'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      setState(() {
        _stats = stats;
        _sentimentHistory = hist;
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text('Failed to load dashboard',
                          style: const TextStyle(
                              fontSize: 16, color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    setState(() => _loading = true);
                    await _load();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text('Your Stats',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3)),
                      const SizedBox(height: 16),
                      _StatsGrid(stats: _stats!),
                      const SizedBox(height: 24),
                      if (_sentimentHistory != null &&
                          _sentimentHistory!.isNotEmpty) ...[
                        _SentimentSection(history: _sentimentHistory!),
                        const SizedBox(height: 24),
                      ],
                      if (_stats!.recentActivity.isNotEmpty) ...[
                        const Text('Recent Activity',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 12),
                        ..._stats!.recentActivity
                            .map((a) => _ActivityTile(activity: a)),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final DashboardStats stats;
  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': '💬', 'value': '${stats.totalChats}', 'label': 'Chats'},
      {'icon': '📝', 'value': '${stats.totalMessages}', 'label': 'Messages'},
      {'icon': '🔥', 'value': '${stats.streakDays}', 'label': 'Day Streak'},
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.95,
      children: items
          .map((it) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(it['icon']!,
                        style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 8),
                    Text(it['value']!,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.5)),
                    const SizedBox(height: 4),
                    Text(it['label']!,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            letterSpacing: 0.3)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

class _SentimentSection extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  const _SentimentSection({required this.history});

  @override
  Widget build(BuildContext context) {
    final total = history.length;
    final positive = history.where((h) =>
        h['label'] == 'positive' || (h['score'] ?? 0) > 0.3).length;
    final negative = history.where((h) =>
        h['label'] == 'negative' || (h['score'] ?? 0) < -0.3).length;
    final neutral = total - positive - negative;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sentiment Overview',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _SentBar(
                label: '😊 Positive',
                count: positive,
                total: total,
                color: AppColors.success,
              ),
              const SizedBox(width: 12),
              _SentBar(
                label: '😐 Neutral',
                count: neutral,
                total: total,
                color: AppColors.warning,
              ),
              const SizedBox(width: 12),
              _SentBar(
                label: '😔 Negative',
                count: negative,
                total: total,
                color: AppColors.danger,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SentBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _SentBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).round() : 0;
    return Expanded(
      child: Column(
        children: [
          Text('$pct%',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? count / total : 0,
              backgroundColor: color.withValues(alpha: 0.12),
              color: color,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final RecentActivity activity;
  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.history_rounded,
                size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(activity.description,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(activity.time,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
