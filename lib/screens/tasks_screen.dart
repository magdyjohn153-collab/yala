import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/models.dart';
import '../core/providers/app_provider.dart';
import '../widgets/common_widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _subTab = 0; // 0: المهام, 1: المواد والامتحانات

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;

    return Scaffold(
      backgroundColor: theme.bg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.accent,
        foregroundColor: Colors.white,
        onPressed: () =>
            _subTab == 0 ? _showAddTaskDialog(context) : _showAddSubjectDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(_subTab == 0 ? 'مهمة جديدة' : 'مادة جديدة',
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _SegBtn(
                    label: 'المهام (${app.tasks.length})',
                    active: _subTab == 0,
                    theme: theme,
                    onTap: () => setState(() => _subTab = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SegBtn(
                    label: 'المواد والامتحانات (${app.subjects.length})',
                    active: _subTab == 1,
                    theme: theme,
                    onTap: () => setState(() => _subTab = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _subTab == 0
                  ? _buildTasksList(app)
                  : _buildSubjectsList(app),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksList(AppProvider app) {
    final theme = app.theme;
    if (app.tasks.isEmpty) {
      return Center(
        child: Text(
          'لسه مفيش مهام، اضغط «مهمة جديدة» وابدأ!',
          style: TextStyle(color: theme.muted, fontWeight: FontWeight.w700),
        ),
      );
    }
    return ListView.separated(
      itemCount: app.tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final t = app.tasks[i];
        return NeonCard(
          theme: theme,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                        decoration:
                            t.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${t.subject} • ${t.durationMinutes} د • ${t.difficulty == 'hard' ? 'صعبة' : t.difficulty == 'med' ? 'متوسطة' : 'سهلة'} (+${t.coinReward} كوين)',
                      style: TextStyle(color: theme.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: theme.danger),
                onPressed: () => app.deleteTask(t.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubjectsList(AppProvider app) {
    final theme = app.theme;
    if (app.subjects.isEmpty) {
      return Center(
        child: Text(
          'ضيف موادك الدراسية وتاريخ الامتحان عشان تتابع تقدمك!',
          style: TextStyle(color: theme.muted, fontWeight: FontWeight.w700),
        ),
      );
    }
    return ListView.separated(
      itemCount: app.subjects.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final s = app.subjects[i];
        final daysLeft = s.daysUntilExam;
        return NeonCard(
          theme: theme,
          borderColor: s.color.withOpacity(0.6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                          color: s.color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 15)),
                  ),
                  if (daysLeft != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: s.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        daysLeft >= 0
                            ? 'امتحان بعد $daysLeft يوم'
                            : 'عدّى الامتحان',
                        style: TextStyle(
                            color: s.color,
                            fontSize: 10,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        color: theme.muted, size: 20),
                    onPressed: () => app.deleteSubject(s.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المنهج: ${s.completedChapters} / ${s.totalChapters} فصل',
                    style: TextStyle(color: theme.muted, fontSize: 12),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                        onPressed: () => app.incrementSubjectChapter(s.id, -1),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_circle, color: s.color, size: 22),
                        onPressed: () => app.incrementSubjectChapter(s.id, 1),
                      ),
                    ],
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: s.progress,
                  minHeight: 7,
                  backgroundColor: Colors.white10,
                  color: s.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final app = context.read<AppProvider>();
    final titleCtrl = TextEditingController();
    final subjCtrl = TextEditingController(
        text: app.subjects.isNotEmpty ? app.subjects.first.name : 'عام');
    String diff = 'med';
    int dur = 30;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: app.theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('إضافة مهمة جديدة',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  hintText: 'مثال: حل 20 سؤال فيزياء',
                  filled: true,
                  fillColor: app.theme.surface2,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjCtrl,
                decoration: InputDecoration(
                  hintText: 'المادة',
                  filled: true,
                  fillColor: app.theme.surface2,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: diff,
                      dropdownColor: app.theme.surface2,
                      decoration: InputDecoration(
                        labelText: 'الصعوبة',
                        filled: true,
                        fillColor: app.theme.surface2,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'easy', child: Text('سهلة (+15 كوين)')),
                        DropdownMenuItem(
                            value: 'med', child: Text('متوسطة (+25 كوين)')),
                        DropdownMenuItem(
                            value: 'hard', child: Text('صعبة (+40 كوين)')),
                      ],
                      onChanged: (v) => setS(() => diff = v ?? 'med'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: dur,
                      dropdownColor: app.theme.surface2,
                      decoration: InputDecoration(
                        labelText: 'المدة',
                        filled: true,
                        fillColor: app.theme.surface2,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      items: [15, 25, 30, 45, 60, 90]
                          .map((m) =>
                              DropdownMenuItem(value: m, child: Text('$m دقيقة')))
                          .toList(),
                      onChanged: (v) => setS(() => dur = v ?? 30),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              NeonButton(
                label: 'حفظ المهمة',
                theme: app.theme,
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  app.addTask(StudyTask(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleCtrl.text.trim(),
                    subject: subjCtrl.text.trim().isEmpty
                        ? 'عام'
                        : subjCtrl.text.trim(),
                    difficulty: diff,
                    durationMinutes: dur,
                    dueDate: DateTime.now(),
                  ));
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context) {
    final app = context.read<AppProvider>();
    final nameCtrl = TextEditingController();
    int totalChapters = 10;
    DateTime? examDate;
    int selectedColor = 0xFFFF2E93;
    final colors = [
      0xFFFF2E93,
      0xFF38BDF8,
      0xFF22E58B,
      0xFFFFCF4A,
      0xFFA855F7,
      0xFFFF6B35,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: app.theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('مادة جديدة وعدّاد امتحان',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  hintText: 'اسم المادة (مثال: فيزياء)',
                  filled: true,
                  fillColor: app.theme.surface2,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: colors
                    .map((c) => GestureDetector(
                          onTap: () => setS(() => selectedColor = c),
                          child: Container(
                            margin: const EdgeInsets.only(left: 8),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(c),
                              shape: BoxShape.circle,
                              border: selectedColor == c
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('عدد الفصول: $totalChapters'),
                  Expanded(
                    child: Slider(
                      value: totalChapters.toDouble(),
                      min: 1,
                      max: 30,
                      activeColor: app.theme.accent,
                      onChanged: (v) => setS(() => totalChapters = v.round()),
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_rounded),
                label: Text(examDate == null
                    ? 'اختار تاريخ الامتحان (اختياري)'
                    : 'الامتحان: ${examDate!.year}-${examDate!.month}-${examDate!.day}'),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now().add(const Duration(days: 14)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (picked != null) setS(() => examDate = picked);
                },
              ),
              const SizedBox(height: 12),
              NeonButton(
                label: 'إضافة المادة',
                theme: app.theme,
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  app.addSubject(SubjectModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    colorValue: selectedColor,
                    totalChapters: totalChapters,
                    examDateIso: examDate?.toIso8601String(),
                  ));
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  final String label;
  final bool active;
  final dynamic theme;
  final VoidCallback onTap;

  const _SegBtn({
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
            fontSize: 12,
            color: active ? theme.accent : theme.muted,
          ),
        ),
      ),
    );
  }
}
