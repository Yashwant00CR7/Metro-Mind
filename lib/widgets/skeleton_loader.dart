import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.cardColor(true).withValues(alpha: 0.3),
      highlightColor: AppTheme.textSecondary(true).withValues(alpha: 0.1),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.cardColor(true),
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class MessageSkeleton extends StatelessWidget {
  final bool isUser;

  const MessageSkeleton({super.key, this.isUser = false});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          SkeletonLoader(
            width: screenWidth * (isUser ? 0.7 : 0.8),
            height: screenHeight * 0.08,
            borderRadius: BorderRadius.circular(16),
          ),
          if (!isUser) ...[
            SizedBox(height: screenHeight * 0.01),
            Row(
              children: [
                SkeletonLoader(
                  width: screenWidth * 0.2,
                  height: screenHeight * 0.03,
                  borderRadius: BorderRadius.circular(16),
                ),
                SizedBox(width: screenWidth * 0.02),
                SkeletonLoader(
                  width: screenWidth * 0.25,
                  height: screenHeight * 0.03,
                  borderRadius: BorderRadius.circular(16),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class PostSkeleton extends StatelessWidget {
  const PostSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image skeleton
        SkeletonLoader(
          width: double.infinity,
          height: screenHeight * 0.25,
          borderRadius: BorderRadius.circular(16),
        ),

        SizedBox(height: screenHeight * 0.02),

        // Text input skeleton
        SkeletonLoader(
          width: double.infinity,
          height: screenHeight * 0.08,
          borderRadius: BorderRadius.circular(16),
        ),

        SizedBox(height: screenHeight * 0.02),

        // Generated features skeleton
        SkeletonLoader(
          width: screenWidth * 0.4,
          height: screenHeight * 0.025,
          borderRadius: BorderRadius.circular(8),
        ),

        SizedBox(height: screenHeight * 0.015),

        // Alert skeleton
        SkeletonLoader(
          width: double.infinity,
          height: screenHeight * 0.12,
          borderRadius: BorderRadius.circular(12),
        ),

        SizedBox(height: screenHeight * 0.015),

        // Features list skeleton
        ...List.generate(
          5,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: screenHeight * 0.01),
            child: Row(
              children: [
                SkeletonLoader(
                  width: screenWidth * 0.04,
                  height: screenWidth * 0.04,
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
                SizedBox(width: screenWidth * 0.03),
                SkeletonLoader(
                  width: screenWidth * 0.6,
                  height: screenHeight * 0.02,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: Column(
        children: [
          // Top section skeleton
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonLoader(
                width: screenWidth * 0.15,
                height: screenHeight * 0.025,
                borderRadius: BorderRadius.circular(8),
              ),
              Row(
                children: [
                  SkeletonLoader(
                    width: screenWidth * 0.1,
                    height: screenWidth * 0.1,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  SkeletonLoader(
                    width: screenWidth * 0.1,
                    height: screenWidth * 0.1,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: screenHeight * 0.04),

          // Logo skeleton
          SkeletonLoader(
            width: screenWidth * 0.25,
            height: screenWidth * 0.25,
            borderRadius: BorderRadius.circular(screenWidth * 0.125),
          ),

          SizedBox(height: screenHeight * 0.03),

          // Title skeleton
          SkeletonLoader(
            width: screenWidth * 0.6,
            height: screenHeight * 0.04,
            borderRadius: BorderRadius.circular(8),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Subtitle skeleton
          SkeletonLoader(
            width: screenWidth * 0.8,
            height: screenHeight * 0.025,
            borderRadius: BorderRadius.circular(8),
          ),

          SizedBox(height: screenHeight * 0.06),

          // Location title skeleton
          SkeletonLoader(
            width: screenWidth * 0.7,
            height: screenHeight * 0.03,
            borderRadius: BorderRadius.circular(8),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Search input skeleton
          SkeletonLoader(
            width: double.infinity,
            height: screenHeight * 0.06,
            borderRadius: BorderRadius.circular(12),
          ),

          SizedBox(height: screenHeight * 0.02),

          // Suggestions skeleton
          Expanded(
            child: SkeletonLoader(
              width: double.infinity,
              height: double.infinity,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
