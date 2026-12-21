import 'dart:math';

class EgyptianStrings {
  static final _rand = Random();

  static String g(bool isBoy, String boyText, String girlText) =>
      isBoy ? boyText : girlText;

  static String homeGreeting(bool isBoy, String name) {
    final list = isBoy
        ? [
            'صباح الفل يا $name، ناوي تكسّر الدنيا النهارده ولا إيه؟',
            'يلا يا $name، الكتاب مستنيك ومش هيفتح نفسه لوحده!',
            'منوّر يا بطل، نبدأ بخطوة صغيرة ونكمّل!',
            'إنت لسه مابدأتش؟ قوم يا عم إحنا ورانا مستقبل!',
            'جاهز نلمّ اللي فاتنا ونقفل الباب على التراكمات يا $name؟',
          ]
        : [
            'صباح الفل يا $name، ناوية تكسّري الدنيا النهارده ولا إيه؟',
            'يلا يا $name، الكتاب مستنيكي ومش هيفتح نفسه لوحده!',
            'منوّرة يا بطلة، نبدأ بخطوة صغيرة ونكمّل!',
            'إنتي لسه مابدأتيش؟ قومي يا ستي إحنا ورانا مستقبل!',
            'جاهزة نلمّ اللي فاتنا ونقفل الباب على التراكمات يا $name؟',
          ];
    return list[_rand.nextInt(list.length)];
  }

  static String motivationalTag(bool isBoy) {
    final list = isBoy
        ? [
            'عاش يا بطل، كمّل وماتقفش!',
            'إنت جامد، خطوة كمان وتبقى في حتة تانية!',
            'الدحيح الأصلي ما بيستسلمش!',
            'التراكمات بتبكي في الزاوية دلوقتي 😂',
          ]
        : [
            'عاش يا بطلة، كمّلي وماتقفيش!',
            'إنتي جامدة، خطوة كمان وتبقي في حتة تانية!',
            'الدحيحة الأصلية ما بتستسلمش!',
            'التراكمات بتبكي في الزاوية دلوقتي 😂',
          ];
    return list[_rand.nextInt(list.length)];
  }

  static String taskCompleted(bool isBoy, int coins, int xp) {
    final list = isBoy
        ? [
            'عاششش يا بطل! جمعت $coins كوين و $xp XP 🔥',
            'إيه الجمال ده؟ خطوة جامدة (+$coins كوين)!',
            'الله عليك يا فنان، مهمة كمان طارت في الهواء!',
            'شابوه! المذاكرة بتجري وإنت مسيطر (+$coins كوين).',
          ]
        : [
            'عاششش يا بطلة! جمعتي $coins كوين و $xp XP 🔥',
            'إيه الجمال ده؟ خطوة جامدة (+$coins كوين)!',
            'الله عليكي يا فنانة، مهمة كمان طارت في الهواء!',
            'شابوه! المذاكرة بتجري وإنتي مسيطرة (+$coins كوين).',
          ];
    return list[_rand.nextInt(list.length)];
  }

  static String focusStart(bool isBoy) => g(
        isBoy,
        'سيب الموبايل واقعد ركز يا بطل، إحنا قدها!',
        'سيبي الموبايل واقعدي ركزي يا بطلة، إحنا قدها!',
      );

  static String focusDone(bool isBoy, int coins) => g(
        isBoy,
        'عاش يا وحش! خلصت الجلسة وكسرت الدنيا +$coins كوين 🔥',
        'عاش يا بطلة! خلصتي الجلسة وكسرتي الدنيا +$coins كوين 🔥',
      );

  static String focusEarlyExit(bool isBoy) => g(
        isBoy,
        'إيه ده؟ هتسيبنا في نص الطريق ولا إيه؟ لو خرجت دلوقتي هتضيع مكافأة الجلسة!',
        'إيه ده؟ هتسيبينا في نص الطريق ولا إيه؟ لو خرجتي دلوقتي هتضيعي مكافأة الجلسة!',
      );

  static String levelUp(bool isBoy, int level) => g(
        isBoy,
        'مبروك يا أسطورة! وصلت Level $level رسميًا يا دحيح!',
        'مبروك يا أسطورة! وصلتي Level $level رسميًا يا دحيحة!',
      );

  static String shopBought(bool isBoy, String itemName) => g(
        isBoy,
        'إيه الشياكة دي؟ اشتريت «$itemName» وبقت جاهزة عليك!',
        'إيه الشياكة دي؟ اشتريتي «$itemName» وبقت جاهزة عليكي!',
      );

  static String notEnoughCoins(bool isBoy) => g(
        isBoy,
        'الكوينز مش كفاية يا جميل، ذاكر مهمتين وتعالى اشتريها!',
        'الكوينز مش كفاية يا جميلة، ذاكري مهمتين وتعالي اشتريها!',
      );

  static String streakFreezeUsed(bool isBoy) => g(
        isBoy,
        'متقلقش يا بطل! تجميد الـ Streak أنقذك النهارده ❄️',
        'متقلقيش يا بطلة! تجميد الـ Streak أنقذك النهارده ❄️',
      );

  static String weekComparison(bool isBoy, double percent) {
    if (percent > 0) {
      return 'أنت أحسن من الأسبوع اللي فات بـ ${percent.round()}%، عاش ${g(isBoy, 'يا بطل', 'يا بطلة')}!';
    } else if (percent < 0) {
      return 'الأسبوع ده هادي شوية عن اللي فات، عادي بتحصل! نرجع أقوى ${g(isBoy, 'يا نجم', 'يا نجمة')}؟';
    }
    return 'ماشي ثابت ${g(isBoy, 'يا وحش', 'يا بطلة')}، بس إحنا عارفين إنك تقدر تدي أكتر!';
  }

  // Smart Local Notifications (all 6 required cases, gender-aware)
  static String notifNotOpened(bool isBoy) => g(
        isBoy,
        'صباح الفل يا نجم! مستني إيه؟ يلا نبدأ يومنا بإنجاز صغير.',
        'صباح الفل يا نجمة! مستنية إيه؟ يلا نبدأ يومنا بإنجاز صغير.',
      );

  static String notifOpenedNoStudy(bool isBoy) => g(
        isBoy,
        'دخلت تطمن علينا ولا إيه؟ 😂 افتح مهمة وابدأ!',
        'دخلتي تطمني علينا ولا إيه؟ 😂 افتحي مهمة وابدئي!',
      );

  static String notifIncomplete(bool isBoy) => g(
        isBoy,
        'إيه يا بطل، لسه المهمة مستنياك!',
        'إيه يا بطلة، لسه المهمة مستنياكي!',
      );

  static String notifGoalDone(bool isBoy) => g(
        isBoy,
        'عاششش! أنت النهارده كسرت الدنيا 🔥',
        'عاششش! إنتي النهارده كسرتي الدنيا 🔥',
      );

  static String notifStreakRisk(bool isBoy) => g(
        isBoy,
        'الـ Streak بتاعك مستنيك، متخليهوش يضيع يا وحش!',
        'الـ Streak بتاعك مستنيكي، متخليهوش يضيع يا بطلة!',
      );

  static String notifAbsent(bool isBoy) => g(
        isBoy,
        'وحشتنا يا نجم! إيه رأيك نرجع واحدة واحدة؟ ❤️',
        'وحشتينا يا نجمة! إيه رأيك نرجع واحدة واحدة؟ ❤️',
      );
}
