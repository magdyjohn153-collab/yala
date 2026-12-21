import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/data/catalog.dart';
import '../core/localization/egyptian_strings.dart';
import '../core/providers/app_provider.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;
    final hours = app.last7DaysHours;
    final totalHrs = (app.totalStudyMinutes / 60.0).toStringAsFixed(1);
    final doneTasks = app.tasks.where((t) => t.isDone).length;
    final avgFocus = app.sessions.isEmpty
        ? 0
        : (app.totalStudyMinutes / app.sessions.length).round();
    final diffPct = app.weekVsLastWeekPercent;
    final dayLabels = ['1', '2', '3', '4', '5', '6', 'اليوم'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('لوحة الأداء والإحصائيات',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
          const SizedBox(height: 12),

          // Comparison Banner
          NeonCard(
            theme: theme,
            borderColor: diffPct >= 0
                ? theme.emerald.withOpacity(0.55)
                : theme.accent.withOpacity(0.45),
            child: Row(
              children: [
                Icon(
                  diffPct >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_flat_rounded,
                  color: diffPct >= 0 ? theme.emerald : theme.gold,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    EgyptianStrings.weekComparison(app.isBoy, diffPct),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Weekly Bar Chart
          NeonCard(
            theme: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ساعات المذاكرة آخر 7 أيام',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= dayLabels.length) {
                                return const SizedBox();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(dayLabels[idx],
                                    style: TextStyle(
                                        color: theme.muted, fontSize: 10)),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(
                        7,
                        (i) => BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: hours[i] == 0 ? 0.08 : hours[i],
                              width: 18,
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [theme.accent2, theme.accent],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KPI Grid
          Row(
            children: [
              Expanded(
                child: NeonCard(
                  theme: theme,
                  child: Column(
                    children: [
                      Text('$totalHrs س',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              color: theme.accent)),
                      Text('إجمالي الساعات',
                          style: TextStyle(color: theme.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeonCard(
                  theme: theme,
                  child: Column(
                    children: [
                      Text('$doneTasks',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              color: theme.emerald)),
                      Text('مهام مكتملة',
                          style: TextStyle(color: theme.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeonCard(
                  theme: theme,
                  child: Column(
                    children: [
                      Text('$avgFocus د',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              color: theme.gold)),
                      Text('متوسط التركيز',
                          style: TextStyle(color: theme.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Achievements Badges
          const Text('الإنجازات والشارات (Badges)',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AppCatalog.achievements.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.35,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (_, i) {
              final a = AppCatalog.achievements[i];
              final unlocked = app.unlockedAchievements.contains(a.id);
              return NeonCard(
                theme: theme,
                borderColor: unlocked ? theme.gold : theme.border,
                child: Opacity(
                  opacity: unlocked ? 1 : 0.45,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(a.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(a.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 12)),
                      Text(
                        unlocked ? 'مفتوح ✓' : '+${a.coinReward} كوين',
                        style: TextStyle(
                          color: unlocked ? theme.emerald : theme.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
