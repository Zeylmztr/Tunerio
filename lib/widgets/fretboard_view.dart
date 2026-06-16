import 'package:flutter/material.dart';

import '../models/tuning.dart';
import '../theme/app_theme.dart';

/// Headstock görseli ile altı tel butonunu (3 sol, 3 sağ) birleştiren görünüm.
class FretboardView extends StatelessWidget {
  final Tuning tuning;

  /// Vurgulanacak telin indeksi (0..5) ya da null.
  final int? highlightIndex;

  /// Bir tele dokunulduğunda.
  final ValueChanged<int> onSelect;

  const FretboardView({
    super.key,
    required this.tuning,
    required this.highlightIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // Fiziksel diziliş: sol sütun yukarıdan aşağı D, A, E (indeks 2,1,0),
    // sağ sütun yukarıdan aşağı G, B, E (indeks 3,4,5).
    final leftIndices = [2, 1, 0];
    final rightIndices = [3, 4, 5];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _StringColumn(
          tuning: tuning,
          indices: leftIndices,
          highlightIndex: highlightIndex,
          onSelect: onSelect,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _HeadstockImage(highlightIndex: highlightIndex),
          ),
        ),
        _StringColumn(
          tuning: tuning,
          indices: rightIndices,
          highlightIndex: highlightIndex,
          onSelect: onSelect,
        ),
      ],
    );
  }
}

/// Gitar başı görseli + seçili tel için peg parlaması.
class _HeadstockImage extends StatelessWidget {
  final int? highlightIndex;

  const _HeadstockImage({required this.highlightIndex});

  /// Peg konumları (görsel genişlik/yüksekliğine göre oran).
  static const _pegPositions = {
    2: Offset(0.305, 0.205), // D (sol üst)
    1: Offset(0.305, 0.365), // A (sol orta)
    0: Offset(0.305, 0.525), // E (sol alt)
    3: Offset(0.695, 0.205), // G (sağ üst)
    4: Offset(0.695, 0.365), // B (sağ orta)
    5: Offset(0.695, 0.525), // E (sağ alt)
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/headstock.png',
              fit: BoxFit.contain,
              width: constraints.maxWidth,
            ),
            if (highlightIndex != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _PegGlowPainter(
                    peg: _pegPositions[highlightIndex!]!,
                    active: true,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PegGlowPainter extends CustomPainter {
  final Offset peg;
  final bool active;

  _PegGlowPainter({required this.peg, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;

    final center = Offset(peg.dx * size.width, peg.dy * size.height);
    const radius = 28.0;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accentLight.withValues(alpha: 0.55),
          AppColors.accent.withValues(alpha: 0.25),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, glow);

    final ring = Paint()
      ..color = AppColors.accentLight.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, 14, ring);
  }

  @override
  bool shouldRepaint(covariant _PegGlowPainter old) =>
      old.peg != peg || old.active != active;
}

class _StringColumn extends StatelessWidget {
  final Tuning tuning;
  final List<int> indices;
  final int? highlightIndex;
  final ValueChanged<int> onSelect;

  const _StringColumn({
    required this.tuning,
    required this.indices,
    required this.highlightIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final i in indices)
            _StringButton(
              label: tuning.strings[i].name,
              active: highlightIndex == i,
              onTap: () => onSelect(i),
            ),
        ],
      ),
    );
  }
}

class _StringButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _StringButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.accentLight, AppColors.accent],
                )
              : null,
          color: active ? null : AppColors.surface,
          border: Border.all(
            color: active ? AppColors.accentLight : AppColors.divider,
            width: 1,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.45),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF1A1206) : AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
