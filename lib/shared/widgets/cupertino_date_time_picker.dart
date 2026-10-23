import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// iOS-style date + time wheel in a bottom sheet, used on both platforms.
/// Returns null when dismissed or cancelled.
Future<DateTime?> showCupertinoDateTimePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime min,
  required DateTime max,
}) {
  final lo = DateTime(min.year, min.month, min.day, min.hour, min.minute);
  var start = DateTime(
    initial.year,
    initial.month,
    initial.day,
    initial.hour,
    initial.minute,
  );
  if (start.isBefore(lo)) start = lo;
  if (start.isAfter(max)) start = max;
  var picked = start;
  final cs = Theme.of(context).colorScheme;
  final m = MaterialLocalizations.of(context);
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (ctx) => Container(
      height: 320,
      padding: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(m.cancelButtonLabel),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, picked),
                    child: Text(
                      m.okButtonLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(context).brightness,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(
                      fontSize: 20,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.dateAndTime,
                  use24hFormat: true,
                  initialDateTime: start,
                  minimumDate: lo,
                  maximumDate: max,
                  onDateTimeChanged: (d) => picked = d,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
