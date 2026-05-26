import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// A reusable skeleton loader widget for loading states.
/// Usage:
///   SkeletonLoader(width: double.infinity, height: 20)
///   SkeletonLoader.card()
///   SkeletonLoader.postCard()
///   SkeletonLoader.avatar(radius: 28)
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12,
    this.isCircle = false,
  });

  const SkeletonLoader.avatar({
    super.key,
    double radius = 28,
  })  : width = radius * 2,
        height = radius * 2,
        borderRadius = radius,
        isCircle = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF1A1F2E) : Colors.grey.shade300;
    final highlightColor = isDark ? const Color(0xFF242B3D) : Colors.grey.shade100;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: isCircle
              ? BorderRadius.circular(width / 2)
              : BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  /// A full post card skeleton
  static Widget postCard() {
    return Builder(builder: (context) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.06)
                : Colors.grey.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SkeletonLoader.avatar(radius: 22),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonLoader(width: 140, height: 14),
                    SizedBox(height: 6),
                    SkeletonLoader(width: 80, height: 11),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SkeletonLoader(width: double.infinity, height: 14),
            const SizedBox(height: 8),
            const SkeletonLoader(width: double.infinity, height: 14),
            const SizedBox(height: 8),
            const SkeletonLoader(width: 200, height: 14),
            const SizedBox(height: 16),
            const SkeletonLoader(width: double.infinity, height: 180, borderRadius: 16),
            const SizedBox(height: 16),
            Row(
              children: const [
                SkeletonLoader(width: 60, height: 28, borderRadius: 14),
                SizedBox(width: 12),
                SkeletonLoader(width: 60, height: 28, borderRadius: 14),
                SizedBox(width: 12),
                SkeletonLoader(width: 60, height: 28, borderRadius: 14),
              ],
            ),
          ],
        ),
      );
    });
  }

  /// A story ring skeleton
  static Widget storyItem() {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: const [
          SkeletonLoader.avatar(radius: 30),
          SizedBox(height: 6),
          SkeletonLoader(width: 56, height: 10),
        ],
      ),
    );
  }

  /// A student card skeleton (for discover/community screens)
  static Widget studentCard() {
    return Builder(builder: (context) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.06)
                : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            const SkeletonLoader.avatar(radius: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonLoader(width: 140, height: 14),
                  SizedBox(height: 8),
                  SkeletonLoader(width: 100, height: 11),
                  SizedBox(height: 10),
                  SkeletonLoader(width: 180, height: 24, borderRadius: 12),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Feed skeleton — shows multiple post cards
  static Widget feedList({int count = 3}) {
    return Column(
      children: List.generate(count, (_) => postCard()),
    );
  }
}
