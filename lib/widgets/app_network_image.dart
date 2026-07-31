import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/constants/app_colors.dart';

/// Cached network image with a shimmer placeholder and a graceful fallback.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.zero;
    Widget child;

    if (url == null || url!.isEmpty) {
      child = _fallback();
    } else {
      // Cap decode resolution to the display size (× DPR) so small thumbnails
      // don't decode full-resolution images — avoids memory pressure/jank.
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
      child = CachedNetworkImage(
        imageUrl: url!,
        fit: fit,
        width: width,
        height: height,
        memCacheWidth: width != null ? (width! * dpr).round() : null,
        memCacheHeight: height != null ? (height! * dpr).round() : null,
        placeholder: (_, __) => _shimmer(),
        errorWidget: (_, __, ___) => _fallback(),
      );
    }

    return ClipRRect(borderRadius: radius, child: child);
  }

  Widget _shimmer() => Shimmer.fromColors(
        baseColor: AppColors.surfaceAlt,
        highlightColor: Colors.white,
        child: Container(width: width, height: height, color: Colors.white),
      );

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: AppColors.bgSoft,
        child: const Center(
          child: Icon(Icons.restaurant_menu, color: AppColors.gold, size: 36),
        ),
      );
}
