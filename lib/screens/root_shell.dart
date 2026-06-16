import 'package:flutter/material.dart';

import '../services/metronome_service.dart';
import '../services/pitch_service.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'metronome_screen.dart';
import 'tuner_screen.dart';

/// Alt navigasyon ile ana iskelet. Sekmeler: Home, Tuner, Metronome.
class RootShell extends StatefulWidget {
  final LocaleService localeService;

  const RootShell({super.key, required this.localeService});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  // Tuner ortada — varsayılan sekme.
  static const _tunerIndex = 1;

  int _index = _tunerIndex;

  final PitchService _pitchService = PitchService();
  final MetronomeService _metronomeService = MetronomeService();

  late final List<Widget> _pages = [
    HomeScreen(onNavigate: _onTabChanged, localeService: widget.localeService),
    TunerScreen(service: _pitchService),
    MetronomeScreen(service: _metronomeService),
  ];

  @override
  void dispose() {
    _pitchService.dispose();
    _metronomeService.dispose();
    super.dispose();
  }

  void _onTabChanged(int i) {
    if (_index == _tunerIndex && i != _tunerIndex) {
      _pitchService.stop();
    }
    if (i == _tunerIndex && _index != _tunerIndex) {
      _pitchService.start();
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: TunerioBottomNav(
        currentIndex: _index,
        onTap: _onTabChanged,
      ),
    );
  }
}
