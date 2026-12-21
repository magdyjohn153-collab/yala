import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/providers/app_provider.dart';
import '../core/services/storage_service.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  bool _isBoy = true;
  int _dailyGoal = 120;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppProvider>().profile;
    _nameCtrl = TextEditingController(text: p.name);
    _isBoy = p.isBoy;
    _dailyGoal = p.dailyGoalMinutes;
  }

  Future<void> _exportBackup(AppProvider app) async {
    final file = await StorageService.exportBackupJson(app.buildBackupPayload());
    await Share.shareXFiles([XFile(file.path)],
        text: 'نسخة احتياطية لبياناتي في Yalla Da7');
    app.emitToast('تم تجهيز ملف النسخة الاحتياطية!');
  }

  Future<void> _importBackup(AppProvider app) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (res == null || res.files.single.path == null) return;
    final content = await File(res.files.single.path!).readAsString();
    final parsed = StorageService.parseBackup(content);
    if (parsed == null) {
      app.emitToast('ملف النسخة الاحتياطية غير صالح.');
      return;
    }
    await app.importBackupPayload(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;
    final p = app.profile;

    return Scaffold(
      backgroundColor: theme.bg,
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Info
            NeonCard(
              theme: theme,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('بيانات المستخدم',
                      style: TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'الاسم / اسم الشهرة',
                      filled: true,
                      fillColor: theme.surface2,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('ولد'),
                          selected: _isBoy,
                          onSelected: (_) => setState(() => _isBoy = true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('بنت'),
                          selected: !_isBoy,
                          onSelected: (_) => setState(() => _isBoy = false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الهدف اليومي'),
                      Text('${(_dailyGoal / 60).toStringAsFixed(1)} ساعة',
                          style: TextStyle(
                              color: theme.accent,
                              fontWeight: FontWeight.w900)),
                    ],
                  ),
                  Slider(
                    value: _dailyGoal.toDouble(),
                    min: 30,
                    max: 480,
                    divisions: 15,
                    activeColor: theme.accent,
                    onChanged: (v) => setState(() => _dailyGoal = v.round()),
                  ),
                  NeonButton(
                    label: 'حفظ البيانات وتحديث الإشعارات',
                    theme: theme,
                    height: 44,
                    onPressed: () {
                      app.updateProfileBasics(
                        name: _nameCtrl.text,
                        isBoy: _isBoy,
                        dailyGoalMinutes: _dailyGoal,
                      );
                      app.emitToast('تم حفظ بياناتك وإعادة جدولة الإشعارات!');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Notifications
            NeonCard(
              theme: theme,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('الإشعارات اليومية الذكية',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('تشتغل يوميًا حتى لو التطبيق مقفول',
                        style: TextStyle(color: theme.muted, fontSize: 11)),
                    value: p.notificationsEnabled,
                    activeColor: theme.accent,
                    onChanged: (v) => app.updateNotificationSettings(
                        v, p.maxDailyNotifications),
                  ),
                  if (p.notificationsEnabled) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الحد الأقصى يوميًا'),
                        Text('${p.maxDailyNotifications} إشعارات',
                            style: TextStyle(
                                color: theme.accent,
                                fontWeight: FontWeight.w900)),
                      ],
                    ),
                    Slider(
                      value: p.maxDailyNotifications.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      activeColor: theme.accent,
                      onChanged: (v) =>
                          app.updateNotificationSettings(true, v.round()),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Sound
            NeonCard(
              theme: theme,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('الأصوات والمؤثرات',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                value: p.soundEnabled,
                activeColor: theme.accent,
                onChanged: (v) => app.setSoundEnabled(v),
              ),
            ),
            const SizedBox(height: 12),

            // Backup Export / Import (Offline Protection)
            NeonCard(
              theme: theme,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('النسخ الاحتياطي المحلي (Backup)',
                      style: TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('احفظ تعبك والكوينز بتاعتك في ملف JSON على جهازك',
                      style: TextStyle(color: theme.muted, fontSize: 11)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('تصدير Backup'),
                          onPressed: () => _exportBackup(app),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('استيراد Backup'),
                          onPressed: () => _importBackup(app),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Reset Data with Confirmation
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.danger,
                side: BorderSide(color: theme.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.delete_forever_rounded),
              label: const Text('إعادة ضبط جميع البيانات',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: theme.surface,
                    title: const Text('تأكيد مسح البيانات'),
                    content: const Text(
                        'متأكد إنك عايز تمسح كل المهام والكوينز والإحصائيات؟ الخطوة دي ما ينفعش ترجع فيها.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('إلغاء')),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await app.resetAllData();
                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text('امسح كله',
                            style: TextStyle(color: theme.danger)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
