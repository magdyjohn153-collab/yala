import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/egyptian_strings.dart';
import '../core/providers/app_provider.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;
    final p = app.profile;
    final xpPct = (p.xp / p.xpForNextLevel).clamp(0.0, 1.0);
    final hrsToday = (app.minutesStudiedToday / 60.0).toStringAsFixed(1);
    final doneToday = app.tasks.where((t) => t.isDone).length;
    final upcomingExams = app.subjects
        .where((s) => s.daysUntilExam != null && s.daysUntilExam! >= 0)
        .toList()
      ..sort((a, b) => a.daysUntilExam!.compareTo(b.daysUntilExam!));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top header
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset('assets/images/app_icon.png',
                    width: 38, height: 38),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yalla Da7',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: theme.accent)),
                  Text('يلا دح',
                      style: TextStyle(color: theme.muted, fontSize: 11)),
                ],
              ),
              const Spacer(),
              CoinBadge(amount: p.coins, theme: theme),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => onNavigateTab(4),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: theme.accentSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.border),
                  ),
                  child: Text('LVL ${p.level}',
                      style: TextStyle(
                          color: theme.accent,
                          fontWeight: FontWeight.w900,
                          fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Hero Card
          NeonCard(
            theme: theme,
            gradient: LinearGradient(
              colors: [theme.accentSoft, theme.surface],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => onNavigateTab(4),
                  child: AvatarFrameWidget(
                      profile: p, theme: theme, size: 76),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        EgyptianStrings.homeGreeting(p.isBoy, p.name),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        EgyptianStrings.motivationalTag(p.isBoy),
                        style: TextStyle(color: theme.muted, fontSize: 11),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Level ${p.level}',
                              style: TextStyle(
                                  color: theme.accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11)),
                          Text('${p.xp} / ${p.xpForNextLevel} XP',
                              style:
                                  TextStyle(color: theme.muted, fontSize: 10)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: xpPct,
                          minHeight: 8,
                          backgroundColor: Colors.white10,
                          color: theme.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick Stats Row
          Row(
            children: [
              Expanded(
                child: NeonCard(
                  theme: theme,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/flame_3d.png',
                              width: 18, height: 18),
                          const SizedBox(width: 4),
                          Text('${p.streak} أيام',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFF9A3C))),
                        ],
                      ),
                      Text(
                        p.streakFreezes > 0
                            ? 'Streak (❄️ ${p.streakFreezes})'
                            : 'Study Streak',
                        style: TextStyle(color: theme.muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NeonCard(
                  theme: theme,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  child: Column(
                    children: [
                      Text('$hrsToday س',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: theme.accent)),
                      Text('مذاكرة النهارده',
                          style: TextStyle(color: theme.muted, fontSize: 10)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NeonCard(
                  theme: theme,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  child: Column(
                    children: [
                      Text('$doneToday/${app.tasks.length}',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: theme.emerald)),
                      Text('مهام مكتملة',
                          style: TextStyle(color: theme.muted, fontSize: 10)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Start Focus CTA
          NeonButton(
            label: 'ابدأ جلسة تركيز (${p.defaultFocusMinutes} دقيقة)',
            icon: Icons.play_arrow_rounded,
            theme: theme,
            height: 54,
            onPressed: () => onNavigateTab(2),
          ),
          const SizedBox(height: 14),

          // Exam Countdown Strip
          if (upcomingExams.isNotEmpty) ...[
            Text('عدّاد الامتحانات ⏳',
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: theme.text)),
            const SizedBox(height: 8),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: upcomingExams.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final s = upcomingExams[i];
                  return NeonCard(
                    theme: theme,
                    borderColor: s.color.withOpacity(0.6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(s.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 12)),
                        Text('فاضل ${s.daysUntilExam} يوم',
                            style: TextStyle(
                                color: s.color,
                                fontWeight: FontWeight.w900,
                                fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Daily Challenge
          NeonCard(
            theme: theme,
            borderColor: theme.gold.withOpacity(0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('التحدي اليومي',
                        style: TextStyle(
                            color: theme.gold, fontWeight: FontWeight.w900)),
                    Text('+50 كوين • +100 XP',
                        style: TextStyle(
                            color: theme.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('خلص 3 مهام النهارده أو وصل لهدفك اليومي (${p.dailyGoalMinutes} د)',
                    style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (doneToday / 3).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: Colors.white10,
                    color: theme.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Today's Tasks Preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('مهام اليوم',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: Text('عرض الكل', style: TextStyle(color: theme.accent)),
              ),
            ],
          ),
          if (app.tasks.isEmpty)
            NeonCard(
              theme: theme,
              child: Text(
                'لسه مفيش مهام النهارده — ضيف أول مهمة وخد كوينزك!',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.muted),
              ),
            )
          else
            ...app.tasks.take(4).map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: NeonCard(
                    theme: theme,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Checkbox(
                          value: t.isDone,
                          activeColor: theme.emerald,
                          onChanged: (_) => app.toggleTask(t.id),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  decoration: t.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                '${t.subject} • ${t.durationMinutes} د • +${t.coinReward} كوين',
                                style:
                                    TextStyle(color: theme.muted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
