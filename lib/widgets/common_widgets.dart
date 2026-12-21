import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/data/catalog.dart';
import '../core/models/models.dart';
import '../core/theme/app_themes.dart';

class NeonCard extends StatelessWidget {
  final Widget child;
  final YallaThemeData theme;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Gradient? gradient;
  final double radius;

  const NeonCard({
    super.key,
    required this.child,
    required this.theme,
    this.padding = const EdgeInsets.all(14),
    this.borderColor,
    this.gradient,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.surface,
        gradient: gradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.06),
                Colors.white.withOpacity(0.015),
              ],
            ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? theme.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: (borderColor ?? theme.accent).withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final YallaThemeData theme;
  final IconData? icon;
  final double height;

  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.theme,
    this.icon,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.accent, theme.accent2],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.glow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders either custom user photo OR 3D Boy/Girl avatar with equipped Outfit aura, Accessory & Cute/Gaming Frame!
class AvatarFrameWidget extends StatelessWidget {
  final UserProfile profile;
  final YallaThemeData theme;
  final double size;

  const AvatarFrameWidget({
    super.key,
    required this.profile,
    required this.theme,
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    final frame = AppCatalog.findFrame(profile.activeFrameId);
    final outfit = AppCatalog.findOutfit(profile.activeOutfitId);
    final acc = AppCatalog.findAccessory(profile.activeAccessoryId);
    final frameColor = frame.id == 'frame_free' ? theme.accent : frame.color;

    Widget imageContent;
    if (profile.useCustomPhoto &&
        profile.customPhotoPath != null &&
        File(profile.customPhotoPath!).existsSync()) {
      imageContent = Image.file(
        File(profile.customPhotoPath!),
        fit: BoxFit.cover,
      );
    } else {
      final assetPath = profile.isBoy
          ? 'assets/images/avatar_boy.png'
          : 'assets/images/avatar_girl.png';
      imageContent = ColorFiltered(
        colorFilter: ColorFilter.matrix(_hueMatrix(outfit.hueRotateDeg)),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.35),
        ),
      );
    }

    return SizedBox(
      width: size + 18,
      height: size + 18,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Glowing Frame Ring
          Container(
            width: size + 8,
            height: size + 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  frameColor,
                  theme.accent2,
                  frameColor.withOpacity(0.5),
                  frameColor,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: frameColor.withOpacity(0.55),
                  blurRadius: 16,
                ),
              ],
            ),
          ),
          // Inner Avatar or Custom Photo
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.bg,
              border: Border.all(color: theme.bg, width: 2.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageContent,
          ),
          // Cute / Gaming Corner Decorations based on Frame
          if (frame.id != 'frame_free') ...[
            Positioned(
              top: -2,
              right: 2,
              child: Text(frame.badgeEmoji, style: TextStyle(fontSize: size * 0.24)),
            ),
            Positioned(
              bottom: -2,
              left: 2,
              child: Text(frame.badgeEmoji, style: TextStyle(fontSize: size * 0.20)),
            ),
          ],
          // Equipped Avatar Accessory (if not using custom photo)
          if (!profile.useCustomPhoto && acc.id != 'acc_none')
            Positioned(
              top: -size * 0.14,
              child: Text(acc.badgeEmoji, style: TextStyle(fontSize: size * 0.28)),
            ),
        ],
      ),
    );
  }

  List<double> _hueMatrix(double deg) {
    final rad = deg * math.pi / 180.0;
    final cosVal = math.cos(rad);
    final sinVal = math.sin(rad);
    const lumR = 0.213;
    const lumG = 0.715;
    const lumB = 0.072;
    return [
      lumR + cosVal * (1 - lumR) + sinVal * (-lumR),
      lumG + cosVal * (-lumG) + sinVal * (-lumG),
      lumB + cosVal * (-lumB) + sinVal * (1 - lumB),
      0,
      0,
      lumR + cosVal * (-lumR) + sinVal * (0.143),
      lumG + cosVal * (1 - lumG) + sinVal * (0.140),
      lumB + cosVal * (-lumB) + sinVal * (-0.283),
      0,
      0,
      lumR + cosVal * (-lumR) + sinVal * (-(1 - lumR)),
      lumG + cosVal * (-lumG) + sinVal * (lumG),
      lumB + cosVal * (1 - lumB) + sinVal * (lumB),
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}

class CoinBadge extends StatelessWidget {
  final int amount;
  final YallaThemeData theme;

  const CoinBadge({super.key, required this.amount, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.gold.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.gold.withOpacity(0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/coin_3d.png', width: 16, height: 16),
          const SizedBox(width: 4),
          Text(
            '$amount',
            style: TextStyle(
              color: theme.gold,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
