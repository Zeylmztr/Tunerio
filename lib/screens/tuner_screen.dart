import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/note_util.dart';
import '../models/tuning.dart';
import '../services/pitch_service.dart';
import '../theme/app_theme.dart';
import '../widgets/fretboard_view.dart';
import '../widgets/tuner_gauge.dart';

class TunerScreen extends StatefulWidget {
  final PitchService service;
  const TunerScreen({super.key, required this.service});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen>
    with WidgetsBindingObserver {
  Tuning _tuning = Tunings.standard;
  bool _auto = true;
  int? _manualIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.service.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.service.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      widget.service.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Okuma + moda göre görüntülenecek değerleri hesaplar.
  _GaugeData _compute(PitchReading? reading, bool active) {
    if (reading == null || !active) {
      return _GaugeData(
        highlightIndex: _auto ? null : _manualIndex,
        cents: 0,
        noteLabel: null,
        inTune: false,
        active: false,
      );
    }

    if (_auto) {
      final nearest = _tuning.nearestString(reading.frequency);
      final index = _tuning.strings.indexOf(nearest);
      final cents =
          (NoteUtil.frequencyToMidi(reading.frequency) - nearest.midi) * 100.0;
      final clamped = cents.clamp(-50.0, 50.0);
      return _GaugeData(
        highlightIndex: index,
        cents: clamped,
        noteLabel: nearest.label,
        inTune: clamped.abs() <= 5,
        active: true,
      );
    }

    // Manuel mod: seçili tele göre cent hesapla.
    final target = _manualIndex != null
        ? _tuning.strings[_manualIndex!]
        : _tuning.nearestString(reading.frequency);
    final cents = (NoteUtil.frequencyToMidi(reading.frequency) - target.midi) *
        100.0;
    final clamped = cents.clamp(-50.0, 50.0);
    return _GaugeData(
      highlightIndex: _manualIndex ?? _tuning.strings.indexOf(target),
      cents: clamped,
      noteLabel: target.label,
      inTune: cents.abs() <= 5,
      active: true,
    );
  }

  void _onSelectString(int index) {
    setState(() {
      _manualIndex = index;
      if (_auto) _auto = false; // Tele dokununca manuel moda geç.
    });
  }

  void _toggleAuto() {
    setState(() {
      _auto = !_auto;
      if (_auto) _manualIndex = null;
    });
  }

  Future<void> _pickTuning() async {
    final picked = await showModalBottomSheet<Tuning>(
      context: context,
      backgroundColor: AppColors.backgroundElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _TuningSheet(selected: _tuning, l: AppLocalizations.of(context)),
    );
    if (picked != null) {
      setState(() {
        _tuning = picked;
        _manualIndex = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _Header(tuning: _tuning, onTap: _pickTuning),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: ValueListenableBuilder<PitchReading?>(
                valueListenable: widget.service.reading,
                builder: (context, reading, _) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: widget.service.active,
                    builder: (context, active, _) {
                      final data = _compute(reading, active);
                      return TunerGauge(
                        cents: data.cents,
                        active: data.active,
                        inTune: data.inTune,
                        noteLabel: data.noteLabel,
                      );
                    },
                  );
                },
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: ValueListenableBuilder<PitchReading?>(
              valueListenable: widget.service.reading,
              builder: (context, reading, _) {
                return ValueListenableBuilder<bool>(
                  valueListenable: widget.service.active,
                  builder: (context, active, _) {
                    final data = _compute(reading, active);
                    return FretboardView(
                      tuning: _tuning,
                      highlightIndex: data.highlightIndex,
                      onSelect: _onSelectString,
                    );
                  },
                );
              },
            ),
          ),
          _BottomBar(
            auto: _auto,
            onToggle: _toggleAuto,
            service: widget.service,
          ),
        ],
      ),
    );
  }
}

class _GaugeData {
  final int? highlightIndex;
  final double cents;
  final String? noteLabel;
  final bool inTune;
  final bool active;

  _GaugeData({
    required this.highlightIndex,
    required this.cents,
    required this.noteLabel,
    required this.inTune,
    required this.active,
  });
}

class _Header extends StatelessWidget {
  final Tuning tuning;
  final VoidCallback onTap;

  const _Header({required this.tuning, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              l.guitarTuner,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l.guitarType(),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      l.tuningLabel(tuning.id),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool auto;
  final VoidCallback onToggle;
  final PitchService service;

  const _BottomBar({
    required this.auto,
    required this.onToggle,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Row(
        children: [
          _AutoToggle(value: auto, onToggle: onToggle, label: l.auto),
          const Spacer(),
          ValueListenableBuilder<MicStatus>(
            valueListenable: service.status,
            builder: (context, s, _) => GestureDetector(
              onTap: s == MicStatus.denied || s == MicStatus.unavailable
                  ? service.retry
                  : null,
              child: _MicStatusChip(status: s, l: l),
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoToggle extends StatelessWidget {
  final bool value;
  final VoidCallback onToggle;
  final String label;

  const _AutoToggle({
    required this.value,
    required this.onToggle,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 26,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: value ? AppColors.accent : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              alignment:
                  value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MicStatusChip extends StatelessWidget {
  final MicStatus status;
  final AppLocalizations l;
  const _MicStatusChip({required this.status, required this.l});

  @override
  Widget build(BuildContext context) {
    String text;
    Color color;
    IconData icon;
    switch (status) {
      case MicStatus.listening:
        text = l.micListening;
        color = AppColors.inTune;
        icon = Icons.mic;
        break;
      case MicStatus.denied:
        text = l.micDenied;
        color = AppColors.accent;
        icon = Icons.mic_off;
        break;
      case MicStatus.unavailable:
        text = l.micUnavailable;
        color = AppColors.textSecondary;
        icon = Icons.mic_off;
        break;
      case MicStatus.idle:
        text = l.micIdle;
        color = AppColors.textSecondary;
        icon = Icons.mic_none;
        break;
    }
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 13, color: color)),
      ],
    );
  }
}

class _TuningSheet extends StatelessWidget {
  final Tuning selected;
  final AppLocalizations l;
  const _TuningSheet({required this.selected, required this.l});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.selectTuning,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            for (final t in Tunings.all)
              ListTile(
                title: Text(
                  l.tuningLabel(t.id),
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  t.strings.map((s) => s.label).join('  '),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                trailing: t.id == selected.id
                    ? const Icon(Icons.check, color: AppColors.accent)
                    : null,
                onTap: () => Navigator.pop(context, t),
              ),
          ],
        ),
      ),
    );
  }
}
