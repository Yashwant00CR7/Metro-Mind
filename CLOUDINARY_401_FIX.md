# 🔧 Cloudinary 401 Error Fix Guide

## 🚨 **The Problem**
You're getting a **401 Unauthorized** error when uploading images. This means Cloudinary is rejecting your upload request due to authentication issues.

## 🎯 **Root Cause**
The 401 error is caused by one of these issues:
1. **Incorrect Cloud Name**
2. **Missing Upload Preset**
3. **Upload preset not set to "Unsigned" mode**
4. **Upload preset has wrong permissions**

## 🔍 **Step-by-Step Fix**

### Step 1: Verify Your Cloud Name
1. Go to [Cloudinary Dashboard](https://console.cloudinary.com/)
2. Look at the URL - it should be: `https://console.cloudinary.com/console/c/YOUR_CLOUD_NAME`
3. The `YOUR_CLOUD_NAME` part is what you need
4. Current config shows: `metro_mind` - **verify this is correct**

### Step 2: Create the Upload Preset (CRITICAL)
1. In Cloudinary console, go to **Settings** → **Upload**
2. Scroll down to **Upload presets** section
3. Click **"Add upload preset"**
4. Configure exactly as follows:

```
Preset name: metro_mind_preset
Signing Mode: Unsigned ⚠️ MUST BE UNSIGNED!
Folder: metro_mind/posts
Max file size: 5000000 (5MB)
Allowed formats: jpg,png,gif,webp
Access control: Public read ✅
```

### Step 3: Double-Check Settings
- ✅ Preset name: `metro_mind_preset`
- ✅ Signing Mode: `Unsigned` (NOT signed!)
- ✅ Status: `Active`
- ✅ Public read access enabled

### Step 4: Update Your Cloud Name (if needed)
If your actual cloud name is different from `metro_mind`, update it in:
`lib/config/cloudinary_config.dart`:

```dart
static const String cloudName = 'your-actual-cloud-name'; // Replace this!
```

## 🧪 **Test Your Fix**

### Method 1: Use the Test Page
1. Run your app: `flutter run`
2. Click the ⚙️ settings button in the home screen
3. Click "Test Configuration"
4. It will show detailed debugging info

### Method 2: Try Upload
1. Create a new post with an image
2. Check the debug logs for detailed error messages
3. Look for the specific cause in the logs

## 🔍 **Common Mistakes**

### ❌ **Mistake 1: Wrong Signing Mode**
- Problem: Upload preset is set to "Signed" instead of "Unsigned"
- Fix: Change to "Unsigned" in the preset settings

### ❌ **Mistake 2: Incorrect Cloud Name**
- Problem: Cloud name doesn't match your actual Cloudinary account
- Fix: Copy exact cloud name from your dashboard URL

### ❌ **Mistake 3: Preset Doesn't Exist**
- Problem: Upload preset name is wrong or doesn't exist
- Fix: Create the preset with exact name `metro_mind_preset`

### ❌ **Mistake 4: Wrong Permissions**
- Problem: Upload preset has restricted access
- Fix: Enable public read access in preset settings

## 📋 **Verification Checklist**

Before trying again, verify:
- [ ] Cloud name matches exactly (case-sensitive)
- [ ] Upload preset named `metro_mind_preset` exists
- [ ] Upload preset is set to "Unsigned" mode
- [ ] Upload preset is "Active" status
- [ ] Max file size is set (5MB recommended)
- [ ] Allowed formats include jpg,png,gif,webp

## 🎯 **Quick Fix Commands**

If you need to change your cloud name, update this line in `cloudinary_config.dart`:

```dart
// Current (probably wrong):
static const String cloudName = 'metro_mind';

// Should be your actual cloud name from dashboard:
static const String cloudName = 'your-actual-cloud-name';
```

## 📱 **Expected Success Log**
After fixing, you should see logs like:
```
Uploading post image from bytes to Cloudinary...
Configuration check:
- Cloud Name: your-actual-cloud-name
- Upload Preset: metro_mind_preset
- Image size: 123456 bytes
Post image uploaded successfully from bytes: https://res.cloudinary.com/...
```

## 🆘 **Still Having Issues?**

If you're still getting 401 errors after following this guide:

1. **Double-check your cloud name** - This is the #1 cause
2. **Verify the upload preset exists and is unsigned**
3. **Try creating a new upload preset with a different name**
4. **Check Cloudinary account limits** (free tier: 25GB storage, 25GB bandwidth)

## 🔗 **Useful Links**
- [Cloudinary Dashboard](https://console.cloudinary.com/)
- [Upload Presets Documentation](https://cloudinary.com/documentation/upload_presets)
- [Unsigned Upload Guide](https://cloudinary.com/documentation/upload_images#unsigned_upload)