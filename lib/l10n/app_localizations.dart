import 'package:flutter/material.dart';

/// Uygulama metinleri — Türkçe ve İngilizce.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isTr => locale.languageCode == 'tr';

  static const supportedLocales = [
    Locale('tr'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  // Nav
  String get navHome => isTr ? 'Ana Sayfa' : 'Home';
  String get navTuner => isTr ? 'Akort' : 'Tuner';
  String get navMetronome => isTr ? 'Metronom' : 'Metronome';

  // Home
  String get homeTagline => isTr
      ? 'Profesyonel gitar akort ve metronom aracı.'
      : 'Professional guitar tuning and metronome tool.';
  String get tunerCardTitle => isTr ? 'Gitar Akordu' : 'Guitar Tuner';
  String get tunerCardSubtitle => isTr
      ? 'Gerçek zamanlı pitch analizi ile otomatik tel algılama.'
      : 'Auto-detect strings with real-time pitch analysis.';
  String get metronomeCardTitle => navMetronome;
  String get metronomeCardSubtitle => isTr
      ? '40–240 BPM arası ayarlanabilir tempo.'
      : 'Adjustable tempo from 40 to 240 BPM.';
  String get tuningTipTitle => isTr ? 'Akort ipucu' : 'Tuning tip';
  String get tuningTipBody => isTr
      ? 'Telin birini hafifçe çekin ve çınlamasına izin verin. Daha kararlı akort için notanın altından değil, üstünden akortlayın.'
      : 'Pluck a single string gently and let it ring. Tune up to the note rather than down for better tuning stability.';
  String get language => isTr ? 'Dil' : 'Language';
  String get turkish => 'Türkçe';
  String get english => 'English';

  // Tuner
  String get guitarTuner => isTr ? 'Gitar Akordu' : 'Guitar Tuner';
  String get auto => isTr ? 'Otomatik' : 'Auto';
  String get selectTuning => isTr ? 'Akort Seç' : 'Select Tuning';
  String get playAString => isTr ? 'Tel çalın' : 'Play a string';
  String get inTune => isTr ? 'Akortlu' : 'In Tune';
  String get tuneDown => isTr ? 'İndir' : 'Tune Down';
  String get tuneUp => isTr ? 'Yükselt' : 'Tune Up';
  String get micListening => isTr ? 'Dinliyor' : 'Listening';
  String get micDenied => isTr ? 'Mik. reddedildi' : 'Mic denied';
  String get micUnavailable => isTr ? 'Mik. yok' : 'Mic n/a';
  String get micIdle => isTr ? 'Beklemede' : 'Idle';

  String guitarType() => isTr ? '6 telli gitar' : 'Guitar 6-string';

  String tuningLabel(String id) => switch (id) {
        'standard' => isTr ? 'Standart' : 'Standard',
        'dropD' => 'Drop D',
        'halfStepDown' => isTr ? 'Yarım ton pes' : 'Half Step Down',
        'openG' => 'Open G',
        _ => id,
      };

  // Metronome
  String get beat => isTr ? 'Vuruş' : 'Beat';
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
