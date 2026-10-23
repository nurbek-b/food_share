import '../../../batch/presentation/widgets/batch_status_stepper.dart';
import '../../../../core/utils/formatters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../batch/domain/usecases/batch_usecases.dart';
import '../bloc/profile_bloc.dart';
import '../../../../shared/theme/theme_context.dart';

class MyBatchesPage extends StatefulWidget {
  const MyBatchesPage({super.key});

  @override
  State<MyBatchesPage> createState() => _MyBatchesPageState();
}

class _MyBatchesPageState extends State<MyBatchesPage> {
  @override
  void initState() {
    super.initState();
    final sellerId = context.read<AuthBloc>().state.user?.id;
    if (sellerId != null) {
      context.read<ProfileBloc>().add(ProfileMyBatchesRequested(sellerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myBatches)),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage != null) {
            return ErrorView(message: state.errorMessage!);
          }
          if (state.myBatches.isEmpty) {
            return Center(child: Text(context.l10n.noPublishedBatches));
          }
          return ListView.separated(
            itemCount: state.myBatches.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) =>
                _MyBatchTile(batch: state.myBatches[i]),
          );
        },
      ),
    );
  }
}

class _MyBatchTile extends StatelessWidget {
  final BatchEntity batch;
  const _MyBatchTile({required this.batch});

  Future<void> _showMenu(BuildContext context) async {
    final l10n = context.l10n;
    final paused = batch.status == BatchStatus.paused;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.editBatch),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            if (batch.status != BatchStatus.soldOut)
              ListTile(
                leading: Icon(
                  paused ? Icons.play_arrow_outlined : Icons.pause_outlined,
                ),
                title: Text(paused ? l10n.resumeBatch : l10n.pauseBatch),
                subtitle: Text(
                  paused ? l10n.resumeBatchHint : l10n.pauseBatchHint,
                ),
                onTap: () => Navigator.pop(ctx, 'toggle'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'edit') {
      await context.push('/batch/${batch.id}/edit', extra: batch);
    } else {
      await sl<UpdateBatchStatus>()(
        batchId: batch.id,
        status: paused ? BatchStatus.available : BatchStatus.paused,
      );
    }
    if (!context.mounted) return;
    context.read<ProfileBloc>().add(ProfileMyBatchesRequested(batch.sellerId));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: batch.imageUrls.isEmpty
            ? Container(
                width: 48,
                height: 48,
                color: context.cs.surfaceContainerHighest,
              )
            : CachedNetworkImage(
                imageUrl: batch.imageUrls.first,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                memCacheWidth: 160,
              ),
      ),
      title: Text(batch.title),
      // The status chip can be wide ("Запланировано • ~13:15"). In `trailing`
      // it took most of the row and squeezed the title into a 1-word-wide
      // column, so it lives under the text instead.
      isThreeLine: true,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.batchInventoryPrice(
              batch.remainingQuantity,
              batch.totalQuantity,
              formatSom(batch.price),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(children: [BatchStageChip(batch: batch)]),
        ],
      ),
      trailing: IconButton(
        tooltip: context.l10n.manageBatch,
        icon: const Icon(Icons.more_vert),
        onPressed: () => _showMenu(context),
      ),
      onTap: () => context.push('/batch/${batch.id}'),
      onLongPress: () => _showMenu(context),
    );
  }
}
