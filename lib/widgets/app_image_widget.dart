import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/app_image.dart';

class AppImageWidget extends StatelessWidget {
  final AppImage? image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget fallback;

  const AppImageWidget({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (image == null || image!.isEmpty) {
      return fallback;
    }

    switch (image!.type) {
      case AppImageType.asset:
        return Image.asset(
          image!.path!,
          width: width,
          height: height,
          fit: fit,
        );
      case AppImageType.file:
        if (kIsWeb) {
          return fallback;
        } else {
          return Image.file(
            File(image!.path!),
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => fallback,
          );
        }
      case AppImageType.memory:
        return Image.memory(
          image!.bytes!,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => fallback,
        );
    }
  }
}
