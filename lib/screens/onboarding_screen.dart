import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/app_provider.dart';
import '../core/theme/app_themes.dart';
import '../widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  bool _isBoy = true;
  String _themeId = 'pink';
  int _dailyGoalMinutes = 120;

  @override
  Widget build(BuildContext context) {
    final previewTheme = AppThemes.byId(_themeId);
    final app = context.read<AppProvider>();

    return Scaffold(
      backgroundColor: previewTheme.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 88,
                    height: 88,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'أهلًا بيك في Yalla Da7',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: previewTheme.accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'يلا نحول المذاكرة للعبة حقيقية ونلمّ اللي ورانا!',
                textAlign: TextAlign.center,
                style: TextStyle(color: previewTheme.muted, fontSize: 13),
              ),
              const SizedBox(height: 22),

              // Name Input
              NeonCard(
                theme: previewTheme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('تحب نناديك بإيه؟',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: previewTheme.text)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameCtrl,
                      style: TextStyle(color: previewTheme.text),
                      decoration: InputDecoration(
                        hintText: 'اسمك أو اسم الشهرة...',
                        hintStyle: TextStyle(color: previewTheme.muted),
                        filled: true,
                        fillColor: previewTheme.surface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: previewTheme.border),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Gender & Avatar selection
              NeonCard(
                theme: previewTheme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اختار شخصيتك (بيغيّر الكلام والإشعارات)',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: previewTheme.text)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _AvatarChoiceCard(
                            label: 'ولد',
                            imagePath: 'assets/images/avatar_boy.png',
                            selected: _isBoy,
                            theme: previewTheme,
                            onTap: () => setState(() => _isBoy = true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AvatarChoiceCard(
                            label: 'بنت',
                            imagePath: 'assets/images/avatar_girl.png',
                            selected: !_isBoy,
                            theme: previewTheme,
                            onTap: () => setState(() => _isBoy = false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Free Theme Picker
              NeonCard(
                theme: previewTheme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اختار ثيمك المجاني المفضل',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: previewTheme.text)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ThemePill(
                            label: 'Pink Neon',
                            color: AppThemes.pink.accent,
                            selected: _themeId == 'pink',
                            theme: previewTheme,
                            onTap: () => setState(() => _themeId = 'pink'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ThemePill(
                            label: 'Black Neon',
                            color: AppThemes.black.accent,
                            selected: _themeId == 'black',
                            theme: previewTheme,
                            onTap: () => setState(() => _themeId = 'black'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Daily Goal Slider
              NeonCard(
                theme: previewTheme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('هدف المذاكرة اليومي',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: previewTheme.text)),
                        Text(
                          '${(_dailyGoalMinutes / 60).toStringAsFixed(1)} ساعة',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: previewTheme.accent),
                        ),
                      ],
                    ),
                    Slider(
                      value: _dailyGoalMinutes.toDouble(),
                      min: 30,
                      max: 480,
                      divisions: 15,
                      activeColor: previewTheme.accent,
                      onChanged: (v) =>
                          setState(() => _dailyGoalMinutes = v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              NeonButton(
                label: 'يلا نبدأ الدحّ! 🚀',
                theme: previewTheme,
                height: 54,
                onPressed: () {
                  app.completeOnboarding(
                    name: _nameCtrl.text,
                    isBoy: _isBoy,
                    themeId: _themeId,
                    dailyGoalMinutes: _dailyGoalMinutes,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarChoiceCard extends StatelessWidget {
  final String label;
  final String imagePath;
  final bool selected;
  final YallaThemeData theme;
  final VoidCallback onTap;

  const _AvatarChoiceCard({
    required this.label,
    required this.imagePath,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? theme.accentSoft : theme.surface2,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? theme.accent : theme.border,
            width: selected ? 2.2 : 1,
          ),
        ),
        child: Column(
          children: [
            ClipOval(
              child: Image.asset(
                imagePath,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? theme.accent : theme.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemePill extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final YallaThemeData theme;
  final VoidCallback onTap;

  const _ThemePill({
    required this.label,
    required this.color,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.2) : theme.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : theme.border, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w800, color: theme.text),
            ),
          ],
        ),
      ),
    );
  }
}
