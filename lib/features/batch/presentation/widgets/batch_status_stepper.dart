import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/services/feed_refresh_signal.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/usecases/batch_usecases.dart';
import 'eta_sheet.dart';

/// The four steps a dish goes through, in order. The seller moves it through
/// the first three; the last one is also set automatically when it sells out.
const _stages = [
  BatchStatus.planned,
  BatchStatus.cooking,
  BatchStatus.available,
  BatchStatus.soldOut,
];

/// 0..3, or the step the dish is currently on.
int batchStageIndex(BatchEntity b) {
  if (b.isSoldOut) return 3;
  return switch (b.status) {
    BatchStatus.planned => 0,
    BatchStatus.cooking => 1,
    BatchStatus.available => 2,
    _ => 3,
  };
}

String _stageLabel(BuildContext context, int i) {
  final l = context.l10n;
  return [l.stageScheduled, l.stageCooking, l.stageReady, l.stageSoldOut][i];
}

/// Colour + icon of a dish stage (0 planned, 1 cooking, 2 ready, 3 sold out,
/// 4 paused). Shared by the chip and the feed status filter so every status
/// keeps its own colour everywhere.
(Color bg, Color fg, IconData icon) stageStyle(
  BuildContext context,
  int stage,
) {
  final pal = context.palette;
  return switch (stage) {
    0 => (pal.infoSoft, pal.infoText, Icons.schedule),
    1 => (pal.accentSoft, pal.onAccentSoft, Icons.soup_kitchen_outlined),
    2 => (pal.successSoft, pal.successText, Icons.check_circle_outline),
    3 => (pal.errorSoft, pal.errorText, Icons.block_rounded),
    _ => (pal.cancelledBg, pal.cancelledFg, Icons.pause_circle_outline),
  };
}

/// Buyer-facing progress bar: Запланировано → Готовится → Готово → Распродано.
class BatchStatusStepper extends StatelessWidget {
  const BatchStatusStepper({super.key, required this.batch});

  final BatchEntity batch;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final paused = batch.status == BatchStatus.paused;
    final current = paused ? -1 : batchStageIndex(batch);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _stages.length; i++)
                Expanded(
                  child: _Step(index: i, current: current),
                ),
            ],
          ),
          if (!paused && current < 2) _EtaLine(time: batch.availabilityTime),
          if (paused)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 8),
              child: Text(
                context.l10n.stagePaused,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.current});

  final int index;
  final int current;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final done = index < current;
    final isCurrent = index == current;
    final reached = index <= current;
    Widget line(bool active, bool visible) => Expanded(
      child: Container(
        height: 2,
        color: !visible
            ? Colors.transparent
            : active
            ? AppColors.success
            : cs.outlineVariant,
      ),
    );

    return Column(
      children: [
        SizedBox(
          height: 16,
          child: isCurrent
              ? Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: cs.onSurfaceVariant,
                )
              : null,
        ),
        SizedBox(
          height: 26,
          child: Row(
            children: [
              line(index <= current, index > 0),
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached ? AppColors.success : cs.surface,
                  border: reached
                      ? null
                      : Border.all(color: cs.outlineVariant, width: 1.5),
                ),
                child: done
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: reached ? Colors.white : cs.onSurfaceVariant,
                        ),
                      ),
              ),
              line(index < current, index < _stages.length - 1),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _stageLabel(context, index),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: reached ? cs.onSurface : cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Seller-only buttons that move the dish to the next / previous step.
class BatchStageControls extends StatefulWidget {
  const BatchStageControls({super.key, required this.batch});

  final BatchEntity batch;

  @override
  State<BatchStageControls> createState() => _BatchStageControlsState();
}

class _BatchStageControlsState extends State<BatchStageControls> {
  bool _busy = false;

  Future<void> _set(BatchStatus status) async {
    if (status == BatchStatus.available) {
      final l = context.l10n;
      final addPhoto = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.readyPhotoTitle),
          content: Text(l.readyPhotoBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.readyPhotoLater),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.readyPhotoAdd),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (addPhoto == true) {
        context.push('/batch/${widget.batch.id}/edit', extra: widget.batch);
        return;
      }
    }
    setState(() => _busy = true);
    final result = await sl<UpdateBatchStatus>()(
      batchId: widget.batch.id,
      status: status,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) => requestFeedRefresh(),
    );
    // Right after "started cooking" ask for the approximate ready time.
    if (status == BatchStatus.cooking && mounted) await _changeEta();
  }

  Future<void> _changeEta() async {
    final t = await showEtaSheet(context);
    if (t == null || !mounted) return;
    final result = await sl<UpdateBatch>()(
      widget.batch.withEdits(
        availabilityTime: t,
        pickupEnd: t.add(const Duration(hours: 2)),
      ),
    );
    if (!mounted) return;
    result.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) => requestFeedRefresh(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.batch;
    if (b.status == BatchStatus.paused) return const SizedBox.shrink();
    final l = context.l10n;
    final i = batchStageIndex(b);
    final nextLabels = [
      l.stageActionCooking,
      l.stageActionReady,
      l.stageActionSoldOut,
    ];
    final canGoBack = i > 0 && !(i == 3 && b.remainingQuantity <= 0);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (i < 3)
            FilledButton(
              onPressed: _busy ? null : () => _set(_stages[i + 1]),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(nextLabels[i]),
            ),
          if (i < 2)
            TextButton.icon(
              onPressed: _busy ? null : _changeEta,
              icon: const Icon(Icons.schedule),
              label: Text(l.etaChange),
            ),
          if (canGoBack)
            TextButton(
              onPressed: _busy ? null : () => _set(_stages[i - 1]),
              child: Text(l.stageBack(_stageLabel(context, i - 1))),
            ),
        ],
      ),
    );
  }
}

/// Small coloured chip with the dish's current stage (feed card, map card).
class BatchStageChip extends StatelessWidget {
  const BatchStageChip({super.key, required this.batch});

  final BatchEntity batch;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final paused = batch.status == BatchStatus.paused;
    final i = batchStageIndex(batch);
    var label = paused ? l.batchPaused : _stageLabel(context, i);
    if (!paused && i < 2) {
      label = '$label · ~${shortTime(context, batch.availabilityTime)}';
    }
    final (bg, fg, icon) = stageStyle(context, paused ? 4 : i);
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Примерно будет готово: 14:30" under the stepper (planned / cooking only).
class _EtaLine extends StatelessWidget {
  const _EtaLine({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final late = time.isBefore(DateTime.now());
    final text = late
        ? l.stageEtaLate(formatEtaTime(context, time))
        : l.stageEta(formatEtaTime(context, time));
    final color = late
        ? context.palette.errorText
        : context.cs.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 8, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
