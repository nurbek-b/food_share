import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';

/// Ticks once a second and rebuilds with the remaining "mm:ss" until
/// [deadline]. [builder] receives the formatted time and whether it ran out.
class CountdownText extends StatefulWidget {
  final DateTime deadline;
  final Widget Function(BuildContext context, String time, bool finished)
  builder;

  const CountdownText({
    super.key,
    required this.deadline,
    required this.builder,
  });

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.deadline.difference(DateTime.now());
    return widget.builder(
      context,
      formatCountdown(remaining),
      remaining <= Duration.zero,
    );
  }
}
