# Tunerio

Profesyonel gitar akort ve metronom aracı. Flutter ile geliştirilmiş, Android ve iOS için tasarlanmış mobil uygulama.

## Özellikler

### Gitar akordu
- Gerçek zamanlı pitch algılama (mikrofon)
- Otomatik tel tanıma ve manuel tel seçimi
- Cent göstergesi ve akort yönü (Tune Up / Tune Down)
- Akort modları: Standart, Drop D, Yarım ton pes, Open G
- Görsel fretboard ve akort ibresi

### Metronom
- 40–240 BPM arası ayarlanabilir tempo
- Ölçü seçenekleri: 2/4, 3/4, 4/4, 6/4, 8/4
- Vuruş animasyonu ve dokunsal geri bildirim
- Asset tabanlı tik sesleri

### Genel
- Türkçe / İngilizce dil desteği (varsayılan: English)
- Karanlık tema
- Alt navigasyon: Ana Sayfa, Akort, Metronom

## Ekran görüntüleri

| Ana sayfa (EN) | Ana sayfa (TR) | Akort | Metronom |
|---|---|---|---|
| ![Home EN](assets/homescreens/tunerio_homescreen_english.jpeg) | ![Home TR](assets/homescreens/tunerio_homescreen_turkish.jpeg) | ![Tuner](assets/homescreens/tunerio_tunescreen.jpeg) | ![Metronome](assets/homescreens/tunerio_metronomes.jpeg) |

## Gereksinimler

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.38+
- Dart 3.10+
- Android Studio / Xcode (platform derlemesi için)
- Fiziksel cihaz veya emülatör (akort için mikrofon gerekir)

## Kurulum

```bash
git clone https://github.com/Zeylmztr/Tunerio.git
cd Tunerio
flutter pub get
flutter run
```

## Derleme

```bash
# Android APK (debug)
flutter build apk --debug

# Android APK (release)
flutter build apk --release

# iOS (macOS gerekir)
flutter build ios --release
```

## İzinler

| İzin | Amaç |
|------|------|
| `RECORD_AUDIO` / Mikrofon | Gitar tel frekansını algılamak için |
| `INTERNET` (yalnızca debug) | Flutter hot reload / geliştirme araçları |

Ses verisi cihaz dışına gönderilmez; pitch analizi yerel olarak yapılır.

## Proje yapısı

```
lib/
├── main.dart                 # Uygulama girişi
├── l10n/                     # Yerelleştirme (TR / EN)
├── screens/                  # Ana ekranlar
├── services/                 # Akort, metronom, dil servisleri
├── widgets/                  # Gauge, fretboard, nav bar
├── models/                   # Akort ve nota modelleri
└── theme/                    # Renkler ve tema
assets/
├── images/                   # Gitar görselleri
└── sounds/                   # Metronom sesleri
```

## Test

```bash
flutter analyze
flutter test
```

## Güvenlik

- Gizli anahtar, API token veya `.env` dosyası repoda **bulunmaz**.
- Release imzalama dosyaları (`*.jks`, `key.properties`) `.gitignore` ile hariç tutulur.
- Güvenlik açığı bildirimi için [SECURITY.md](SECURITY.md) dosyasına bakın.

## Lisans

Bu proje özel kullanım içindir (`publish_to: none`).
