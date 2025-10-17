import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/cloudinary_storage_service.dart';

class CloudinaryImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool showThumbnail;
  final bool compress;

  const CloudinaryImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.showThumbnail = false,
    this.compress = false,
  });

  @override
  Widget build(BuildContext context) {
    final cloudinaryService = CloudinaryStorageService();

    // Get optimized URL based on requirements
    String optimizedUrl;
    if (showThumbnail) {
      optimizedUrl = cloudinaryService.getThumbnailUrl(imageUrl);
    } else if (compress) {
      optimizedUrl = cloudinaryService.getCompressedUrl(imageUrl);
    } else if (width != null || height != null) {
      optimizedUrl = cloudinaryService.getOptimizedImageUrl(
        imageUrl,
        width: width?.toInt(),
        height: height?.toInt(),
      );
    } else {
      optimizedUrl = imageUrl;
    }

    return CachedNetworkImage(
      imageUrl: optimizedUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder:
          (context, url) =>
              placeholder ??
              Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.blue,
                  ),
                ),
              ),
      errorWidget:
          (context, url, error) =>
              errorWidget ??
              Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 30,
                ),
              ),
    );
  }
}

// Specific widget for post images
class PostImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? maxHeight;
  final VoidCallback? onTap;

  const PostImageWidget({
    super.key,
    required this.imageUrl,
    this.maxHeight = 300,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: maxHeight ?? 300,
          maxWidth: double.infinity,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CloudinaryImageWidget(
            imageUrl: imageUrl,
            width: double.infinity,
            compress: true, // Use compressed version for posts
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// Thumbnail widget for lists
class ThumbnailImageWidget extends StatelessWidget {
  final String imageUrl;
  final double size;
  final VoidCallback? onTap;

  const ThumbnailImageWidget({
    super.key,
    required this.imageUrl,
    this.size = 60,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CloudinaryImageWidget(
          imageUrl: imageUrl,
          width: size,
          height: size,
          showThumbnail: true, // Use thumbnail version
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// Profile image widget
class ProfileImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final VoidCallback? onTap;

  const ProfileImageWidget({
    super.key,
    this.imageUrl,
    this.size = 40,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[300],
        ),
        child: ClipOval(
          child:
              imageUrl != null && imageUrl!.isNotEmpty
                  ? CloudinaryImageWidget(
                    imageUrl: imageUrl!,
                    width: size,
                    height: size,
                    showThumbnail: true,
                    fit: BoxFit.cover,
                  )
                  : Icon(
                    Icons.person,
                    size: size * 0.6,
                    color: Colors.grey[600],
                  ),
        ),
      ),
    );
  }
}
