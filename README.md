# Calculator App 🧮

Modern, şık ve karanlık/aydınlık temalı Flutter hesap makinesi uygulaması. Temel ve Bilimsel modları arasında geçiş yapabilirsiniz.

## ✨ Özellikler

- **Temel Mod**: 4 işlem, %, ±, C/⌫
- **Bilimsel Mod**: sin, cos, tan, log, ln, √, x², x³, xʸ, π, e, n!, 10ˣ, eˣ
- **Material 3 Adaptive** tasarım (Android/iOS'a uyumlu)
- **Karanlık/Aydınlık tema** (Sistem ayarına göre otomatik)
- **Canlı sonuç görüntüleme** (yazarken hesaplar)
- **Smooth animasyonlar**

## 🚀 GitHub'a Yükleyip APK Almak

### 1. GitHub'da yeni repository oluşturun
- GitHub.com → **New repository**
- Repository name: `calculator-app` (veya istediğiniz isim)
- Public/Private seçin
- **README, .gitignore, license EKLEMEYİN** (zaten var)
- **Create repository**

### 2. Projeyi yerel olarak başlatıp gönderin
```bash
cd calculator_app
git init
git add .
git commit -m "Initial commit: Flutter calculator with basic & scientific modes"
git branch -M main
git remote add origin https://github.com/KULLANICI_ADINIZ/calculator-app.git
git push -u origin main
```
> `KULLANICI_ADINIZ` kısmını kendi GitHub kullanıcı adınızla değiştirin.

### 3. GitHub Actions otomatik çalışacak
- Repository'nizde **Actions** sekmesine gidin
- "Build Android APK" workflow'u otomatik tetiklenecek
- Bekleyin (yaklaşık 3-5 dakika)

### 4. APK'yi indirin
**Yöntem A - Artifacts (her push'ta):**
- Actions → ilgili workflow run → **Artifacts** bölümünden `debug-apks` veya `release-apks` indirin
- ZIP içinde `app-arm64-v8a-release.apk` (veya diğer ABI'ler) bulunur

**Yöntem B - Releases (sadece tag push'ta):**
```bash
git tag v1.0.0
git push origin v1.0.0
```
- Bu bir **GitHub Release** oluşturur
- Repository → **Releases** → `v1.0.0` → Assets bölümünden APK/AAB indirin

## 📱 APK Türleri

| Tür | Açıklama | Kullanım |
|-----|----------|----------|
| `app-arm64-v8a-release.apk` | 64-bit ARM (modern cihazlar) | **Çoğu telefon için bu** |
| `app-armeabi-v7a-release.apk` | 32-bit ARM (eski cihazlar) | Eski Android cihazlar |
| `app-x86_64-release.apk` | x86_64 (emülatörler) | Test/emülatör |
| `app-release.aab` | App Bundle | Play Store yüklemesi için |

## 🛠 Yerel Geliştirme (İsterseniz)

```bash
# Flutter kuruluysa
flutter pub get
flutter run

# APK build
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

## 📂 Proje Yapısı

```
calculator_app/
├── lib/
│   └── main.dart              # Ana uygulama kodu
├── android/                   # Android proje yapısı (tam)
│   ├── app/
│   │   ├── build.gradle.kts
│   │   ├── src/main/
│   │   │   ├── AndroidManifest.xml
│   │   │   └── kotlin/.../MainActivity.kt
│   │   └── proguard-rules.pro
│   ├── build.gradle.kts
│   ├── settings.gradle.kts
│   ├── gradle.properties
│   ├── gradlew / gradlew.bat
│   └── gradle/wrapper/
├── .github/workflows/
│   └── build-apk.yml          # CI/CD pipeline
├── pubspec.yaml
├── .gitignore
└── README.md
```

## 🎨 Tema Özelleştirme

`lib/main.dart` içinde `_lightColorScheme` ve `_darkColorScheme` için `seedColor` değiştirerek marka renginizi ayarlayın:

```dart
final _lightColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF6750A4), // Burayı değiştirin
  brightness: Brightness.light,
);
```

## 📄 Lisans

MIT License - Serbest kullanım ve dağıtım.