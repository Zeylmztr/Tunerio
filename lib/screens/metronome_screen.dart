import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/metronome_service.dart';
import '../theme/app_theme.dart';

class MetronomeScreen extends StatelessWidget {
  final MetronomeService service;
  const MetronomeScreen({super.key, required this.service});

  static const _navBarClearance = 96.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, _navBarClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.navMetronome,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 28),
            _BeatPanel(service: service, l: l),
            const SizedBox(height: 36),
            _BpmDisplay(service: service),
            const SizedBox(height: 28),
            _TempoControls(service: service),
            const SizedBox(height: 28),
            _SignatureSelector(service: service),
            const SizedBox(height: 36),
            _PlayButton(service: service),
          ],
        ),
      ),
    );
  }
}

class _BeatPanel extends StatelessWidget {
  final MetronomeService service;
  final AppLocalizations l;
  const _BeatPanel({required this.service, required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Text(
            l.beat,
            style: const TextStyle(
              fontSize: 13,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          _BeatRow(service: service),
        ],
      ),
    );
  }
}

class _SignatureSelector extends StatelessWidget {
  final MetronomeService service;
  const _SignatureSelector({required this.service});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: service.beatsPerMeasure,
      builder: (context, beats, _) {
        return Row(
          children: [
            for (final option in MetronomeService.beatOptions) ...[
              if (option != MetronomeService.beatOptions.first)
                const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  onTap: () => service.setBeatsPerMeasure(option),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: beats == option
                          ? AppColors.accent
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Text(
                      '$option/4',
                      style: TextStyle(
                        color: beats == option
                            ? const Color(0xFF1A1206)
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _BeatRow extends StatelessWidget {
  final MetronomeService service;
  const _BeatRow({required this.service});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: service.beatsPerMeasure,
      builder: (context, beats, _) {
        return ValueListenableBuilder<int>(
          valueListenable: service.currentBeat,
          builder: (context, current, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < beats; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: _BeatDot(
                      active: i == current,
                      accent: i == 0,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BeatDot extends StatelessWidget {
  final bool active;
  final bool accent;
  const _BeatDot({required this.active, required this.accent});

  @override
  Widget build(BuildContext context) {
    final color = active
        ? (accent ? AppColors.accentLight : AppColors.accent)
        : AppColors.surfaceAlt;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      width: active ? 20 : 12,
      height: active ? 20 : 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.55),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
    );
  }
}

class _BpmDisplay extends StatelessWidget {
  final MetronomeService service;
  const _BpmDisplay({required this.service});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ValueListenableBuilder<int>(
        valueListenable: service.bpm,
        builder: (context, bpm, _) {
          return Column(
            children: [
              Text(
                '$bpm',
                style: const TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'BPM',
                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: 3,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TempoControls extends StatelessWidget {
  final MetronomeService service;
  const _TempoControls({required this.service});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: service.bpm,
      builder: (context, bpm, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: Icons.remove,
              onTap: () => service.setBpm(bpm - 1),
            ),
            const SizedBox(width: 24),
            SizedBox(
              width: 150,
              child: SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.accent,
                  inactiveTrackColor: AppColors.surfaceAlt,
                  thumbColor: AppColors.accentLight,
                  trackHeight: 3,
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                ),
                child: Slider(
                  min: MetronomeService.minBpm.toDouble(),
                  max: MetronomeService.maxBpm.toDouble(),
                  value: bpm.toDouble(),
                  onChanged: (v) => service.setBpm(v.round()),
                ),
              ),
            ),
            const SizedBox(width: 24),
            _RoundButton(
              icon: Icons.add,
              onTap: () => service.setBpm(bpm + 1),
            ),
          ],
        );
      },
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.divider),
        ),
        child: Icon(icon, color: AppColors.textPrimary),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final MetronomeService service;
  const _PlayButton({required this.service});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ValueListenableBuilder<bool>(
        valueListenable: service.isPlaying,
        builder: (context, playing, _) {
          return GestureDetector(
            onTap: service.toggle,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.accentLight, AppColors.accent],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.4),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: const Color(0xFF1A1206),
                size: 40,
              ),
            ),
          );
        },
      ),
    );
  }
}
