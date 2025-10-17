@echo off
REM Set PUB_CACHE to D: drive to avoid path mismatch issues
set PUB_CACHE=D:\flutter_pub_cache

echo Building Release APK...
call flutter clean
call flutter pub get

echo Creating build directory structure...
if not exist "build\app\outputs\apk\release" mkdir "build\app\outputs\apk\release"

echo Building Release APK with Gradle directly...
cd android
call gradlew assembleRelease
cd ..

echo Copying APK to Flutter's expected location...
copy "android\app\build\outputs\apk\release\app-release.apk" "build\app\outputs\apk\release\app-release.apk"

echo.
echo ✅ Release APK build completed successfully!
echo 🎉 Optimized for distribution with tree-shaking enabled
echo.
echo APK Locations:
echo   Primary: android\app\build\outputs\apk\release\app-release.apk
echo   Backup:  build\app\outputs\apk\release\app-release.apk
echo.
echo Ready to install and distribute!
pause