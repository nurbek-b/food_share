import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

/// The Koshuna mark: a house with a ladle and rising steam inside, drawn from
/// a 120×120 geometry so it stays crisp at any size.
///
/// [color] fills the house; [cutColor] is the "negative space" colour of the
/// ladle and steam, so pass the background colour the mark sits on.
class KoshunaMark extends StatelessWidget {
  final double size;

  /// Null = the theme's primary colour.
  final Color? color;

  /// Null = the theme's surface colour.
  final Color? cutColor;

  /// Optional looping 0..1 value that animates the steam above the ladle.
  /// Null = static steam (the default everywhere except the splash screen).
  final Animation<double>? steam;

  const KoshunaMark({
    super.key,
    this.size = 96,
    this.color,
    this.cutColor,
    this.steam,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Koshuna',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _MarkPainter(
          color ?? context.cs.primary,
          cutColor ?? context.cs.surface,
          steam,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final Color color;
  final Color cutColor;
  final Animation<double>? steam;
  const _MarkPainter(this.color, this.cutColor, this.steam)
    : super(repaint: steam);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 120);

    final fill = Paint()..color = color;
    // Roof: a triangle whose corners are rounded by a thick round-joined stroke.
    final roof = Path()
      ..moveTo(60, 17)
      ..lineTo(16, 52)
      ..lineTo(104, 52)
      ..close();
    canvas.drawPath(roof, fill);
    canvas.drawPath(
      roof,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 48, 72, 56),
        const Radius.circular(10),
      ),
      fill,
    );

    // Ladle bowl.
    final cut = Paint()..color = cutColor;
    final bowl = Path()
      ..moveTo(38, 80)
      ..lineTo(70, 80)
      ..cubicTo(70, 90, 64, 96, 54, 96)
      ..cubicTo(44, 96, 38, 90, 38, 80)
      ..close();
    canvas.drawPath(bowl, cut);

    final stroke = Paint()
      ..color = cutColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Ladle handle.
    final handle = Path()
      ..moveTo(67, 80)
      ..cubicTo(73, 74, 74, 66, 80, 58)
      ..cubicTo(82, 55, 85.5, 56.5, 84, 60);
    canvas.drawPath(handle, stroke..strokeWidth = 4.5);

    // Steam. Static when [steam] is null; otherwise each wisp rises, sways
    // and fades in/out, offset in phase from its neighbours.
    stroke.strokeWidth = 2.8;
    const xs = [45.0, 53.0, 61.0];
    final t = steam?.value;
    for (var i = 0; i < xs.length; i++) {
      final x = xs[i];
      final wisp = Path()
        ..moveTo(x, 72)
        ..cubicTo(x - 3, 69, x + 3, 67, x, 63);
      if (t == null) {
        canvas.drawPath(wisp, stroke);
        continue;
      }
      final p = (t + i * 0.34) % 1.0;
      final fade = math.sin(math.pi * p); // 0 -> 1 -> 0 over one rise
      final dx = math.sin(2 * math.pi * (p + i * 0.3)) * 1.6;
      final dy = -15.0 * p;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.drawPath(
        wisp,
        Paint()
          ..color = cutColor.withAlpha((255 * fade).round())
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.8,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.cutColor != cutColor || old.steam != steam;
}

/// Mark + lowercase "koshuna" wordmark (Nunito 800), stacked.
class KoshunaLogo extends StatelessWidget {
  final double markSize;

  /// Null = the theme's primary colour.
  final Color? color;

  /// Background the logo sits on (used for the mark's cut-outs). Null = the
  /// theme's surface colour.
  final Color? background;

  /// Optional looping 0..1 animation for the mark's steam (see [KoshunaMark]).
  final Animation<double>? steam;

  const KoshunaLogo({
    super.key,
    this.markSize = 112,
    this.color,
    this.background,
    this.steam,
  });

  /// Light-on-brand variant for the splash screen.
  const KoshunaLogo.onBrand({super.key, this.markSize = 120, this.steam})
    : color = AppColors.backgroundLight,
      background = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final fontSize = markSize * 0.305;
    final fg = color ?? context.cs.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KoshunaMark(
          size: markSize,
          color: color,
          cutColor: background,
          steam: steam,
        ),
        SizedBox(height: markSize * 0.02),
        Text(
          'koshuna',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.02 * fontSize,
            height: 1,
            color: fg,
          ),
        ),
      ],
    );
  }
}
