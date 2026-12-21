import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/catalog.dart';
import '../localization/egyptian_strings.dart';
import '../models/models.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_themes.dart';

class AppProvider extends ChangeNotifier {
  UserProfile profile = UserProfile();
  List<SubjectModel> subjects = [];
  List<StudyTask> tasks = [];
  List<FocusSessionRecord> sessions = [];
  List<CoinLogEntry> coinLogs = [];
  Set<String> unlockedAchievements = {};

  String? lastToastMessage;
  int toastCounter = 0;

  bool get isBoy => profile.isBoy;
  YallaThemeData get theme => AppThemes.byId(profile.themeId);

  String _todayKey() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  void loadAll() {
    final pRaw = StorageService.read('profile');
    if (pRaw is String) {
      profile = UserProfile.fromJson(jsonDecode(pRaw));
    }
    final sRaw = StorageService.read('subjects');
    if (sRaw is String) {
      subjects = (jsonDecode(sRaw) as List)
          .map((e) => SubjectModel.fromJson(e))
          .toList();
    }
    final tRaw = StorageService.read('tasks');
    if (tRaw is String) {
      tasks =
          (jsonDecode(tRaw) as List).map((e) => StudyTask.fromJson(e)).toList();
    }
    final fRaw = StorageService.read('sessions');
    if (fRaw is String) {
      sessions = (jsonDecode(fRaw) as List)
          .map((e) => FocusSessionRecord.fromJson(e))
          .toList();
    }
    final cRaw = StorageService.read('coinLogs');
    if (cRaw is String) {
      coinLogs = (jsonDecode(cRaw) as List)
          .map((e) => CoinLogEntry.fromJson(e))
          .toList();
    }
    final aRaw = StorageService.read('achievements');
    if (aRaw is String) {
      unlockedAchievements = Set<String>.from(jsonDecode(aRaw));
    }
    _checkStreakOnOpen();
    _syncNotifications();
    notifyListeners();
  }

  Future<void> _saveAll() async {
    await StorageService.write('profile', jsonEncode(profile.toJson()));
    await StorageService.write(
        'subjects', jsonEncode(subjects.map((e) => e.toJson()).toList()));
    await StorageService.write(
        'tasks', jsonEncode(tasks.map((e) => e.toJson()).toList()));
    await StorageService.write(
        'sessions', jsonEncode(sessions.map((e) => e.toJson()).toList()));
    await StorageService.write(
        'coinLogs', jsonEncode(coinLogs.map((e) => e.toJson()).toList()));
    await StorageService.write(
        'achievements', jsonEncode(unlockedAchievements.toList()));
  }

  void emitToast(String msg) {
    lastToastMessage = msg;
    toastCounter++;
    notifyListeners();
  }

  void _checkStreakOnOpen() {
    if (profile.lastActiveDate.isEmpty) return;
    final today = DateTime.now();
    final last = DateTime.tryParse(profile.lastActiveDate);
    if (last == null) return;
    final diff = DateTime(today.year, today.month, today.day)
        .difference(DateTime(last.year, last.month, last.day))
        .inDays;
    if (diff == 2 && profile.streakFreezes > 0 && profile.streak > 0) {
      profile.streakFreezes -= 1;
      profile.lastActiveDate = _todayKey();
      emitToast(EgyptianStrings.streakFreezeUsed(isBoy));
    } else if (diff >= 2) {
      profile.streak = 0;
    }
  }

  void _markActiveToday() {
    final today = _todayKey();
    if (profile.lastActiveDate == today) return;
    final last = DateTime.tryParse(profile.lastActiveDate);
    final now = DateTime.now();
    if (last != null) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(DateTime(last.year, last.month, last.day))
          .inDays;
      if (diff == 1) {
        profile.streak += 1;
      } else if (diff > 1) {
        profile.streak = 1;
      }
    } else {
      profile.streak = 1;
    }
    profile.lastActiveDate = today;
  }

  Future<void> completeOnboarding({
    required String name,
    required bool isBoy,
    required String themeId,
    required int dailyGoalMinutes,
  }) async {
    profile.name = name.trim().isEmpty ? (isBoy ? 'بطل' : 'بطلة') : name.trim();
    profile.isBoy = isBoy;
    profile.themeId = themeId;
    profile.dailyGoalMinutes = dailyGoalMinutes;
    profile.onboardingDone = true;
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> updateProfileBasics({
    required String name,
    required bool isBoy,
    required int dailyGoalMinutes,
  }) async {
    profile.name = name.trim();
    profile.isBoy = isBoy;
    profile.dailyGoalMinutes = dailyGoalMinutes;
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> setTheme(String themeId) async {
    profile.themeId = themeId;
    if (!profile.ownedItems.contains(themeId)) {
      profile.ownedItems.add(themeId);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> setCustomPhoto(String? path) async {
    profile.customPhotoPath = path;
    profile.useCustomPhoto = path != null;
    await _saveAll();
    notifyListeners();
  }

  Future<void> toggleUseCustomPhoto(bool value) async {
    if (value && profile.customPhotoPath == null) return;
    profile.useCustomPhoto = value;
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateTimerDefaults(int focusMin, int breakMin) async {
    profile.defaultFocusMinutes = focusMin.clamp(5, 120);
    profile.defaultBreakMinutes = breakMin.clamp(1, 30);
    await _saveAll();
    notifyListeners();
  }

  Future<void> updateNotificationSettings(bool enabled, int maxDaily) async {
    profile.notificationsEnabled = enabled;
    profile.maxDailyNotifications = maxDaily.clamp(1, 5);
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    profile.soundEnabled = enabled;
    await _saveAll();
    notifyListeners();
  }

  Future<void> setAmbience(String ambience) async {
    profile.selectedAmbience = ambience;
    await _saveAll();
    notifyListeners();
  }

  // Subjects CRUD
  Future<void> addSubject(SubjectModel s) async {
    subjects.add(s);
    await _saveAll();
    notifyListeners();
  }

  Future<void> incrementSubjectChapter(String id, int delta) async {
    final idx = subjects.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    subjects[idx].completedChapters =
        (subjects[idx].completedChapters + delta).clamp(0, subjects[idx].totalChapters);
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteSubject(String id) async {
    subjects.removeWhere((s) => s.id == id);
    await _saveAll();
    notifyListeners();
  }

  // Tasks CRUD
  Future<void> addTask(StudyTask t) async {
    tasks.insert(0, t);
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> updateTask(StudyTask updated) async {
    final idx = tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    tasks[idx] = updated;
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final idx = tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final t = tasks[idx];
    t.isDone = !t.isDone;
    if (t.isDone && !t.rewardClaimed) {
      t.rewardClaimed = true;
      _markActiveToday();
      _grantReward(
        coins: t.coinReward,
        xp: t.xpReward,
        reason: 'إكمال مهمة: ${t.title}',
        toast: EgyptianStrings.taskCompleted(isBoy, t.coinReward, t.xpReward),
      );
      _checkAchievements();
    }
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  // Focus Session completion
  Future<void> recordFocusSession({
    required int minutes,
    required String subject,
  }) async {
    final coins = (minutes * 1.2).round().clamp(5, 120);
    final xp = (minutes * 2).round().clamp(10, 200);
    final beforeGoal = minutesStudiedToday >= profile.dailyGoalMinutes;
    sessions.add(FocusSessionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      minutes: minutes,
      subject: subject,
      coinsEarned: coins,
    ));
    _markActiveToday();
    _grantReward(
      coins: coins,
      xp: xp,
      reason: 'جلسة تركيز ($minutes د) — $subject',
      toast: EgyptianStrings.focusDone(isBoy, coins),
    );
    _checkAchievements();
    final afterGoal = minutesStudiedToday >= profile.dailyGoalMinutes;
    if (!beforeGoal && afterGoal) {
      NotificationService.showGoalDoneInstant(isBoy);
    }
    await _saveAll();
    await _syncNotifications();
    notifyListeners();
  }

  // Shop Buy / Equip
  Future<bool> buyOrEquipItem(ShopItem item) async {
    if (item.category == 'powerup') {
      if (profile.coins < item.price) {
        emitToast(EgyptianStrings.notEnoughCoins(isBoy));
        return false;
      }
      profile.coins -= item.price;
      profile.streakFreezes += 1;
      coinLogs.insert(
        0,
        CoinLogEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          timestamp: DateTime.now(),
          amount: -item.price,
          reason: 'شراء: ${item.name}',
        ),
      );
      emitToast('تم شراء تجميد الـ Streak! معاك ${profile.streakFreezes} الآن ❄️');
      await _saveAll();
      notifyListeners();
      return true;
    }

    final owned = profile.ownedItems.contains(item.id) || item.price == 0;
    if (!owned) {
      if (profile.coins < item.price) {
        emitToast(EgyptianStrings.notEnoughCoins(isBoy));
        return false;
      }
      profile.coins -= item.price;
      profile.ownedItems.add(item.id);
      coinLogs.insert(
        0,
        CoinLogEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          timestamp: DateTime.now(),
          amount: -item.price,
          reason: 'شراء: ${item.name}',
        ),
      );
      emitToast(EgyptianStrings.shopBought(isBoy, item.name));
    }

    if (item.category == 'frame') profile.activeFrameId = item.id;
    if (item.category == 'outfit') profile.activeOutfitId = item.id;
    if (item.category == 'accessory') profile.activeAccessoryId = item.id;
    if (item.category == 'theme') profile.themeId = item.id;
    await _saveAll();
    notifyListeners();
    return true;
  }

  Future<bool> buyTheme(YallaThemeData t) async {
    final owned = profile.ownedItems.contains(t.id) || t.price == 0;
    if (!owned) {
      if (profile.coins < t.price) {
        emitToast(EgyptianStrings.notEnoughCoins(isBoy));
        return false;
      }
      profile.coins -= t.price;
      profile.ownedItems.add(t.id);
      coinLogs.insert(
        0,
        CoinLogEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          timestamp: DateTime.now(),
          amount: -t.price,
          reason: 'شراء ثيم: ${t.name}',
        ),
      );
      emitToast(EgyptianStrings.shopBought(isBoy, t.name));
    }
    profile.themeId = t.id;
    await _saveAll();
    notifyListeners();
    return true;
  }

  void _grantReward({
    required int coins,
    required int xp,
    required String reason,
    required String toast,
  }) {
    profile.coins += coins;
    profile.xp += xp;
    coinLogs.insert(
      0,
      CoinLogEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        amount: coins,
        reason: reason,
      ),
    );
    bool leveledUp = false;
    while (profile.xp >= profile.xpForNextLevel) {
      profile.xp -= profile.xpForNextLevel;
      profile.level += 1;
      leveledUp = true;
    }
    emitToast(leveledUp ? EgyptianStrings.levelUp(isBoy, profile.level) : toast);
  }

  void _checkAchievements() {
    final completedTasks = tasks.where((t) => t.isDone).length;
    final totalHours = totalStudyMinutes / 60.0;
    void tryUnlock(String id, bool cond) {
      if (!cond || unlockedAchievements.contains(id)) return;
      unlockedAchievements.add(id);
      final a = AppCatalog.achievements.firstWhere((e) => e.id == id);
      profile.coins += a.coinReward;
      profile.xp += a.xpReward;
      coinLogs.insert(
        0,
        CoinLogEntry(
          id: '${DateTime.now().millisecondsSinceEpoch}_$id',
          timestamp: DateTime.now(),
          amount: a.coinReward,
          reason: 'إنجاز: ${a.title}',
        ),
      );
      emitToast('إنجاز جديد: ${a.title} (+${a.coinReward} كوين)!');
    }

    tryUnlock('first_task', completedTasks >= 1);
    tryUnlock('first_focus', sessions.isNotEmpty);
    tryUnlock('streak_3', profile.streak >= 3);
    tryUnlock('streak_7', profile.streak >= 7);
    tryUnlock('hours_10', totalHours >= 10);
    tryUnlock('tasks_50', completedTasks >= 50);
  }

  // Computed stats
  int get totalStudyMinutes => sessions.fold(0, (s, r) => s + r.minutes);

  int get minutesStudiedToday {
    final today = _todayKey();
    return sessions
        .where((s) => DateFormat('yyyy-MM-dd').format(s.timestamp) == today)
        .fold(0, (sum, s) => sum + s.minutes);
  }

  int get completedTasksToday {
    final today = _todayKey();
    return tasks
        .where((t) =>
            t.isDone && DateFormat('yyyy-MM-dd').format(t.dueDate) == today)
        .length;
  }

  List<double> get last7DaysHours {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      final key = DateFormat('yyyy-MM-dd').format(d);
      final mins = sessions
          .where((s) => DateFormat('yyyy-MM-dd').format(s.timestamp) == key)
          .fold(0, (sum, s) => sum + s.minutes);
      return mins / 60.0;
    });
  }

  double get weekVsLastWeekPercent {
    final now = DateTime.now();
    final thisWeekStart = now.subtract(const Duration(days: 6));
    final lastWeekStart = now.subtract(const Duration(days: 13));
    final thisMins = sessions
        .where((s) => !s.timestamp.isBefore(thisWeekStart))
        .fold(0, (sum, s) => sum + s.minutes);
    final lastMins = sessions
        .where((s) =>
            !s.timestamp.isBefore(lastWeekStart) &&
            s.timestamp.isBefore(thisWeekStart))
        .fold(0, (sum, s) => sum + s.minutes);
    if (lastMins == 0) return thisMins > 0 ? 100.0 : 0.0;
    return ((thisMins - lastMins) / lastMins) * 100.0;
  }

  Map<String, dynamic> buildBackupPayload() => {
        'app': 'Yalla Da7',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'profile': profile.toJson(),
        'subjects': subjects.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'sessions': sessions.map((e) => e.toJson()).toList(),
        'coinLogs': coinLogs.map((e) => e.toJson()).toList(),
        'achievements': unlockedAchievements.toList(),
      };

  Future<bool> importBackupPayload(Map<String, dynamic> data) async {
    try {
      if (data['profile'] != null) {
        profile = UserProfile.fromJson(Map<String, dynamic>.from(data['profile']));
      }
      if (data['subjects'] is List) {
        subjects = (data['subjects'] as List)
            .map((e) => SubjectModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (data['tasks'] is List) {
        tasks = (data['tasks'] as List)
            .map((e) => StudyTask.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (data['sessions'] is List) {
        sessions = (data['sessions'] as List)
            .map((e) => FocusSessionRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (data['coinLogs'] is List) {
        coinLogs = (data['coinLogs'] as List)
            .map((e) => CoinLogEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (data['achievements'] is List) {
        unlockedAchievements = Set<String>.from(data['achievements']);
      }
      await _saveAll();
      await _syncNotifications();
      emitToast('تم استرجاع النسخة الاحتياطية بنجاح!');
      notifyListeners();
      return true;
    } catch (_) {
      emitToast('ملف النسخة الاحتياطية غير صالح.');
      return false;
    }
  }

  Future<void> resetAllData() async {
    await StorageService.clearAll();
    profile = UserProfile();
    subjects = [];
    tasks = [];
    sessions = [];
    coinLogs = [];
    unlockedAchievements = {};
    await NotificationService.cancelAll();
    notifyListeners();
  }

  Future<void> _syncNotifications() async {
    final hasStudiedToday = minutesStudiedToday > 0;
    final goalAchieved = minutesStudiedToday >= profile.dailyGoalMinutes;
    final hasIncomplete = tasks.any((t) => !t.isDone);
    await NotificationService.rescheduleSmartNotifications(
      profile: profile,
      hasStudiedToday: hasStudiedToday,
      goalAchievedToday: goalAchieved,
      hasIncompleteTasks: hasIncomplete,
    );
  }
}
