import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';

/// Wraps skeleton shapes in the moving shimmer highlight, with colours that suit light and dark.
class Shimmering extends StatelessWidget {
  const Shimmering({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Shimmer.fromColors(baseColor: c.shimmerBase, highlightColor: c.shimmerHighlight, child: child);
  }
}

/// One grey rounded block. Put several inside a [Shimmering] to sketch a screen while it loads.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius = 12});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(width: width, height: height, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)));
}

/// A card-shaped skeleton row: picture, two lines of text.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: const Row(children: [
          SkeletonBox(width: 52, height: 52, radius: 16),
          SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SkeletonBox(height: 14, width: 150), SizedBox(height: 10), SkeletonBox(height: 12)])),
        ]),
      );
}

/// A list of skeleton tiles, for screens that load a list.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5});
  final int count;

  @override
  Widget build(BuildContext context) => Shimmering(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [for (var i = 0; i < count; i++) const Padding(padding: EdgeInsets.only(bottom: 10), child: SkeletonTile())],
        ),
      );
}

/// The Home screen's shape: greeting, big balance card, section title, a few rows.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmering(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: const [
            SkeletonBox(width: 200, height: 26),
            SizedBox(height: 16),
            SkeletonBox(height: 130, radius: 24),
            SizedBox(height: 20),
            SkeletonBox(width: 110, height: 18),
            SizedBox(height: 12),
            SkeletonTile(),
            SizedBox(height: 10),
            SkeletonTile(),
            SizedBox(height: 10),
            SkeletonTile(),
          ],
        ),
      );
}
