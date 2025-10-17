# Cloudinary Integration Setup Guide

## Overview
This guide explains how to set up and use Cloudinary for image storage in your Metro Mind Flutter app.

## Prerequisites
1. Create a free Cloudinary account at https://cloudinary.com/users/register/free
2. Get your Cloudinary credentials from the dashboard

## Setup Steps

### 1. Cloudinary Account Setup
1. Go to https://cloudinary.com and create a free account
2. Once logged in, go to your Dashboard
3. Note down these credentials:
   - **Cloud Name** (e.g., `your-cloud-name`)
   - **API Key** (e.g., `123456789012345`)
   - **API Secret** (e.g., `abcdefghijklmnopqrstuvwxyz123456`)

### 2. Create Upload Preset
1. In your Cloudinary console, go to **Settings** → **Upload**
2. Scroll down to **Upload presets**
3. Click **Add upload preset**
4. Configure:
   - **Preset name**: `metro_mind_preset`
   - **Signing Mode**: `Unsigned` (important for client-side uploads)
   - **Folder**: `metro_mind` (optional but recommended)
   - **Resource type**: `Auto`
   - **Allowed formats**: `jpg,png,gif,webp`
   - **Max file size**: `5MB`
   - **Transformation**: Add any default transformations if needed
5. Save the preset

### 3. Update Configuration
Edit `lib/config/cloudinary_config.dart` and replace the placeholder values:

```dart
class CloudinaryConfig {
  // Replace with your actual Cloudinary credentials
  static const String cloudName = 'your-actual-cloud-name';
  static const String apiKey = 'your-actual-api-key';      // Not used in unsigned uploads
  static const String apiSecret = 'your-actual-api-secret'; // Not used in unsigned uploads
  
  // Replace with your actual upload preset name
  static const String unsignedUploadPreset = 'metro_mind_preset';
  
  // Folder structure (customize as needed)
  static const String postsFolder = 'metro_mind/posts';
  static const String profilesFolder = 'metro_mind/profiles';
  static const String commentsFolder = 'metro_mind/comments';
}
```

## Usage Examples

### 1. Upload Post Image
```dart
final cloudinaryService = CloudinaryStorageService();
final imageFile = File(imagePath);
final postId = 'unique_post_id';

String? imageUrl = await cloudinaryService.uploadPostImage(imageFile, postId);
if (imageUrl != null) {
  print('Image uploaded: $imageUrl');
} else {
  print('Upload failed');
}
```

### 2. Upload from Bytes (Web Support)
```dart
final cloudinaryService = CloudinaryStorageService();
final imageBytes = await xFile.readAsBytes();
final postId = 'unique_post_id';

String? imageUrl = await cloudinaryService.uploadPostImageFromBytes(
  imageBytes, 
  postId, 
  'image.jpg'
);
```

### 3. Display Images with Optimization
```dart
// Post image with compression
PostImageWidget(
  imageUrl: 'https://res.cloudinary.com/your-cloud/image/upload/v1234567890/metro_mind/posts/image.jpg',
  maxHeight: 300,
  onTap: () {
    // Handle tap
  },
)

// Thumbnail image
ThumbnailImageWidget(
  imageUrl: imageUrl,
  size: 60,
  onTap: () {
    // Handle tap
  },
)

// Profile image
ProfileImageWidget(
  imageUrl: userProfileImageUrl,
  size: 40,
  onTap: () {
    // Handle tap
  },
)
```

### 4. Get Optimized URLs
```dart
final cloudinaryService = CloudinaryStorageService();

// Get thumbnail (150x150)
String thumbnailUrl = cloudinaryService.getThumbnailUrl(originalUrl);

// Get compressed version (max width 800px)
String compressedUrl = cloudinaryService.getCompressedUrl(originalUrl);

// Custom optimization
String customUrl = cloudinaryService.getOptimizedImageUrl(
  originalUrl,
  width: 400,
  height: 300,
  quality: '80',
  format: 'webp',
);
```

## Features

### Automatic Optimizations
- **Format optimization**: Automatically serves WebP for supported browsers
- **Quality optimization**: Reduces file size while maintaining visual quality
- **Responsive images**: Serves appropriate sizes based on device
- **Lazy loading**: Built-in with CachedNetworkImage

### Security Features
- **Unsigned uploads**: No API secrets exposed in client code
- **Upload presets**: Control allowed file types, sizes, and transformations
- **Folder organization**: Automatically organizes images in folders

### Performance Benefits
- **CDN delivery**: Global CDN for fast image loading
- **Caching**: Aggressive caching with CachedNetworkImage
- **Compression**: Automatic image compression
- **Transformation**: On-the-fly image transformations

## File Structure
```
lib/
├── config/
│   └── cloudinary_config.dart          # Configuration file
├── services/
│   └── cloudinary_storage_service.dart  # Main service
└── widgets/
    └── cloudinary_image_widget.dart     # Image display widgets
```

## Important Notes

### Security
- **Never** include API secrets in client-side code
- Use unsigned upload presets for client uploads
- Consider implementing server-side validation for production

### Quotas (Free Plan)
- **Storage**: 25GB
- **Bandwidth**: 25GB/month
- **Transformations**: 25,000/month
- **Requests**: 1,000,000/month

### Best Practices
1. **Image Optimization**: Always use optimized URLs for better performance
2. **Error Handling**: Implement proper error handling for upload failures
3. **Fallbacks**: Provide fallback images for failed loads
4. **Caching**: Use CachedNetworkImage for efficient caching
5. **File Size Limits**: Validate file sizes before upload (recommended: 5MB max)

## Troubleshooting

### Common Issues
1. **Upload fails**: Check upload preset name and configuration
2. **Images don't load**: Verify URLs and network connectivity
3. **CORS errors**: Ensure your domain is allowed in Cloudinary settings
4. **Large file uploads**: Check file size limits in upload preset

### Debug Tips
- Enable debug prints in development
- Check Cloudinary logs in the dashboard
- Verify upload preset settings
- Test with small images first

## Migration from Local Storage
The app has been updated to use Cloudinary instead of local storage. The old `LocalStorageService` is still available as a fallback if needed.

To completely remove local storage:
1. Remove `local_storage_service.dart`
2. Remove `local_image_widget.dart`
3. Update any remaining references

## Support
- Cloudinary Documentation: https://cloudinary.com/documentation
- Flutter Integration: https://pub.dev/packages/cloudinary_public
- Community Support: https://support.cloudinary.com/