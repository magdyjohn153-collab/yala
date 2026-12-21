import 'package:flutter/material.dart';

class UserProfile {
  String name;
  bool isBoy;
  String themeId;
  int dailyGoalMinutes;
  bool onboardingDone;
  int coins;
  int xp;
  int level;
  int streak;
  int streakFreezes;
  String lastActiveDate;
  String? customPhotoPath;
  bool useCustomPhoto;
  String activeFrameId;
  String activeOutfitId;
  String activeAccessoryId;
  List<String> ownedItems;
  int defaultFocusMinutes;
  int defaultBreakMinutes;
  bool notificationsEnabled;
  int maxDailyNotifications;
  bool soundEnabled;
  String selectedAmbience; // silent, rain, cafe, lofi

  UserProfile({
    this.name = '',
    this.isBoy = true,
    this.themeId = 'pink',
    this.dailyGoalMinutes = 120,
    this.onboardingDone = false,
    this.coins = 100,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    this.streakFreezes = 0,
    this.lastActiveDate = '',
    this.customPhotoPath,
    this.useCustomPhoto = false,
    this.activeFrameId = 'frame_free',
    this.activeOutfitId = 'outfit_neon_pink',
    this.activeAccessoryId = 'acc_none',
    List<String>? ownedItems,
    this.defaultFocusMinutes = 25,
    this.defaultBreakMinutes = 5,
    this.notificationsEnabled = true,
    this.maxDailyNotifications = 3,
    this.soundEnabled = true,
    this.selectedAmbience = 'silent',
  }) : ownedItems = ownedItems ??
            ['pink', 'black', 'frame_free', 'outfit_neon_pink', 'acc_none'];

  int get xpForNextLevel => 200 + (level - 1) * 100;

  Map<String, dynamic> toJson() => {
        'name': name,
        'isBoy': isBoy,
        'themeId': themeId,
        'dailyGoalMinutes': dailyGoalMinutes,
        'onboardingDone': onboardingDone,
        'coins': coins,
        'xp': xp,
        'level': level,
        'streak': streak,
        'streakFreezes': streakFreezes,
        'lastActiveDate': lastActiveDate,
        'customPhotoPath': customPhotoPath,
        'useCustomPhoto': useCustomPhoto,
        'activeFrameId': activeFrameId,
        'activeOutfitId': activeOutfitId,
        'activeAccessoryId': activeAccessoryId,
        'ownedItems': ownedItems,
        'defaultFocusMinutes': defaultFocusMinutes,
        'defaultBreakMinutes': defaultBreakMinutes,
        'notificationsEnabled': notificationsEnabled,
        'maxDailyNotifications': maxDailyNotifications,
        'soundEnabled': soundEnabled,
        'selectedAmbience': selectedAmbience,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] ?? '',
        isBoy: j['isBoy'] ?? true,
        themeId: j['themeId'] ?? 'pink',
        dailyGoalMinutes: j['dailyGoalMinutes'] ?? 120,
        onboardingDone: j['onboardingDone'] ?? false,
        coins: j['coins'] ?? 100,
        xp: j['xp'] ?? 0,
        level: j['level'] ?? 1,
        streak: j['streak'] ?? 0,
        streakFreezes: j['streakFreezes'] ?? 0,
        lastActiveDate: j['lastActiveDate'] ?? '',
        customPhotoPath: j['customPhotoPath'],
        useCustomPhoto: j['useCustomPhoto'] ?? false,
        activeFrameId: j['activeFrameId'] ?? 'frame_free',
        activeOutfitId: j['activeOutfitId'] ?? 'outfit_neon_pink',
        activeAccessoryId: j['activeAccessoryId'] ?? 'acc_none',
        ownedItems: List<String>.from(j['ownedItems'] ??
            ['pink', 'black', 'frame_free', 'outfit_neon_pink', 'acc_none']),
        defaultFocusMinutes: j['defaultFocusMinutes'] ?? 25,
        defaultBreakMinutes: j['defaultBreakMinutes'] ?? 5,
        notificationsEnabled: j['notificationsEnabled'] ?? true,
        maxDailyNotifications: j['maxDailyNotifications'] ?? 3,
        soundEnabled: j['soundEnabled'] ?? true,
        selectedAmbience: j['selectedAmbience'] ?? 'silent',
      );
}

class SubjectModel {
  String id;
  String name;
  int colorValue;
  int totalChapters;
  int completedChapters;
  String? examDateIso;

  SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.totalChapters = 10,
    this.completedChapters = 0,
    this.examDateIso,
  });

  Color get color => Color(colorValue);
  double get progress =>
      totalChapters == 0 ? 0 : (completedChapters / totalChapters).clamp(0.0, 1.0);

  int? get daysUntilExam {
    if (examDateIso == null || examDateIso!.isEmpty) return null;
    final dt = DateTime.tryParse(examDateIso!);
    if (dt == null) return null;
    final now = DateTime.now();
    return DateTime(dt.year, dt.month, dt.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'totalChapters': totalChapters,
        'completedChapters': completedChapters,
        'examDateIso': examDateIso,
      };

  factory SubjectModel.fromJson(Map<String, dynamic> j) => SubjectModel(
        id: j['id'],
        name: j['name'],
        colorValue: j['colorValue'] ?? 0xFFFF2E93,
        totalChapters: j['totalChapters'] ?? 10,
        completedChapters: j['completedChapters'] ?? 0,
        examDateIso: j['examDateIso'],
      );
}

class StudyTask {
  String id;
  String title;
  String subject;
  int durationMinutes;
  String priority; // low, med, high
  String difficulty; // easy, med, hard
  DateTime dueDate;
  bool isDone;
  bool rewardClaimed;

  StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    this.durationMinutes = 30,
    this.priority = 'med',
    this.difficulty = 'med',
    required this.dueDate,
    this.isDone = false,
    this.rewardClaimed = false,
  });

  int get coinReward => difficulty == 'hard' ? 40 : (difficulty == 'med' ? 25 : 15);
  int get xpReward => difficulty == 'hard' ? 60 : (difficulty == 'med' ? 40 : 25);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'durationMinutes': durationMinutes,
        'priority': priority,
        'difficulty': difficulty,
        'dueDate': dueDate.toIso8601String(),
        'isDone': isDone,
        'rewardClaimed': rewardClaimed,
      };

  factory StudyTask.fromJson(Map<String, dynamic> j) => StudyTask(
        id: j['id'],
        title: j['title'],
        subject: j['subject'],
        durationMinutes: j['durationMinutes'] ?? 30,
        priority: j['priority'] ?? 'med',
        difficulty: j['difficulty'] ?? 'med',
        dueDate: DateTime.tryParse(j['dueDate'] ?? '') ?? DateTime.now(),
        isDone: j['isDone'] ?? false,
        rewardClaimed: j['rewardClaimed'] ?? false,
      );
}

class FocusSessionRecord {
  String id;
  DateTime timestamp;
  int minutes;
  String subject;
  int coinsEarned;

  FocusSessionRecord({
    required this.id,
    required this.timestamp,
    required this.minutes,
    required this.subject,
    required this.coinsEarned,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'minutes': minutes,
        'subject': subject,
        'coinsEarned': coinsEarned,
      };

  factory FocusSessionRecord.fromJson(Map<String, dynamic> j) => FocusSessionRecord(
        id: j['id'],
        timestamp: DateTime.tryParse(j['timestamp'] ?? '') ?? DateTime.now(),
        minutes: j['minutes'] ?? 25,
        subject: j['subject'] ?? 'عام',
        coinsEarned: j['coinsEarned'] ?? 0,
      );
}

class CoinLogEntry {
  String id;
  DateTime timestamp;
  int amount; // + earned, - spent
  String reason;

  CoinLogEntry({
    required this.id,
    required this.timestamp,
    required this.amount,
    required this.reason,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'amount': amount,
        'reason': reason,
      };

  factory CoinLogEntry.fromJson(Map<String, dynamic> j) => CoinLogEntry(
        id: j['id'],
        timestamp: DateTime.tryParse(j['timestamp'] ?? '') ?? DateTime.now(),
        amount: j['amount'] ?? 0,
        reason: j['reason'] ?? '',
      );
}

class ShopItem {
  final String id;
  final String name;
  final String description;
  final String category; // frame, outfit, accessory, theme, powerup
  final String rarity; // free, rare, epic, gold
  final int price;
  final String targetGender; // all, girl, boy
  final Color color;
  final String badgeEmoji;
  final double hueRotateDeg;

  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.rarity,
    required this.price,
    this.targetGender = 'all',
    required this.color,
    required this.badgeEmoji,
    this.hueRotateDeg = 0,
  });
}

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final int coinReward;
  final int xpReward;

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.coinReward,
    required this.xpReward,
  });
}
