import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Circular avatar with disk/memory caching, a placeholder while loading and
/// a graceful fallback (initials or a custom widget) when the URL is missing
/// or the image fails to load. Works on web and mobile.
///
/// Images are decoded at the displayed size (`memCacheWidth`), so a 4 MB
/// photo shown at 48 px does not occupy 4 MB of memory.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    this.imageUrl,
    this.name,
    this.radius = 24,
    this.backgroundColor,
    this.foregroundColor,
    this.placeholder,
    super.key,
  });

  final String? imageUrl;

  /// Used for the initials fallback.
  final String? name;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Overrides the initials fallback (e.g. a person icon).
  final Widget? placeholder;

  /// First letter of [name], or `?`.
  static String initialsOf(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child:
          placeholder ??
          Text(
            initialsOf(name),
            style: TextStyle(
              fontSize: radius * 0.8,
              fontWeight: FontWeight.bold,
              color: foregroundColor,
            ),
          ),
    );

    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;

    final cacheSize = (radius * 2 * MediaQuery.devicePixelRatioOf(context))
        .round();

    return CachedNetworkImage(
      imageUrl: url,
      memCacheWidth: cacheSize,
      memCacheHeight: cacheSize,
      fadeInDuration: const Duration(milliseconds: 150),
      imageBuilder: (_, image) => CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor,
        backgroundImage: image,
      ),
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

/// Rectangular cached network image with placeholder and error fallback.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.imageUrl,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    super.key,
  });

  final String? imageUrl;
  final Widget fallback;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;

    final ratio = MediaQuery.devicePixelRatioOf(context);
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      memCacheWidth: width == null ? null : (width! * ratio).round(),
      memCacheHeight: height == null ? null : (height! * ratio).round(),
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}
