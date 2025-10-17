# 📁 Metro Mind - Project Structure

## 🏗️ Complete Directory Structure

```
metro_mind/
├── android/                          # Android platform files
├── ios/                              # iOS platform files
├── web/                              # Web platform files
├── windows/                          # Windows platform files
├── linux/                            # Linux platform files
├── macos/                            # macOS platform files
│
├── assets/                           # Static assets
│   ├── images/                       # Image assets
│   │   └── google_logo.png          # Google authentication logo
│   └── README.md                     # Assets documentation
│
├── lib/                              # Main application code
│   ├── config/                       # Configuration files
│   │   └── cloudinary_config.dart   # Cloudinary settings
│   │
│   ├── models/                       # Data models
│   │   ├── comment_model.dart       # Comment data structure
│   │   ├── post_model.dart          # Post data structure
│   │   └── user_model.dart          # User data structure
│   │
│   ├── onboarding/                   # Onboarding flow
│   │   └── onboarding_screen.dart   # First-time user experience
│   │
│   ├── pages/                        # Page containers
│   │   └── main_navigation.dart     # Bottom navigation wrapper
│   │
│   ├── providers/                    # State management
│   │   ├── auth_provider.dart       # Authentication state
│   │   └── theme_provider.dart      # Theme management
│   │
│   ├── services/                     # Business logic & APIs
│   │   ├── auth_service.dart        # Authentication service
│   │   ├── cloudinary_storage_service.dart  # Image upload
│   │   └── firestore_service.dart   # Database operations
│   │
│   ├── theme/                        # Styling
│   │   └── app_theme.dart           # App-wide theme
│   │
│   ├── utils/                        # Utilities
│   │   └── app_router.dart          # Navigation routing
│   │
│   ├── widgets/                      # Reusable components
│   │   ├── cloudinary_image_widget.dart  # Image display
│   │   ├── comment_card.dart        # Comment UI
│   │   ├── posts_list.dart          # Post feed
│   │   └── skeleton_loader.dart     # Loading animation
│   │
│   ├── analytics_screen.dart         # 📊 Analytics dashboard
│   ├── bookmarks_screen.dart         # 🔖 Saved posts
│   ├── chat_screen.dart              # 💬 Messaging
│   ├── comment_screen.dart           # 💬 Comment threads
│   ├── edit_profile_screen.dart      # ✏️ Edit profile
│   ├── firebase_options.dart         # Firebase config
│   ├── home_screen.dart              # 🏠 Main feed
│   ├── login_screen.dart             # 🔐 Login
│   ├── main.dart                     # 🚀 App entry point
│   ├── notifications_screen.dart     # 🔔 Notifications
│   ├── post_screen.dart              # ➕ Create post
│   ├── profile_screen.dart           # 👤 User profile
│   ├── search_screen.dart            # 🔍 Search
│   ├── settings_screen.dart          # ⚙️ Settings
│   ├── signup_screen.dart            # 📝 Registration
│   ├── splash_screen.dart            # 🌟 Launch screen
│   └── trending_screen.dart          # 📈 Trending posts
│
├── test/                             # Test files
│   └── widget_test.dart             # Widget tests
│
├── .gitignore                        # Git ignore rules
├── analysis_options.yaml             # Dart analyzer config
├── pubspec.yaml                      # Dependencies
├── pubspec.lock                      # Locked dependencies
│
└── Documentation/                    # Project documentation
    ├── CLOUDINARY_SETUP.md          # Cloudinary guide
    ├── COMPLETE_FEATURE_LIST.md     # All features
    ├── DEPLOYMENT_GUIDE.md          # Deployment instructions
    ├── EDIT_PROFILE_FEATURE.md      # Edit profile docs
    ├── FEATURE_SUMMARY.md           # Feature summary
    ├── FIREBASE_SETUP.md            # Firebase guide
    ├── NEW_FEATURES_ADDED.md        # New features
    ├── NEXT_STEPS.md                # Next steps
    ├── POST_CARD_LAYOUT.md          # Post card design
    ├── PROJECT_COMPLETE.md          # Completion status
    ├── PROJECT_STRUCTURE.md         # This file
    └── README.md                    # Main documentation
```

---

## 📱 Screen Organization

### Authentication Flow
```
splash_screen.dart
    ↓
onboarding_screen.dart (first time)
    ↓
login_screen.dart ←→ signup_screen.dart
    ↓
home_screen.dart
```

### Main Navigation
```
home_screen.dart (Feed)
    ├── post_screen.dart (Create)
    ├── search_screen.dart (Search)
    ├── trending_screen.dart (Trending)
    ├── bookmarks_screen.dart (Saved)
    ├── notifications_screen.dart (Alerts)
    ├── analytics_screen.dart (Stats)
    ├── profile_screen.dart (Profile)
    │   └── edit_profile_screen.dart (Edit)
    └── settings_screen.dart (Settings)
```

### Post Interaction
```
home_screen.dart
    ↓
post_card (in posts_list.dart)
    ├── Like/Unlike
    ├── comment_screen.dart (Comments)
    ├── Share
    └── Bookmark
```

---

## 🗂️ File Categories

### Core Files (Entry Points)
- `main.dart` - Application entry point
- `firebase_options.dart` - Firebase configuration
- `pubspec.yaml` - Project dependencies

### Configuration
- `config/cloudinary_config.dart` - Image storage settings
- `theme/app_theme.dart` - UI styling
- `utils/app_router.dart` - Navigation routes

### Data Layer
- `models/*.dart` - Data structures
- `services/*.dart` - Business logic
- `providers/*.dart` - State management

### UI Layer
- `*_screen.dart` - Full screens
- `widgets/*.dart` - Reusable components
- `pages/*.dart` - Page containers

---

## 📦 Key Dependencies

### Firebase
```yaml
firebase_core: ^3.6.0
firebase_auth: ^5.3.1
cloud_firestore: ^5.4.3
```

### State Management
```yaml
provider: ^6.1.1
```

### UI/UX
```yaml
google_fonts: ^6.1.0
flutter_animate: ^4.5.0
cached_network_image: ^3.3.0
shimmer: ^3.0.0
```

### Storage
```yaml
cloudinary_public: ^0.21.0
shared_preferences: ^2.2.2
```

### Utilities
```yaml
image_picker: ^1.0.4
geolocator: ^10.1.0
permission_handler: ^11.1.0
http: ^1.1.0
```

---

## 🎯 Code Organization Principles

### 1. **Separation of Concerns**
- Models: Data structures only
- Services: Business logic
- Providers: State management
- Screens: UI presentation
- Widgets: Reusable components

### 2. **Feature-Based Structure**
Each feature has:
- Screen file (UI)
- Model (if needed)
- Service methods (in shared services)
- Widgets (if reusable)

### 3. **Naming Conventions**
- **Screens:** `feature_screen.dart`
- **Widgets:** `feature_widget.dart`
- **Models:** `feature_model.dart`
- **Services:** `feature_service.dart`
- **Providers:** `feature_provider.dart`

### 4. **Import Organization**
```dart
// 1. Dart/Flutter imports
import 'package:flutter/material.dart';

// 2. Package imports
import 'package:provider/provider.dart';

// 3. Local imports
import 'models/user_model.dart';
import 'services/auth_service.dart';
```

---

## 🔧 Configuration Files

### pubspec.yaml
- Dependencies
- Assets
- Fonts
- App metadata

### analysis_options.yaml
- Linting rules
- Code style
- Best practices

### .gitignore
- Build files
- IDE files
- Sensitive data
- Generated files

---

## 📊 Assets Management

### Current Structure
```
assets/
├── images/
│   └── google_logo.png
└── README.md
```

### Adding New Assets
1. Place in appropriate subfolder
2. Update `pubspec.yaml`
3. Reference in code: `'assets/images/filename.png'`

---

## 🚀 Build Outputs

### Android
```
build/app/outputs/
├── apk/
│   └── release/
│       └── app-release.apk
└── bundle/
    └── release/
        └── app-release.aab
```

### iOS
```
build/ios/
└── iphoneos/
    └── Runner.app
```

### Web
```
build/web/
├── index.html
├── main.dart.js
└── assets/
```

### Windows
```
build/windows/
└── x64/
    └── runner/
        └── Release/
```

---

## 📝 Documentation Files

### Setup Guides
- `FIREBASE_SETUP.md` - Firebase configuration
- `CLOUDINARY_SETUP.md` - Image storage setup
- `DEPLOYMENT_GUIDE.md` - Deployment instructions

### Feature Documentation
- `COMPLETE_FEATURE_LIST.md` - All features
- `NEW_FEATURES_ADDED.md` - Recent additions
- `EDIT_PROFILE_FEATURE.md` - Profile editing
- `POST_CARD_LAYOUT.md` - Post card design

### Project Status
- `PROJECT_COMPLETE.md` - Completion status
- `NEXT_STEPS.md` - Future plans
- `README.md` - Main documentation

---

## 🎨 Design System Location

### Colors
Defined in: `lib/theme/app_theme.dart`

### Typography
Using: Google Fonts (Material Design)

### Components
Located in: `lib/widgets/`

---

## 🔒 Security

### Sensitive Files (Not in Git)
- `firebase_options.dart` (generated)
- `lib/config/cloudinary_config.dart` (contains keys)
- `.env` files (if used)

### Public Files
- All other source code
- Documentation
- Assets (non-sensitive)

---

## 📈 Scalability

### Current Structure Supports:
- ✅ Adding new screens
- ✅ Adding new features
- ✅ Adding new services
- ✅ Multiple developers
- ✅ Code reusability
- ✅ Easy testing
- ✅ Easy maintenance

### Future Expansion:
- Feature modules
- Microservices
- Plugin architecture
- Multi-language support

---

## 🧪 Testing Structure

```
test/
├── unit/           # Unit tests
├── widget/         # Widget tests
└── integration/    # Integration tests
```

---

## ✅ Best Practices Applied

1. **Clean Architecture** - Separation of concerns
2. **SOLID Principles** - Maintainable code
3. **DRY** - Don't Repeat Yourself
4. **Consistent Naming** - Easy to navigate
5. **Documentation** - Well documented
6. **Version Control** - Git best practices
7. **Code Quality** - Linting enabled

---

## 📞 Quick Reference

### Find a Feature
- **Authentication:** `lib/login_screen.dart`, `lib/signup_screen.dart`
- **Posts:** `lib/post_screen.dart`, `lib/widgets/posts_list.dart`
- **Profile:** `lib/profile_screen.dart`, `lib/edit_profile_screen.dart`
- **Analytics:** `lib/analytics_screen.dart`
- **Notifications:** `lib/notifications_screen.dart`

### Find a Service
- **Auth:** `lib/services/auth_service.dart`
- **Database:** `lib/services/firestore_service.dart`
- **Storage:** `lib/services/cloudinary_storage_service.dart`

### Find a Model
- **User:** `lib/models/user_model.dart`
- **Post:** `lib/models/post_model.dart`
- **Comment:** `lib/models/comment_model.dart`

---

**Last Updated:** January 2025
**Version:** 2.0.0
**Status:** ✅ Production Ready
