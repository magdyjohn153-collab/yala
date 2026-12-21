import 'dart:async';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/egyptian_strings.dart';
import '../core/providers/app_provider.dart';
import '../widgets/common_widgets.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? _timer;
  late ConfettiController _confetti;
  bool _isFocusMode = true;
  bool _isRunning = false;
  int _customFocusMinutes = 25;
  int _customBreakMinutes = 5;
  int _remainingSeconds = 25 * 60;
  String _selectedSubject = 'عام';
  bool _syncedDefaults = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  int get _totalSeconds =>
      (_isFocusMode ? _customFocusMinutes : _customBreakMinutes) * 60;

  void _startOrPause(AppProvider app) {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    app.emitToast(EgyptianStrings.focusStart(app.isBoy));
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        _completeSession(app);
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  void _completeSession(AppProvider app) {
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
    if (_isFocusMode) {
      _confetti.play();
      app.recordFocusSession(
        minutes: _customFocusMinutes,
        subject: _selectedSubject,
      );
    } else {
      app.emitToast('انتهت الراحة! يلا نرجع نكسر الدنيا تاني 💪');
    }
  }

  void _resetWithFairnessCheck(AppProvider app) {
    if (_isRunning && _isFocusMode) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: app.theme.surface,
          title: const Text('استنى ثانية!'),
          content: Text(EgyptianStrings.focusEarlyExit(app.isBoy)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('هكمّل الجلسة'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _timer?.cancel();
                setState(() {
                  _isRunning = false;
                  _remainingSeconds = _totalSeconds;
                });
              },
              child: Text('إيقاف وإعادة',
                  style: TextStyle(color: app.theme.danger)),
            ),
          ],
        ),
      );
      return;
    }
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;

    if (!_syncedDefaults) {
      _customFocusMinutes = app.profile.defaultFocusMinutes;
      _customBreakMinutes = app.profile.defaultBreakMinutes;
      _remainingSeconds = _customFocusMinutes * 60;
      if (app.subjects.isNotEmpty) _selectedSubject = app.subjects.first.name;
      _syncedDefaults = true;
    }

    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final progress =
        (_totalSeconds == 0) ? 0.0 : (1 - _remainingSeconds / _totalSeconds);
    final estCoins = (_customFocusMinutes * 1.2).round().clamp(5, 120);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مؤقت التركيز',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
                  CoinBadge(amount: estCoins, theme: theme),
                ],
              ),
              const SizedBox(height: 12),

              // Mode Toggle
              Row(
                children: [
                  Expanded(
                    child: _ModeTab(
                      label: 'تركيز ($_customFocusMinutes د)',
                      active: _isFocusMode,
                      theme: theme,
                      onTap: _isRunning
                          ? null
                          : () => setState(() {
                                _isFocusMode = true;
                                _remainingSeconds = _customFocusMinutes * 60;
                              }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ModeTab(
                      label: 'راحة ($_customBreakMinutes د)',
                      active: !_isFocusMode,
                      theme: theme,
                      onTap: _isRunning
                          ? null
                          : () => setState(() {
                                _isFocusMode = false;
                                _remainingSeconds = _customBreakMinutes * 60;
                              }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Editable Session Duration Slider
              NeonCard(
                theme: theme,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isFocusMode
                              ? 'تعديل وقت جلسة التركيز'
                              : 'تعديل وقت الراحة',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                        Text(
                          _isFocusMode
                              ? '$_customFocusMinutes دقيقة'
                              : '$_customBreakMinutes دقيقة',
                          style: TextStyle(
                              color: theme.accent,
                              fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    Slider(
                      value: (_isFocusMode
                              ? _customFocusMinutes
                              : _customBreakMinutes)
                          .toDouble(),
                      min: _isFocusMode ? 5 : 1,
                      max: _isFocusMode ? 120 : 30,
                      activeColor: theme.accent,
                      onChanged: _isRunning
                          ? null
                          : (v) {
                              setState(() {
                                if (_isFocusMode) {
                                  _customFocusMinutes = v.round();
                                } else {
                                  _customBreakMinutes = v.round();
                                }
                                _remainingSeconds = _totalSeconds;
                              });
                              app.updateTimerDefaults(
                                  _customFocusMinutes, _customBreakMinutes);
                            },
                    ),
                    // Quick preset chips
                    Wrap(
                      spacing: 6,
                      children: (_isFocusMode
                              ? [15, 25, 45, 60, 90]
                              : [5, 10, 15, 20])
                          .map((m) => ActionChip(
                                label: Text('$m د',
                                    style: const TextStyle(fontSize: 11)),
                                backgroundColor: theme.surface2,
                                onPressed: _isRunning
                                    ? null
                                    : () {
                                        setState(() {
                                          if (_isFocusMode) {
                                            _customFocusMinutes = m;
                                          } else {
                                            _customBreakMinutes = m;
                                          }
                                          _remainingSeconds = _totalSeconds;
                                        });
                                        app.updateTimerDefaults(
                                            _customFocusMinutes,
                                            _customBreakMinutes);
                                      },
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Circular Neon Timer Ring
              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 228,
                      height: 228,
                      child: CircularProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        strokeWidth: 11,
                        backgroundColor: Colors.white10,
                        color: theme.accent,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$mins:$secs',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AvatarFrameWidget(
                          profile: app.profile,
                          theme: theme,
                          size: 64,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _resetWithFairnessCheck(app),
                    icon: const Icon(Icons.replay_rounded),
                    iconSize: 28,
                  ),
                  const SizedBox(width: 18),
                  GestureDetector(
                    onTap: () => _startOrPause(app),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                            colors: [theme.accent, theme.accent2]),
                        boxShadow: [
                          BoxShadow(color: theme.glow, blurRadius: 20),
                        ],
                      ),
                      child: Icon(
                        _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  IconButton.filledTonal(
                    onPressed: () => _completeSession(app),
                    icon: Icon(Icons.check_rounded, color: theme.emerald),
                    iconSize: 28,
                    tooltip: 'إنهاء الجلسة واستلام المكافأة',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Focus Ambience Selector
              NeonCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('صوت التركيز الخلفي',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ('silent', 'صامت 🔇'),
                        ('rain', 'مطر 🌧️'),
                        ('cafe', 'كافيه ☕'),
                        ('lofi', 'Lo-Fi 🎧'),
                      ].map((pair) {
                        final active = app.profile.selectedAmbience == pair.$1;
                        return ChoiceChip(
                          label: Text(pair.$2),
                          selected: active,
                          selectedColor: theme.accentSoft,
                          onSelected: (_) => app.setAmbience(pair.$1),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ConfettiWidget(
          confettiController: _confetti,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: [theme.accent, theme.accent2, theme.gold, theme.emerald],
        ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final dynamic theme;
  final VoidCallback? onTap;

  const _ModeTab({
    required this.label,
    required this.active,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? theme.accentSoft : theme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? theme.accent : theme.border),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: active ? theme.accent : theme.muted,
          ),
        ),
      ),
    );
  }
}
