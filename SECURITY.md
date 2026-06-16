# Güvenlik Politikası

## Desteklenen sürümler

| Sürüm | Destekleniyor |
|-------|---------------|
| 1.0.x | Evet |

## Bildirim

Güvenlik açığı tespit ederseniz lütfen **herkese açık issue açmayın**.

1. Repodaki **Security Advisory** veya **Private vulnerability report** özelliğini kullanın.
2. Alternatif olarak proje sahibine doğrudan iletişime geçin.

Mümkünse şunları ekleyin:
- Etkilenen sürüm / platform (Android / iOS)
- Adım adım yeniden üretme yöntemi
- Etki değerlendirmesi (veri sızıntısı, izin kötüye kullanımı vb.)

## Veri ve gizlilik

Tunerio:
- Mikrofon verisini **yalnızca cihaz üzerinde** işler; sunucuya ses göndermez.
- Kullanıcı tercihlerini (dil) `SharedPreferences` ile yerel olarak saklar.
- Üçüncü taraf analitik veya reklam SDK'sı içermez.

## Geliştirici güvenlik kontrol listesi

Push öncesi:

- [ ] `.env`, `key.properties`, `*.jks` / `*.keystore` commit edilmedi
- [ ] `android/local.properties` commit edilmedi (kişisel SDK yolları)
- [ ] Kodda API anahtarı / token / parola yok
- [ ] `flutter analyze` ve `flutter test` temiz

## Bağımlılıklar

Güncel bağımlılıklar için:

```bash
flutter pub outdated
```

Kritik CVE bildirimleri için GitHub Dependabot etkinleştirilmiştir (`.github/dependabot.yml`).
