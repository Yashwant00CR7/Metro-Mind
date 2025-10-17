# 🌆 Metro Mind

<div align="center">

**A Social Platform for Urban Issue Reporting & Community Engagement**

[![Flutter](https://img.shields.io/badge/Flutter-3.7.2-blue.svg)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Latest-orange.svg)](https://firebase.google.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)
[![GitHub issues](https://img.shields.io/github/issues/your-username/metro_mind.svg)](https://github.com/your-username/metro_mind/issues)
[![GitHub stars](https://img.shields.io/github/stars/your-username/metro_mind.svg)](https://github.com/your-username/metro_mind/stargazers)

Metro Mind is a Flutter-based social media application that empowers citizens to report, discuss, and track urban infrastructure issues like waterlogging, traffic problems, and civic concerns.

[Features](#-features) • [Installation](#-installation) • [Documentation](#-documentation) • [Contributing](#-contributing) • [License](#-license)

</div>

---

## 🎯 Features

### 🔐 Authentication
- Secure email/password registration and login
- User session management
- Profile customization

### 📝 Post Management
- Create posts with text and images
- Add location tags and hashtags
- Real-time feed updates
- Like, comment, and share posts

### 👤 User Profiles
- Customizable profile photos
- User statistics (posts, likes, comments)
- View personal and other users' profiles

### 🔍 Discovery
- Search posts by keywords and hashtags
- Trending posts (Today, This Week, All Time)
- Location-based filtering
- Bookmark favorite posts

### 💬 Social Interaction
- Comment threads with nested replies
- Like posts and comments
- Real-time notifications
- User mentions and hashtags

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.7.2+
- Dart SDK 3.0.0+
- Firebase account
- Cloudinary account (for image storage)
- Git

### One-Click Setup

**Linux/macOS:**
```bash
git clone https://github.com/your-username/metro_mind.git
cd metro_mind
chmod +x scripts/setup.sh
./scripts/setup.sh
```

**Windows:**
```cmd
git clone https://github.com/your-username/metro_mind.git
cd metro_mind
scripts\setup.bat
```

### Manual Installation

1. **Clone the repository**
```bash
git clone https://github.com/your-username/metro_mind.git
cd metro_mind
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
- Create a Firebase project at https://console.firebase.google.com
- Add your app (Android/iOS/Web)
- Download and place configuration files
- Enable Authentication and Firestore
- See [Firebase Setup Guide](FIREBASE_SETUP.md) for detailed instructions

4. **Configure Cloudinary**
- Sign up at https://cloudinary.com
- Copy `lib/config/cloudinary_config_template.dart` to `lib/config/cloudinary_config.dart`
- Update with your credentials
- See [Cloudinary Setup Guide](CLOUDINARY_SETUP.md) for detailed instructions

5. **Run the app**
```bash
# Development
flutter run

# Specific platforms
flutter run -d windows    # Windows
flutter run -d chrome     # Web
flutter run -d android    # Android
flutter run -d ios        # iOS
```

---

## 📱 Supported Platforms

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

---

## 🏗️ Tech Stack

- **Framework:** Flutter 3.x
- **State Management:** Provider
- **Backend:** Firebase (Auth, Firestore)
- **Storage:** Cloudinary
- **UI:** Material Design 3

### Key Dependencies
```yaml
firebase_core: ^3.8.1
firebase_auth: ^5.3.3
cloud_firestore: ^5.5.0
provider: ^6.1.2
image_picker: ^1.1.2
cloudinary_public: ^0.23.1
```

---

## 📂 Project Structure

```
lib/
├── config/              # Configuration files
├── models/              # Data models
├── providers/           # State management
├── services/            # Backend services
├── widgets/             # Reusable UI components
├── screens/             # App screens
└── main.dart           # Entry point
```

---

## 🎨 Screenshots

*Add your app screenshots here*

---

## 🔧 Configuration

### Firebase Setup
1. Create a Firebase project
2. Enable Email/Password authentication
3. Create Firestore database
4. Set up security rules (see `firebase_storage_rules.txt`)

### Cloudinary Setup
1. Sign up at https://cloudinary.com
2. Get your cloud name and upload preset
3. Update `lib/config/cloudinary_config.dart`

---

## 📖 Documentation

### Setup Guides
- [Firebase Setup Guide](FIREBASE_SETUP.md) - Complete Firebase configuration
- [Cloudinary Configuration](CLOUDINARY_SETUP.md) - Image storage setup
- [Architecture Guide](ARCHITECTURE.md) - Technical architecture overview

### Development
- [Contributing Guidelines](CONTRIBUTING.md) - How to contribute
- [Security Policy](SECURITY.md) - Security guidelines and reporting
- [Changelog](CHANGELOG.md) - Version history and changes

### Project Information
- [Feature Documentation](COMPLETE_FEATURE_LIST.md) - Detailed feature list
- [Deployment Guide](DEPLOYMENT_GUIDE.md) - Production deployment
- [Project Structure](PROJECT_STRUCTURE.md) - Codebase organization

---

## 🧪 Testing

Run analyzer:
```bash
flutter analyze
```

Run tests:
```bash
flutter test
```

---

## 🚢 Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

### Windows
```bash
flutter build windows --release
```

---

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Quick Contribution Steps
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Setup
```bash
# Clone your fork
git clone https://github.com/your-username/metro_mind.git
cd metro_mind

# Run setup script
./scripts/setup.sh  # Linux/macOS
# or
scripts\setup.bat   # Windows

# Start developing!
flutter run
```

### Code of Conduct
Please note that this project is released with a [Code of Conduct](CODE_OF_CONDUCT.md). By participating in this project you agree to abide by its terms.

---

## 📄 License

This project is licensed under the MIT License.

---

## 👥 Authors

Built with ❤️ for better urban communities

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend infrastructure
- Cloudinary for image management
- The open-source community

---

## 📞 Support

For issues and questions:
- Create an issue in the repository
- Check existing documentation
- Review Firebase and Flutter docs

---

**Status:** ✅ Production Ready

**Version:** 1.0.0

**Last Updated:** January 2025
