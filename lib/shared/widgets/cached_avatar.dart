import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../shared/theme/theme_context.dart';

class CachedAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;

  const CachedAvatar({super.key, this.imageUrl, this.radius = 18});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: context.cs.surfaceContainerHigh,
        child: Icon(
          Icons.person,
          size: radius,
          color: context.cs.onSurfaceVariant,
        ),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        memCacheWidth: (radius * 2 * MediaQuery.devicePixelRatioOf(context))
            .round(),
        placeholder: (_, _) => Container(
          width: radius * 2,
          height: radius * 2,
          color: context.cs.surfaceContainerHighest,
        ),
        errorWidget: (_, _, _) => CircleAvatar(
          radius: radius,
          backgroundColor: context.cs.surfaceContainerHigh,
          child: Icon(Icons.person, size: radius),
        ),
      ),
    );
  }
}
