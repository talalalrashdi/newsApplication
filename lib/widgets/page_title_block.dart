import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

class CollapsiblePageHeader extends StatelessWidget {
  const CollapsiblePageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.horizontalPadding = 20,
    this.backgroundColor = const Color(0xFFF8F7F3),
  });

  final String title;
  final String subtitle;
  final double horizontalPadding;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _CollapsiblePageHeaderDelegate(
        title: title,
        subtitle: subtitle,
        horizontalPadding: horizontalPadding,
        backgroundColor: backgroundColor,
      ),
    );
  }
}

class PageTitleBlock extends StatelessWidget {
  const PageTitleBlock({
    super.key,
    required this.title,
    required this.subtitle,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final String title;
  final String subtitle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: const Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF6B6258),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsiblePageHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _CollapsiblePageHeaderDelegate({
    required this.title,
    required this.subtitle,
    required this.horizontalPadding,
    required this.backgroundColor,
  });

  final String title;
  final String subtitle;
  final double horizontalPadding;
  final Color backgroundColor;

  @override
  double get minExtent => 64;

  @override
  double get maxExtent => 118;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double availableHeight = maxExtent - shrinkOffset;
    final double progress =
        (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final double titleSize = lerpDouble(32, 22, progress)!;
    final double subtitleOpacity = (1 - (progress * 1.75)).clamp(0.0, 1.0);
    final double titleBottomPadding = lerpDouble(10, 4, progress)!;
    final bool showSubtitle = subtitleOpacity > 0.12 && availableHeight > 86;

    return Container(
      color: backgroundColor,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        6,
        horizontalPadding,
        titleBottomPadding,
      ),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              textAlign: TextAlign.right,
              textScaler: TextScaler.noScaling,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineMedium?.copyWith(
                fontSize: titleSize,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: const Color(0xFF111111),
              ),
            ),
            if (showSubtitle) ...[
              const SizedBox(height: 2),
              Opacity(
                opacity: subtitleOpacity,
                child: IgnorePointer(
                  ignoring: subtitleOpacity == 0,
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    textScaler: TextScaler.noScaling,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF6B6258),
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _CollapsiblePageHeaderDelegate oldDelegate) {
    return title != oldDelegate.title ||
        subtitle != oldDelegate.subtitle ||
        horizontalPadding != oldDelegate.horizontalPadding ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}
