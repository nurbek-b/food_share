import 'package:flutter/material.dart';

import '../../core/di/injection_container.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'safety_service.dart';

/// Bottom sheet to report a user or a dish. No reason is preselected.
Future<void> showReportSheet(
  BuildContext context, {
  required String reporterId,
  required String targetType,
  required String targetId,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReportSheet(
      reporterId: reporterId,
      targetType: targetType,
      targetId: targetId,
    ),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.reportSent)));
  }
}

class _ReportSheet extends StatefulWidget {
  final String reporterId;
  final String targetType;
  final String targetId;
  const _ReportSheet({
    required this.reporterId,
    required this.targetType,
    required this.targetId,
  });

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason? _reason;
  final _comment = TextEditingController();
  bool _sending = false;
  bool _submitted = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  String _label(BuildContext c, ReportReason r) => switch (r) {
    ReportReason.spam => c.l10n.reportSpam,
    ReportReason.unsafeFood => c.l10n.reportUnsafeFood,
    ReportReason.rudeBehavior => c.l10n.reportRude,
    ReportReason.fakeListing => c.l10n.reportFake,
    ReportReason.other => c.l10n.reportOther,
  };

  Future<void> _send() async {
    setState(() => _submitted = true);
    if (_reason == null) return;
    setState(() => _sending = true);
    try {
      await sl<SafetyService>().report(
        reporterId: widget.reporterId,
        targetType: widget.targetType,
        targetId: widget.targetId,
        reason: _reason!,
        comment: _comment.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reportFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reportTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (v) => setState(() => _reason = v),
              child: Column(
                children: [
                  for (final r in ReportReason.values)
                    RadioListTile<ReportReason>(
                      contentPadding: EdgeInsets.zero,
                      value: r,
                      title: Text(_label(context, r)),
                    ),
                ],
              ),
            ),
            if (_submitted && _reason == null)
              Text(
                l10n.reportPickReason,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            TextField(
              controller: _comment,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(hintText: l10n.reportCommentHint),
            ),
            const SizedBox(height: 8),
            AppPrimaryButton(
              label: l10n.reportSend,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
