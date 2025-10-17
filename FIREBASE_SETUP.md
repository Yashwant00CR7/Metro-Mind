# Metro Mind - Firebase Integration Guide

Metro Mind is a Flutter application for reporting and tracking urban issues like waterlogging, traffic, and infrastructure problems. This guide explains how to set up Firebase integration.

## 🔥 Firebase Features Integrated

### 1. Firebase Authentication
- **Email/Password Authentication**: Secure user registration and login
- **User Profile Management**: Update display name, photo, and profile data
- **Password Reset**: Email-based password recovery
- **Account Management**: Delete account functionality

### 2. Cloud Firestore Database
- **User Profiles**: Store user information and statistics
- **Posts Management**: Create, read, update, and delete posts
- **Comments System**: Nested comments and replies
- **Like System**: Like/unlike posts and comments
- **Real-time Updates**: Live data synchronization

### 3. Firebase Storage
- **Image Uploads**: Profile pictures and post images
- **Progress Tracking**: Upload progress monitoring
- **Multiple Formats**: Support for various image formats
- **Automatic Optimization**: Image compression and optimization

## 🛠️ Setup Instructions

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `metro-mind` (or your preferred name)
4. Enable Google Analytics (optional)
5. Click "Create project"

### Step 2: Enable Authentication

1. In Firebase Console, go to **Authentication** > **Sign-in method**
2. Enable **Email/Password** authentication
3. Optionally enable **Email link (passwordless sign-in)**

### Step 3: Set up Firestore Database

1. Go to **Firestore Database** > **Create database**
2. Choose **Start in test mode** (for development)
3. Select a location close to your users
4. Click **Done**

### Step 4: Set up Storage

1. Go to **Storage** > **Get started**
2. Review security rules (start in test mode for development)
3. Choose a location (same as Firestore)
4. Click **Done**

### Step 5: Add Your App to Firebase

#### For Android:
1. Click **Add app** > **Android**
2. Enter package name: `com.example.metro_mind` (or your package name)
3. Download `google-services.json`
4. Place it in `android/app/` directory

#### For iOS:
1. Click **Add app** > **iOS**
2. Enter bundle ID: `com.example.metroMind`
3. Download `GoogleService-Info.plist`
4. Add it to `ios/Runner/` directory

#### For Web:
1. Click **Add app** > **Web**
2. Register app with nickname
3. Copy the Firebase config object

### Step 6: Update Firebase Configuration

Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration:

```dart
// Replace these with your actual Firebase configuration values
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',              // From google-services.json
  appId: 'YOUR_ANDROID_APP_ID',                // From google-services.json
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID', // From google-services.json
  projectId: 'YOUR_PROJECT_ID',                // Your Firebase project ID
  storageBucket: 'YOUR_PROJECT_ID.appspot.com', // Your storage bucket
);

// Similar updates for web, iOS, etc.
```

### Step 7: Install Dependencies

Run in your project directory:

```bash
flutter pub get
```

### Step 8: Configure Platform-Specific Settings

#### Android Configuration:
1. Open `android/build.gradle`
2. Add to dependencies (if not already present):
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
   }
   ```

3. Open `android/app/build.gradle`
4. Add at the bottom:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

#### iOS Configuration:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Add `GoogleService-Info.plist` to Runner target
3. Ensure minimum iOS version is 11.0 in `ios/Podfile`

## 📱 How to Use

### User Authentication

```dart
// Login
final authProvider = Provider.of<AuthProvider>(context, listen: false);
bool success = await authProvider.signInWithEmailAndPassword(email, password);

// Register
bool success = await authProvider.registerWithEmailAndPassword(email, password, displayName);

// Logout
await authProvider.signOut();
```

### Creating Posts

```dart
// Create a post with image
final firestoreService = FirestoreService();
String postId = await firestoreService.createPost(
  content: "Waterlogging issue in Koramangala",
  imageUrl: imageUrl, // From Firebase Storage
  location: "Koramangala, Bangalore",
  tags: ["#waterlogging", "#infrastructure"],
);
```

### Uploading Images

```dart
// Upload image to Firebase Storage
final storageService = StorageService();
String imageUrl = await storageService.uploadPostImage(imageFile);
```

## 🗄️ Database Structure

### Users Collection (`users`)
```
users/{userId}
├── uid: string
├── email: string
├── displayName: string
├── photoURL: string
├── postCount: number
├── followersCount: number
├── followingCount: number
├── createdAt: timestamp
├── updatedAt: timestamp
└── isActive: boolean
```

### Posts Collection (`posts`)
```
posts/{postId}
├── uid: string (author ID)
├── authorName: string
├── authorPhotoURL: string
├── content: string
├── imageUrl: string
├── location: string
├── tags: array[string]
├── likes: array[string] (user IDs)
├── likesCount: number
├── commentsCount: number
├── sharesCount: number
├── validationScore: number
├── category: string
├── createdAt: timestamp
├── updatedAt: timestamp
└── isActive: boolean
```

### Comments Collection (`comments`)
```
comments/{commentId}
├── postId: string
├── uid: string (author ID)
├── authorName: string
├── authorPhotoURL: string
├── content: string
├── parentCommentId: string (for replies)
├── likes: array[string]
├── likesCount: number
├── repliesCount: number
├── createdAt: timestamp
├── updatedAt: timestamp
└── isActive: boolean
```

## 🔒 Security Rules

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own user document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null; // Allow reading other users' public info
    }
    
    // Posts are readable by all authenticated users
    match /posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.uid;
      allow update, delete: if request.auth != null && request.auth.uid == resource.data.uid;
    }
    
    // Comments are readable by all authenticated users
    match /comments/{commentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.uid;
      allow update, delete: if request.auth != null && request.auth.uid == resource.data.uid;
    }
  }
}
```

### Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_images/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /post_images/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

## 🚀 Running the App

1. Ensure Firebase is properly configured
2. Run the app:
   ```bash
   flutter run
   ```

3. Test the features:
   - User registration and login
   - Creating posts with images
   - Real-time updates
   - Image uploads

## 🔧 Troubleshooting

### Common Issues:

1. **"Target of URI doesn't exist" errors**
   - Run `flutter pub get` to install dependencies

2. **Firebase not initialized**
   - Ensure `Firebase.initializeApp()` is called in `main()`
   - Check `firebase_options.dart` configuration

3. **Permission denied errors**
   - Update Firestore and Storage security rules
   - Ensure user is authenticated

4. **Image upload failures**
   - Check internet connection
   - Verify Storage security rules
   - Ensure proper file permissions

## 📚 Additional Resources

- [Firebase Flutter Documentation](https://firebase.flutter.dev/)
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firebase Auth Documentation](https://firebase.google.com/docs/auth)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.