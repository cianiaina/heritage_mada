import 'package:flutter/material.dart';

/// Widget intelligent pour afficher une image de lieu patrimonial.
/// Gère automatiquement :
///   - Les assets locaux  (ex: "assets/images/ambohimanga.jpg")
///   - Les URLs réseau    (ex: "https://...")
///   - L'image de fallback si aucune image n'est disponible
class PlaceImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const PlaceImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  bool get _isAsset => imageUrl.startsWith('assets/');
  bool get _isNetwork => imageUrl.startsWith('http');

  Widget _fallback(BuildContext context, Object? error, StackTrace? stack) {
    if (errorBuilder != null && error != null) {
      return errorBuilder!(context, error, stack);
    }
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE8E0D8),
      child: const Center(
        child: Icon(
          Icons.account_balance_rounded,
          size: 48,
          color: Color(0xFFA63D40),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _fallback(context, null, null);
    }

    if (_isAsset) {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (ctx, err, stack) => _fallback(ctx, err, stack),
      );
    }

    if (_isNetwork) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFF8F5F2),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFA63D40),
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (ctx, err, stack) => _fallback(ctx, err, stack),
      );
    }

    return _fallback(context, null, null);
  }
}