import '../../../../shared/widgets/cupertino_date_time_picker.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

String shortTime(BuildContext context, DateTime t) => MaterialLocalizations.of(
  context,
).formatTimeOfDay(TimeOfDay.fromDateTime(t), alwaysUse24HourFormat: true);

/// "14:30" for today, "19 окт. · 14:30" for another day.
String formatEtaTime(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final today = t.year == now.year && t.month == now.month && t.day == now.day;
  final time = shortTime(context, t);
  if (today) return time;
  return '${MaterialLocalizations.of(context).formatMediumDate(t)} · $time';
}

Future<DateTime?> _pickDateTime(BuildContext context) {
  final now = DateTime.now();
  return showCupertinoDateTimePicker(
    context,
    initial: now.add(const Duration(minutes: 30)),
    min: now,
    max: now.add(const Duration(days: 30)),
  );
}

/// Bottom sheet where the seller picks the approximate ready time: quick
/// "in N minutes" options or an exact date and time. Null = skipped.
Future<DateTime?> showEtaSheet(BuildContext context) {
  final l = context.l10n;
  final options = <(String, int)>[
    (l.etaIn15, 15),
    (l.etaIn30, 30),
    (l.etaIn1h, 60),
    (l.etaIn2h, 120),
  ];
  return showModalBottomSheet<DateTime>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l.etaSheetTitle,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
          ),
          for (final (label, minutes) in options)
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(label),
              onTap: () => Navigator.pop(
                ctx,
                DateTime.now().add(Duration(minutes: minutes)),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.edit_calendar_outlined),
            title: Text(l.etaPick),
            onTap: () async {
              final t = await _pickDateTime(ctx);
              if (t != null && ctx.mounted) Navigator.pop(ctx, t);
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.etaSkip),
          ),
        ],
      ),
    ),
  );
}
