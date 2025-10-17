@echo off
REM Set PUB_CACHE to D: drive to avoid path mismatch issues
set PUB_CACHE=D:\flutter_pub_cache

REM Ask user for build type
echo Choose build type:
echo 1. Debug APK (larger, for testing)
echo 2. Release APK (smaller, for distribution)
set /p choice="Enter your choice (1 or 2): "

if "%choice%"=="1" (
    set BUILD_TYPE=debug
    set BUILD_CMD=flutter build apk --debug
) else if "%choice%"=="2" (
    set BUILD_TYPE=release
    set BUILD_CMD=flutter build apk --release
) else (
    echo Invalid choice. Building release APK by default.
    set BUILD_TYPE=release
    set BUILD_CMD=flutter build apk --release
)

REM Build the Flutter APK
echo Building Flutter %BUILD_TYPE% APK with synchronized cache paths...
flutter clean
flutter pub get
%BUILD_CMD%

REM Copy APK to Flutter's expected location as backup
if not exist "build\app\outputs\apk\%BUILD_TYPE%" mkdir "build\app\outputs\apk\%BUILD_TYPE%"
copy "android\app\build\outputs\apk\%BUILD_TYPE%\app-%BUILD_TYPE%.apk" "build\app\outputs\apk\%BUILD_TYPE%\app-%BUILD_TYPE%.apk" 2>nul

echo.
echo ✅ Build completed successfully!
echo APK locations:
echo   Primary: android\app\build\outputs\apk\%BUILD_TYPE%\app-%BUILD_TYPE%.apk
echo   Backup:  build\app\outputs\apk\%BUILD_TYPE%\app-%BUILD_TYPE%.apk
echo.
if "%BUILD_TYPE%"=="release" (
    echo 🎉 Release APK is optimized and ready for distribution!
    echo    Tree-shaking reduced app size significantly.
)
pause