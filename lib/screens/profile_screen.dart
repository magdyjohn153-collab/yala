import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/data/catalog.dart';
import '../core/models/models.dart';
import '../core/providers/app_provider.dart';
import '../core/theme/app_themes.dart';
import '../widgets/common_widgets.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _shopTab = 'frame'; // frame, outfit, accessory, theme, log

  Future<void> _pickPhoto(AppProvider app) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      await app.setCustomPhoto(picked.path);
      app.emitToast('تمام! اتحطت صورتك الشخصية بنجاح ✨');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = app.theme;
    final p = app.profile;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              const Text('حسابي والمتجر',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
              const Spacer(),
              CoinBadge(amount: p.coins, theme: theme),
              const SizedBox(width: 6),
              IconButton(
                icon: Icon(Icons.settings_rounded, color: theme.accent),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Directionality(
                        textDirection: TextDirection.rtl,
                        child: SettingsScreen(),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Profile Showcase with Cute/Gaming Frame + Custom Photo toggle
          NeonCard(
            theme: theme,
            gradient: LinearGradient(
              colors: [theme.accentSoft, theme.surface],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            child: Column(
              children: [
                AvatarFrameWidget(profile: p, theme: theme, size: 104),
                const SizedBox(height: 10),
                Text(p.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 18)),
                Text(
                  'Level ${p.level} • ${(app.totalStudyMinutes / 60).toStringAsFixed(1)} س مذاكرة • ❄️ ${p.streakFreezes} تجميد Streak',
                  style: TextStyle(color: theme.muted, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                      label: const Text('ارفع صورتك',
                          style: TextStyle(fontSize: 12)),
                      onPressed: () => _pickPhoto(app),
                    ),
                    if (p.customPhotoPath != null)
                      ChoiceChip(
                        label: Text(p.useCustomPhoto
                            ? 'ارجع للأفاتار 3D'
                            : 'اعرض صورتي'),
                        selected: p.useCustomPhoto,
                        onSelected: (v) =>
                            app.toggleUseCustomPhoto(!p.useCustomPhoto),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Integrated Shop & Wardrobe Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _tabChip('frame', 'البراويز الكيوت والجيمنج', theme),
                _tabChip('outfit', 'الملابس', theme),
                _tabChip('accessory', 'الإكسسوارات', theme),
                _tabChip('theme', 'الثيمات', theme),
                _tabChip('powerup', 'تجميد Streak', theme),
                _tabChip('log', 'سجل العملات', theme),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_shopTab == 'frame') _buildItemGrid(app, AppCatalog.frames),
          if (_shopTab == 'outfit') _buildItemGrid(app, AppCatalog.outfits),
          if (_shopTab == 'accessory')
            _buildItemGrid(app, AppCatalog.accessories),
          if (_shopTab == 'theme') _buildThemesGrid(app),
          if (_shopTab == 'powerup') _buildPowerupCard(app),
          if (_shopTab == 'log') _buildCoinLog(app),
        ],
      ),
    );
  }

  Widget _tabChip(String id, String label, YallaThemeData theme) {
    final active = _shopTab == id;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ChoiceChip(
        label: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11,
                color: active ? Colors.white : theme.muted)),
        selected: active,
        selectedColor: theme.accent,
        backgroundColor: theme.surface,
        onSelected: (_) => setState(() => _shopTab = id),
      ),
    );
  }

  Widget _buildItemGrid(AppProvider app, List<ShopItem> items) {
    final theme = app.theme;
    final p = app.profile;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.92,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final item = items[i];
        final owned = p.ownedItems.contains(item.id) || item.price == 0;
        final equipped = (item.category == 'frame' &&
                p.activeFrameId == item.id) ||
            (item.category == 'outfit' && p.activeOutfitId == item.id) ||
            (item.category == 'accessory' && p.activeAccessoryId == item.id);

        return NeonCard(
          theme: theme,
          borderColor: equipped ? theme.accent : item.color.withOpacity(0.4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item.badgeEmoji, style: const TextStyle(fontSize: 34)),
              Text(item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 12)),
              Text(item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.muted, fontSize: 10)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: equipped
                        ? theme.emerald
                        : owned
                            ? theme.surface2
                            : theme.accent,
                    foregroundColor: equipped ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => app.buyOrEquipItem(item),
                  child: Text(
                    equipped
                        ? 'مُجهَّز ✓'
                        : owned
                            ? 'جرّب / جهّز'
                            : 'اشتري ${item.price}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemesGrid(AppProvider app) {
    final theme = app.theme;
    final p = app.profile;
    return Column(
      children: AppThemes.all.map((t) {
        final owned = p.ownedItems.contains(t.id) || t.price == 0;
        final active = p.themeId == t.id;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: NeonCard(
            theme: theme,
            borderColor: active ? t.accent : theme.border,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [t.accent, t.accent2]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(t.description,
                          style: TextStyle(color: theme.muted, fontSize: 11)),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: active ? theme.emerald : t.accent,
                    foregroundColor: active ? Colors.black : Colors.white,
                  ),
                  onPressed: () => app.buyTheme(t),
                  child: Text(
                    active
                        ? 'مُطبق ✓'
                        : owned
                            ? 'تطبيق'
                            : '${t.price} كوين',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPowerupCard(AppProvider app) {
    final item = AppCatalog.streakFreeze;
    return NeonCard(
      theme: app.theme,
      borderColor: item.color,
      child: Column(
        children: [
          const Text('❄️', style: TextStyle(fontSize: 46)),
          const SizedBox(height: 6),
          Text(item.name,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          const SizedBox(height: 4),
          Text(item.description,
              textAlign: TextAlign.center,
              style: TextStyle(color: app.theme.muted, fontSize: 12)),
          const SizedBox(height: 8),
          Text('الرصيد الحالي معاك: ${app.profile.streakFreezes}',
              style: TextStyle(
                  color: item.color, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          NeonButton(
            label: 'اشتري بـ ${item.price} كوين',
            theme: app.theme,
            onPressed: () => app.buyOrEquipItem(item),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinLog(AppProvider app) {
    if (app.coinLogs.isEmpty) {
      return NeonCard(
        theme: app.theme,
        child: Text('لسه مفيش حركات عملات مسجلة.',
            textAlign: TextAlign.center,
            style: TextStyle(color: app.theme.muted)),
      );
    }
    return Column(
      children: app.coinLogs.take(25).map((log) {
        final positive = log.amount >= 0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: NeonCard(
            theme: app.theme,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  positive ? Icons.add_circle : Icons.remove_circle,
                  color: positive ? app.theme.emerald : app.theme.danger,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(log.reason,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12)),
                ),
                Text(
                  '${positive ? '+' : ''}${log.amount}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: positive ? app.theme.gold : app.theme.danger,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
