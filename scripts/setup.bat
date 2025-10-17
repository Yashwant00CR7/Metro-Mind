@echo off
REM Metro Mind Development Setup Script for Windows
REM This script helps set up the development environment for Metro Mind

echo 🌆 Metro Mind Development Setup
echo ================================
echo.

REM Check if Flutter is installed
echo [INFO] Checking Flutter installation...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Flutter is not installed. Please install Flutter first.
    echo Visit: https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
) else (
    echo [SUCCESS] Flutter is installed
)

REM Check if Git is installed
echo [INFO] Checking Git installation...
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Git is not installed. Please install Git first.
    pause
    exit /b 1
) else (
    echo [SUCCESS] Git is installed
)

REM Run Flutter doctor
echo [INFO] Running Flutter doctor...
flutter doctor
echo.
set /p "doctor_ok=Are all Flutter doctor issues resolved? (y/n): "
if /i not "%doctor_ok%"=="y" (
    echo [WARNING] Please resolve Flutter doctor issues before continuing
    pause
    exit /b 1
)

REM Install dependencies
echo [INFO] Installing Flutter dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install dependencies
    pause
    exit /b 1
) else (
    echo [SUCCESS] Dependencies installed successfully
)

REM Create config directory
if not exist "lib\config" mkdir lib\config

REM Create Firebase config template
if not exist "lib\config\firebase_config_template.dart" (
    echo // Firebase Configuration Template > lib\config\firebase_config_template.dart
    echo // Copy this file to firebase_config.dart and fill in your Firebase project details >> lib\config\firebase_config_template.dart
    echo. >> lib\config\firebase_config_template.dart
    echo class FirebaseConfig { >> lib\config\firebase_config_template.dart
    echo   static const String apiKey = "your-api-key-here"; >> lib\config\firebase_config_template.dart
    echo   static const String authDomain = "your-project.firebaseapp.com"; >> lib\config\firebase_config_template.dart
    echo   static const String projectId = "your-project-id"; >> lib\config\firebase_config_template.dart
    echo   static const String storageBucket = "your-project.appspot.com"; >> lib\config\firebase_config_template.dart
    echo   static const String messagingSenderId = "123456789"; >> lib\config\firebase_config_template.dart
    echo   static const String appId = "1:123456789:web:abcdef123456"; >> lib\config\firebase_config_template.dart
    echo } >> lib\config\firebase_config_template.dart
    echo [SUCCESS] Created Firebase config template
)

REM Create Cloudinary config template
if not exist "lib\config\cloudinary_config_template.dart" (
    echo // Cloudinary Configuration Template > lib\config\cloudinary_config_template.dart
    echo // Copy this file to cloudinary_config.dart and fill in your Cloudinary details >> lib\config\cloudinary_config_template.dart
    echo. >> lib\config\cloudinary_config_template.dart
    echo class CloudinaryConfig { >> lib\config\cloudinary_config_template.dart
    echo   static const String cloudName = "your-cloud-name"; >> lib\config\cloudinary_config_template.dart
    echo   static const String uploadPreset = "your-upload-preset"; >> lib\config\cloudinary_config_template.dart
    echo   static const String apiKey = "your-api-key"; >> lib\config\cloudinary_config_template.dart
    echo   static const String apiSecret = "your-api-secret"; >> lib\config\cloudinary_config_template.dart
    echo } >> lib\config\cloudinary_config_template.dart
    echo [SUCCESS] Created Cloudinary config template
)

REM Create environment file template
if not exist ".env.example" (
    echo # Environment Variables Template > .env.example
    echo # Copy this file to .env and fill in your actual values >> .env.example
    echo. >> .env.example
    echo # Firebase Configuration >> .env.example
    echo FIREBASE_API_KEY=your-firebase-api-key >> .env.example
    echo FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com >> .env.example
    echo FIREBASE_PROJECT_ID=your-project-id >> .env.example
    echo FIREBASE_STORAGE_BUCKET=your-project.appspot.com >> .env.example
    echo FIREBASE_MESSAGING_SENDER_ID=123456789 >> .env.example
    echo FIREBASE_APP_ID=1:123456789:web:abcdef123456 >> .env.example
    echo. >> .env.example
    echo # Cloudinary Configuration >> .env.example
    echo CLOUDINARY_CLOUD_NAME=your-cloud-name >> .env.example
    echo CLOUDINARY_UPLOAD_PRESET=your-upload-preset >> .env.example
    echo CLOUDINARY_API_KEY=your-api-key >> .env.example
    echo CLOUDINARY_API_SECRET=your-api-secret >> .env.example
    echo. >> .env.example
    echo # Mapbox Configuration >> .env.example
    echo MAPBOX_ACCESS_TOKEN=your-mapbox-access-token >> .env.example
    echo. >> .env.example
    echo # Development Settings >> .env.example
    echo DEBUG_MODE=true >> .env.example
    echo LOG_LEVEL=debug >> .env.example
    echo [SUCCESS] Created .env.example file
)

REM Run initial tests
echo [INFO] Running initial tests...
flutter test
if %errorlevel% neq 0 (
    echo [WARNING] Some tests failed. This is normal for initial setup.
) else (
    echo [SUCCESS] All tests passed!
)

echo.
echo 🎉 Setup completed successfully!
echo.
echo Next steps:
echo 1. Configure Firebase (see FIREBASE_SETUP.md)
echo 2. Configure Cloudinary (see CLOUDINARY_SETUP.md)
echo 3. Copy config templates and fill in your credentials
echo 4. Run 'flutter run' to start the app
echo.
echo For more information, see:
echo - README.md
echo - CONTRIBUTING.md
echo - Documentation files in the root directory
echo.
echo [SUCCESS] Happy coding! 🚀
echo.
pause