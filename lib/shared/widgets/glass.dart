import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

/// "Liquid glass" surface: the content behind is blurred and tinted, a soft
/// gradient fakes the curved-glass refraction, a bright hairline catches the
/// light along the edge, and a diffuse shadow lifts it off the page.
///
/// [tint] is the glass colour (white for neutral glass, a brand colour for
/// tinted buttons); [opacity] is how milky it is. On a photo use a low
/// opacity (~0.18); on the light page background use ~0.55.
class GlassSurface extends StatelessWidget {
  Widget _maybeBlur(Widget content) => blurEnabled
      ? BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: content,
        )
      : content;

  final Widget child;
  final double radius;
  final Color? tint;
  final double opacity;
  final double blur;
  final EdgeInsetsGeometry padding;
  final bool shadow;

  /// Set false for chips inside scrolling lists: a [BackdropFilter] forces an
  /// off-screen layer per widget, and a few per card make scrolling stutter.
  /// Without it the surface is a plain translucent fill.
  final bool blurEnabled;

  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 24,
    this.tint,
    this.opacity = 0.55,
    this.blur = 22,
    this.padding = EdgeInsets.zero,
    this.shadow = true,
    this.blurEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final palette = context.palette;
    final tint = this.tint ?? palette.glassTint;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: palette.glassShadow),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: _maybeBlur(
          Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tint.withValues(alpha: (opacity * 1.35).clamp(0, 1)),
                  tint.withValues(alpha: opacity * 0.65),
                ],
              ),
              // Specular edge: brighter than the fill, like light on glass.
              border: Border.all(color: palette.glassEdge, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Pressable glass button with a springy "squish" on touch.
class GlassButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? tint;
  final double opacity;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double? height;
  final bool shadow;

  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tint,
    this.opacity = 0.55,
    this.radius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.height = 44,
    this.shadow = true,
  });

  /// Brand-green glass for primary actions.
  const GlassButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.radius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.height = 44,
    this.shadow = true,
  }) : tint = AppColors.primary,
       opacity = 0.82;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: GlassSurface(
            radius: widget.radius,
            tint: widget.tint,
            opacity: widget.opacity,
            blur: 16,
            shadow: widget.shadow,
            padding: widget.padding,
            child: SizedBox(
              height: widget.height,
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
