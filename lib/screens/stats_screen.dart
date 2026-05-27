import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, RefreshIndicator;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/stats_provider.dart';
import '../widgets/stats_chart.dart';
import '../utils/constants.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<StatsProvider>().loadStats(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppConstants.bgColor,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('统计', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
        border: null,
        backgroundColor: AppConstants.bgColor,
      ),
      child: SafeArea(
        child: Consumer<StatsProvider>(
          builder: (context, stats, _) {
            return RefreshIndicator(
              onRefresh: () => stats.loadStats(),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 8),
                  // Summary cards
                  Row(
                    children: [
                      Expanded(child: _Card(icon: Icons.timer_outlined, value: '${stats.todayPomodoros}', label: '今日番茄', color: AppConstants.focusColor)),
                      const SizedBox(width: 10),
                      Expanded(child: _Card(icon: Icons.schedule, value: _fmt(stats.totalFocusMinutes), label: '总时长', color: AppConstants.longBreakColor)),
                      const SizedBox(width: 10),
                      Expanded(child: _Card(icon: Icons.local_fire_department, value: '${stats.streakDays}', label: '连续天数', color: CupertinoColors.systemOrange)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text('本周', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppConstants.textPrimary)),
                  const SizedBox(height: 12),
                  StatsChart(weeklyStats: stats.weeklyStats),
                  if (stats.recentSessions.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const Text('最近', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppConstants.textPrimary)),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppConstants.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
                      ),
                      child: Column(
                        children: stats.recentSessions.take(10).map((s) {
                          final typeLabel = s.type == 'focus' ? '专注' : s.type == 'short_break' ? '短休' : '长休';
                          final typeColor = s.type == 'focus' ? AppConstants.focusColor : s.type == 'short_break' ? AppConstants.shortBreakColor : AppConstants.longBreakColor;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppConstants.dividerColor, width: 0.5))),
                            child: Row(
                              children: [
                                Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: typeColor)),
                                const SizedBox(width: 10),
                                Expanded(child: Text(typeLabel, style: const TextStyle(fontSize: 14, color: AppConstants.textPrimary))),
                                Text('${s.durationSeconds ~/ 60}分', style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary)),
                                const SizedBox(width: 10),
                                Text(DateFormat('MM/dd HH:mm').format(s.startedAt), style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _fmt(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    return h > 0 ? '${h}h' : '${m}min';
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _Card({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: AppConstants.cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.1)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppConstants.textPrimary, letterSpacing: -0.5)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary)),
        ],
      ),
    );
  }
}
