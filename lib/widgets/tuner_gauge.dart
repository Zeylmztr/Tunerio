import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Akort göstergesi: perspektif ızgara, dönen ibre, cent rozeti ve durum etiketi.
class TunerGauge extends StatefulWidget {
  /// Cent sapması (-50..+50). Sinyal yoksa 0 verilebilir.
  final double cents;

  /// Şu an aktif bir sinyal algılanıyor mu.
  final bool active;

  /// Akortlu mu (±5 cent içinde).
  final bool inTune;

  /// Algılanan nota (örn. "A4"). Boşsa "–" gösterilir.
  final String? noteLabel;

  const TunerGauge({
    super.key,
    required this.cents,
    required this.active,
    required this.inTune,
    this.noteLabel,
  });

  @override
  State<TunerGauge> createState() => _TunerGaugeState();
}

class _TunerGaugeState extends State<TunerGauge> {
  final List<Offset> _trail = [];
  static const _maxTrail = 48;

  @override
  void didUpdateWidget(TunerGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) {
      final x = (widget.cents / 50.0).clamp(-1.0, 1.0);
      _trail.add(Offset(x, 0));
      if (_trail.length > _maxTrail) _trail.removeAt(0);
    } else if (!widget.active && oldWidget.active) {
      _trail.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final clamped = widget.cents.clamp(-50.0, 50.0);
    final color = !widget.active
        ? AppColors.textFaint
        : (widget.inTune ? AppColors.inTune : AppColors.accent);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: clamped),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          builder: (context, animatedCents, _) {
            final angle = (animatedCents / 50.0) * 0.74;
            final pivot = Offset(w / 2, h * 0.94);
            final length = h * 0.80;
            final tip = Offset(
              pivot.dx + length * math.sin(angle),
              pivot.dy - length * math.cos(angle),
            );

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GaugePainter(
                      angle: angle,
                      pivot: pivot,
                      length: length,
                      color: color,
                      active: widget.active,
                      trail: List.from(_trail),
                    ),
                  ),
                ),
                const Positioned(
                  left: 6,
                  top: 0,
                  child: Text(
                    '♭',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 26,
                      height: 1,
                    ),
                  ),
                ),
                const Positioned(
                  right: 6,
                  top: 0,
                  child: Text(
                    '♯',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 26,
                      height: 1,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: h * 0.04),
                        child: AnimatedOpacity(
                          opacity: widget.active ? 0.10 : 0.05,
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            widget.noteLabel?.replaceAll(RegExp(r'\d'), '') ??
                                '',
                            style: TextStyle(
                              fontSize: h * 0.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _BadgeAndLabel(
                  tip: tip,
                  width: w,
                  cents: animatedCents,
                  color: color,
                  active: widget.active,
                  inTune: widget.inTune,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BadgeAndLabel extends StatelessWidget {
  final Offset tip;
  final double width;
  final double cents;
  final Color color;
  final bool active;
  final bool inTune;

  const _BadgeAndLabel({
    required this.tip,
    required this.width,
    required this.cents,
    required this.color,
    required this.active,
    required this.inTune,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const radius = 22.0;
    final centsRounded = cents.round();
    final centsText = centsRounded > 0 ? '+$centsRounded' : '$centsRounded';

    final String status;
    if (!active) {
      status = l.playAString;
    } else if (inTune) {
      status = l.inTune;
    } else if (cents > 0) {
      status = l.tuneDown;
    } else {
      status = l.tuneUp;
    }

    final leanRight = tip.dx >= width / 2;

    final badge = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        active ? centsText : '–',
        style: const TextStyle(
          color: Color(0xFF1A1206),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    final children = <Widget>[badge];
    const gap = SizedBox(width: 10);
    if (leanRight) {
      children.insertAll(0, [pill, gap]);
    } else {
      children.addAll([gap, pill]);
    }

    return Positioned(
      left: leanRight ? null : tip.dx - radius,
      right: leanRight ? width - (tip.dx + radius) : null,
      top: tip.dy - radius,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double angle;
  final Offset pivot;
  final double length;
  final Color color;
  final bool active;
  final List<Offset> trail;

  _GaugePainter({
    required this.angle,
    required this.pivot,
    required this.length,
    required this.color,
    required this.active,
    required this.trail,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawTrail(canvas, size);
    _drawNeedle(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final faint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 1;

    final vanishing = Offset(w / 2, h * 1.25);

    const rows = 7;
    for (int i = 0; i <= rows; i++) {
      final t = i / rows;
      final y = h * (t * t) * 0.95;
      canvas.drawLine(Offset(0, y), Offset(w, y), faint);
    }

    const cols = 8;
    for (int i = 0; i <= cols; i++) {
      final x = w * i / cols;
      canvas.drawLine(Offset(x, 0), vanishing, faint);
    }

    final center = Paint()
      ..color = const Color(0x33FFFFFF)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), center);
  }

  void _drawTrail(Canvas canvas, Size size) {
    if (trail.length < 2) return;

    final w = size.width;
    final h = size.height;
    final path = Path();
    final startY = h * 0.35;

    for (int i = 0; i < trail.length; i++) {
      final t = i / (trail.length - 1);
      final x = w / 2 + trail[i].dx * w * 0.38;
      final y = startY + t * h * 0.55;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final trailPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: active ? 0.35 : 0.15)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, trailPaint);
  }

  void _drawNeedle(Canvas canvas, Size size) {
    final tip = Offset(
      pivot.dx + length * math.sin(angle),
      pivot.dy - length * math.cos(angle),
    );

    final needlePaint = Paint()
      ..color = color.withValues(alpha: active ? 0.9 : 0.4)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final mid = Offset(
      pivot.dx + (length * 0.5) * math.sin(angle * 0.6),
      pivot.dy - (length * 0.5) * math.cos(angle * 0.6),
    );

    final path = Path()
      ..moveTo(pivot.dx, pivot.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy);
    canvas.drawPath(path, needlePaint);

    canvas.drawCircle(
      pivot,
      4,
      Paint()..color = color.withValues(alpha: active ? 0.8 : 0.3),
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) {
    return old.angle != angle ||
        old.color != color ||
        old.active != active ||
        old.length != length ||
        old.trail.length != trail.length;
  }
}
