# Metro Mind - Login & Signup Debugging Guide

## Overview
I've added debug logging to help identify why the login and signup functionality isn't working correctly. Follow these steps to debug the issue:

## Step 1: Run the App with Debug Console

1. Open the terminal in VS Code (Ctrl + ` or View > Terminal)
2. Navigate to the metro_mind directory:
   ```cmd
   cd "metro_mind"
   ```
3. Run the app in debug mode:
   ```cmd
   flutter run --debug -d windows
   ```
   or
   ```cmd
   flutter run --debug -d chrome
   ```

## Step 2: Test Login/Signup Functionality

### For Testing Login:
1. Go to the login screen
2. Enter any email and password (e.g., test@example.com, password123)
3. Click the LOGIN button
4. Watch the console output for debug messages starting with "DEBUG:"

### For Testing Signup:
1. Go to the signup screen
2. Enter a full name, email, and password (password must be 6+ characters)
3. Click the SIGN UP button
4. Watch the console output for debug messages

## Step 3: Check Console Output

Look for these debug messages in the console:

### Login Debug Messages:
- `DEBUG: Starting login process...`
- `DEBUG: Email: [email]`
- `DEBUG AuthService: Attempting to sign in with email: [email]`
- `DEBUG AuthService: Firebase Auth Exception: [code] - [message]` (if error)
- `DEBUG: Login success: [true/false]`
- `DEBUG: Navigating to home screen...` (if successful)

### Signup Debug Messages:
- `DEBUG: Starting signup process...`
- `DEBUG: Email: [email]`
- `DEBUG AuthService: Attempting to register with email: [email]`
- `DEBUG AuthService: Registration successful for user: [uid]`
- `DEBUG: Signup success: [true/false]`
- `DEBUG: Navigating to home screen...` (if successful)

## Step 4: Common Issues and Solutions

### Issue 1: Firebase Not Initialized
**Symptoms:** Error messages about Firebase not being initialized
**Solution:** Make sure you have a valid `google-services.json` file in `android/app/`

### Issue 2: Web Configuration Missing
**Symptoms:** App works on Android but not on web/Chrome
**Solution:** Firebase web configuration is now properly set up in `firebase_options.dart`

### Issue 3: Network Connectivity
**Symptoms:** Timeout or network error messages
**Solution:** Check internet connection and Firebase project settings

### Issue 4: Invalid Credentials
**Symptoms:** "user-not-found" or "wrong-password" errors
**Solution:** Try creating a new account first with signup, then test login

### Issue 5: Navigation Issues
**Symptoms:** Login/signup appears successful but doesn't navigate to home screen
**Solution:** Check if you see "DEBUG: Navigating to home screen..." in console

## Step 5: Create Test Account

If you don't have a test account, follow these steps:

1. Go to signup screen
2. Use these test credentials:
   - Full Name: Test User
   - Email: test@metromind.com
   - Password: testuser123
3. Click SIGN UP
4. If successful, you can then test login with the same credentials

## Step 6: Report Results

After testing, please provide:

1. **Platform tested:** Windows/Chrome/Android
2. **Console output:** Copy all DEBUG messages from the console
3. **What happened:** Did the app navigate to home screen? Did you see any error messages?
4. **Steps taken:** What you clicked and what you entered

## Additional Notes

- The debug logging will help identify exactly where the process is failing
- All Firebase operations are now properly wrapped with error handling
- The app should show clear error messages if something goes wrong
- Make sure you have a stable internet connection for Firebase operations

## Troubleshooting Commands

If you need to clean and rebuild:
```cmd
flutter clean
flutter pub get
flutter run --debug
```

If you're still having issues, please share the console output so I can help you further!