import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Tunerio alt navigasyon çubuğu. Sıra: Home, Tuner (orta), Metronome.
class TunerioBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const TunerioBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: EdgeInsets.only(top: 10, bottom: bottomInset + 10),
          decoration: const BoxDecoration(
            color: Color(0xE60C0D10),
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: l.navHome,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                customIcon: const _GuitarIcon(),
                label: l.navTuner,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.graphic_eq_rounded,
                activeIcon: Icons.graphic_eq_rounded,
                label: l.navMetronome,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final IconData? activeIcon;
  final Widget? customIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    this.icon,
    this.activeIcon,
    this.customIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textPrimary : AppColors.textFaint;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 26,
              child: customIcon != null
                  ? IconTheme(
                      data: IconThemeData(color: color, size: 24),
                      child: customIcon!,
                    )
                  : Icon(
                      selected ? (activeIcon ?? icon) : icon,
                      color: color,
                      size: 24,
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Çapraz gitar silueti (Tuner sekmesi).
class _GuitarIcon extends StatelessWidget {
  const _GuitarIcon();

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color ?? Colors.white;
    return CustomPaint(
      size: const Size(24, 24),
      painter: _GuitarPainter(color),
    );
  }
}

class _GuitarPainter extends CustomPainter {
  final Color color;
  _GuitarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);
    canvas.rotate(-0.35);

    // Gövde.
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(0, 5),
        width: 14,
        height: 17,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(body, paint);

    // Sap.
    canvas.drawLine(const Offset(0, -3), const Offset(0, -11), paint);

    // Ses deliği.
    canvas.drawCircle(const Offset(0, 6), 2.2, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GuitarPainter old) => old.color != color;
}
