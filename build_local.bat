@echo off
echo Building Flutter Calculator App locally...
echo.

REM Check if Flutter is in PATH
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found in PATH
    echo Please install Flutter and add to PATH, or use GitHub Actions instead.
    pause
    exit /b 1
)

echo Getting dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: flutter pub get failed
    pause
    exit /b 1
)

echo Generating launcher icons...
flutter pub run flutter_launcher_icons:main
if %errorlevel% neq 0 (
    echo WARNING: Icon generation failed (non-critical)
)

echo Running tests...
flutter test
if %errorlevel% neq 0 (
    echo ERROR: Tests failed
    pause
    exit /b 1
)

echo Building release APKs (split per ABI)...
flutter build apk --release --split-per-abi
if %errorlevel% neq 0 (
    echo ERROR: APK build failed
    pause
    exit /b 1
)

echo Building App Bundle...
flutter build appbundle --release
if %errorlevel% neq 0 (
    echo ERROR: App Bundle build failed
    pause
    exit /b 1
)

echo.
echo ===============================
echo BUILD SUCCESSFUL!
echo ===============================
echo.
echo Output files:
dir build\app\outputs\flutter-apk\*.apk
dir build\app\outputs\bundle\release\*.aab
echo.
pause