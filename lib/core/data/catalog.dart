import 'package:flutter/material.dart';
import '../models/models.dart';

class AppCatalog {
  // Cute Girls & Boys Gaming Profile Frames
  static const List<ShopItem> frames = [
    ShopItem(
      id: 'frame_free',
      name: 'برواز Neon كلاسيك',
      description: 'برواز أساسي مضيء بلون الثيم',
      category: 'frame',
      rarity: 'free',
      price: 0,
      color: Color(0xFFFF2E93),
      badgeEmoji: '✨',
    ),
    ShopItem(
      id: 'frame_chibi_dolls',
      name: 'برواز عرايس كيوت',
      description: 'عرايس ودباديب صغيرة كيوت على أطراف صورتك',
      category: 'frame',
      rarity: 'epic',
      price: 180,
      targetGender: 'girl',
      color: Color(0xFFFF85C0),
      badgeEmoji: '🧸',
    ),
    ShopItem(
      id: 'frame_pastel_bows',
      name: 'برواز فيونكات وورود',
      description: 'فيونكات وردية ناعمة وقلوب باستيل',
      category: 'frame',
      rarity: 'rare',
      price: 140,
      targetGender: 'girl',
      color: Color(0xFFF472B6),
      badgeEmoji: '🎀',
    ),
    ShopItem(
      id: 'frame_butterfly',
      name: 'برواز فراشات لامعة',
      description: 'فراشات ونجوم مضيئة بتلمع حوالين البروفايل',
      category: 'frame',
      rarity: 'epic',
      price: 210,
      targetGender: 'girl',
      color: Color(0xFFC084FC),
      badgeEmoji: '🦋',
    ),
    ShopItem(
      id: 'frame_hearts',
      name: 'برواز قلوب Neon',
      description: 'قلوب متوهجة بالوردي والذهبي',
      category: 'frame',
      rarity: 'rare',
      price: 120,
      targetGender: 'girl',
      color: Color(0xFFFB7185),
      badgeEmoji: '💖',
    ),
    ShopItem(
      id: 'frame_lightning',
      name: 'برواز برق Neon',
      description: 'صاعقة كهربائية بتلمع على روح أيقونة التطبيق',
      category: 'frame',
      rarity: 'epic',
      price: 190,
      targetGender: 'boy',
      color: Color(0xFF38BDF8),
      badgeEmoji: '⚡',
    ),
    ShopItem(
      id: 'frame_gamer_cyber',
      name: 'برواز Cyber Gaming',
      description: 'إطار جيمنج مستقبلي مع سماعة ويد تحكم',
      category: 'frame',
      rarity: 'rare',
      price: 150,
      targetGender: 'boy',
      color: Color(0xFF22D3EE),
      badgeEmoji: '🎮',
    ),
    ShopItem(
      id: 'frame_streak_fire',
      name: 'برواز نار الـ Streak',
      description: 'لهب مشتعل حوالين صورتك يدل على الاستمرارية',
      category: 'frame',
      rarity: 'gold',
      price: 250,
      color: Color(0xFFFF9A3C),
      badgeEmoji: '🔥',
    ),
    ShopItem(
      id: 'frame_crown_gold',
      name: 'برواز تاج الأساطير',
      description: 'إطار ذهبي ملكي لأقوى دحيح ودحيحة',
      category: 'frame',
      rarity: 'gold',
      price: 320,
      color: Color(0xFFFFCF4A),
      badgeEmoji: '👑',
    ),
  ];

  // Outfits & Aura Styles
  static const List<ShopItem> outfits = [
    ShopItem(
      id: 'outfit_neon_pink',
      name: 'هودي Neon الأصلي',
      description: 'اللوك الرسمي لتطبيق Yalla Da7',
      category: 'outfit',
      rarity: 'free',
      price: 0,
      color: Color(0xFFFF2E93),
      badgeEmoji: '🧥',
      hueRotateDeg: 0,
    ),
    ShopItem(
      id: 'outfit_cyber_cyan',
      name: 'جاكيت Cyber أزرق',
      description: 'إضاءة سايبر سماوية هادية وجذابة',
      category: 'outfit',
      rarity: 'rare',
      price: 150,
      color: Color(0xFF2AE8FF),
      badgeEmoji: '💙',
      hueRotateDeg: 155,
    ),
    ShopItem(
      id: 'outfit_emerald',
      name: 'هودي التركيز الأخضر',
      description: 'هودي مريح بطاقة تركيز عالية',
      category: 'outfit',
      rarity: 'rare',
      price: 170,
      color: Color(0xFF22E58B),
      badgeEmoji: '💚',
      hueRotateDeg: 195,
    ),
    ShopItem(
      id: 'outfit_purple_galaxy',
      name: 'جاكيت المجرة',
      description: 'ستايل بنفسجي فضائي نادر',
      category: 'outfit',
      rarity: 'epic',
      price: 220,
      color: Color(0xFFA855F7),
      badgeEmoji: '💜',
      hueRotateDeg: -45,
    ),
    ShopItem(
      id: 'outfit_royal_gold',
      name: 'هودي الأساطير الذهبي',
      description: 'إصدار ذهبي فاخر للمحترفين',
      category: 'outfit',
      rarity: 'gold',
      price: 300,
      color: Color(0xFFFFCF4A),
      badgeEmoji: '🏆',
      hueRotateDeg: 78,
    ),
  ];

  // Accessories worn over Avatar
  static const List<ShopItem> accessories = [
    ShopItem(
      id: 'acc_none',
      name: 'بدون إكسسوار',
      description: 'عرض الأفاتار الطبيعي',
      category: 'accessory',
      rarity: 'free',
      price: 0,
      color: Color(0xFF64748B),
      badgeEmoji: '—',
    ),
    ShopItem(
      id: 'acc_grad_cap',
      name: 'قبعة تخرج',
      description: 'للطموحين اللي عينهم على القمة',
      category: 'accessory',
      rarity: 'epic',
      price: 150,
      color: Color(0xFFFFCF4A),
      badgeEmoji: '🎓',
    ),
    ShopItem(
      id: 'acc_crown',
      name: 'تاج الدحيح',
      description: 'أعلى وسام شياكة جوه التطبيق',
      category: 'accessory',
      rarity: 'gold',
      price: 280,
      color: Color(0xFFFFCF4A),
      badgeEmoji: '👑',
    ),
    ShopItem(
      id: 'acc_cap',
      name: 'كاب Gaming',
      description: 'ستايل كاجوال شيك للمذاكرة',
      category: 'accessory',
      rarity: 'rare',
      price: 110,
      color: Color(0xFF38BDF8),
      badgeEmoji: '🧢',
    ),
    ShopItem(
      id: 'acc_sparkles',
      name: 'نجوم ولمعة',
      description: 'تأثير نجوم لطيفة فوق الأفاتار',
      category: 'accessory',
      rarity: 'rare',
      price: 120,
      color: Color(0xFFF472B6),
      badgeEmoji: '✨',
    ),
  ];

  // Consumable Power-Up: Streak Freeze
  static const ShopItem streakFreeze = ShopItem(
    id: 'powerup_streak_freeze',
    name: 'تجميد الـ Streak',
    description: 'يحمي سلسلة الالتزام بتاعتك لو يوم فاتك غصب عنك',
    category: 'powerup',
    rarity: 'rare',
    price: 120,
    color: Color(0xFF38BDF8),
    badgeEmoji: '❄️',
  );

  static const List<AchievementModel> achievements = [
    AchievementModel(
      id: 'first_task',
      title: 'أول مهمة',
      description: 'خلصت أول مهمة دراسية ليك',
      emoji: '🎯',
      coinReward: 30,
      xpReward: 50,
    ),
    AchievementModel(
      id: 'first_focus',
      title: 'أول جلسة تركيز',
      description: 'أنهيت أول جلسة Pomodoro بنجاح',
      emoji: '⏱️',
      coinReward: 40,
      xpReward: 60,
    ),
    AchievementModel(
      id: 'streak_3',
      title: '3 أيام متتالية',
      description: 'حافظت على الـ Streak 3 أيام ورا بعض',
      emoji: '🔥',
      coinReward: 60,
      xpReward: 100,
    ),
    AchievementModel(
      id: 'streak_7',
      title: '7 أيام متتالية',
      description: 'أسبوع كامل من الالتزام المتواصل!',
      emoji: '🏆',
      coinReward: 120,
      xpReward: 200,
    ),
    AchievementModel(
      id: 'hours_10',
      title: '10 ساعات مذاكرة',
      description: 'إجمالي 10 ساعات تركيز مسجلة',
      emoji: '⚡',
      coinReward: 150,
      xpReward: 250,
    ),
    AchievementModel(
      id: 'tasks_50',
      title: '50 مهمة مكتملة',
      description: 'أسطورة إنجاز المهام بلا منازع',
      emoji: '👑',
      coinReward: 250,
      xpReward: 400,
    ),
  ];

  static ShopItem findFrame(String id) =>
      frames.firstWhere((f) => f.id == id, orElse: () => frames.first);

  static ShopItem findOutfit(String id) =>
      outfits.firstWhere((o) => o.id == id, orElse: () => outfits.first);

  static ShopItem findAccessory(String id) =>
      accessories.firstWhere((a) => a.id == id, orElse: () => accessories.first);
}
