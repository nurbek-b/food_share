import 'package:intl/intl.dart';

/// "250 сом" — whole soms, thin-space grouping for thousands ("1 250 сом").
String formatSom(num amount) {
  final rounded = amount.round();
  final grouped = NumberFormat.decimalPattern(
    'ru',
  ).format(rounded).replaceAll(' ', ' ');
  return '$grouped сом';
}

/// "18:00" in 24-hour local time.
String formatClock(DateTime time) => DateFormat('HH:mm').format(time);

/// "mm:ss" countdown, never negative.
String formatCountdown(Duration d) {
  final safe = d.isNegative ? Duration.zero : d;
  final m = safe.inMinutes.toString().padLeft(2, '0');
  final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
