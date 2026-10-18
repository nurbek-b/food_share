import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/cached_avatar.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/usecases/batch_usecases.dart';
import 'comment_tile.dart';
import '../../../../shared/theme/theme_context.dart';

/// Instagram-style comments: a bottom sheet over the feed (no navigation to
/// the dish page) with the live list and a composer at the bottom.
Future<void> showCommentsSheet(BuildContext context, BatchEntity batch) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Root navigator: the sheet covers the whole screen, including the
    // floating bottom nav bar of the main shell.
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<AuthBloc>(),
      child: _CommentsSheet(batch: batch),
    ),
  );
}

class _CommentsSheet extends StatefulWidget {
  final BatchEntity batch;
  const _CommentsSheet({required this.batch});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _controller = TextEditingController();
  late final Stream<Either<Failure, List<CommentEntity>>> _stream =
      sl<WatchComments>()(widget.batch.id);
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final user = context.read<AuthBloc>().state.user;
    final text = _controller.text.trim();
    if (user == null || text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final result = await sl<AddComment>()(
      batchId: widget.batch.id,
      text: text,
      authorId: user.id,
      authorName: user.name ?? context.l10n.neighbour,
      authorPhotoUrl: user.photoUrl,
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _sending = false;
        _error = failure.message;
      }),
      (_) {
        _controller.clear();
        setState(() => _sending = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.watch<AuthBloc>().state.user;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => Container(
        decoration: BoxDecoration(
          color: context.cs.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                l10n.comments,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<Either<Failure, List<CommentEntity>>>(
                stream: _stream,
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return snap.data!.fold<Widget>(
                    (failure) => ErrorView(message: failure.message),
                    (comments) {
                      if (comments.isEmpty) {
                        return ListView(
                          controller: scroll,
                          children: [
                            SizedBox(
                              height: 260,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n.noCommentsYet,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.startConversation,
                                    style: TextStyle(
                                      color: context.cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return ListView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount: comments.length,
                        itemBuilder: (_, i) =>
                            CommentTile(comment: comments[i]),
                      );
                    },
                  );
                },
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: context.palette.errorText,
                    fontSize: 13,
                  ),
                ),
              ),
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: user == null
                    ? const SizedBox.shrink()
                    : Row(
                        children: [
                          CachedAvatar(imageUrl: user.photoUrl, radius: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              minLines: 1,
                              maxLines: 4,
                              textCapitalization: TextCapitalization.sentences,
                              onChanged: (_) => setState(() {}),
                              onSubmitted: (_) => _send(),
                              decoration: InputDecoration(
                                hintText: l10n.addComment,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: BorderSide(
                                    color: context.cs.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: BorderSide(
                                    color: context.cs.outlineVariant,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: BorderSide(
                                    color: context.cs.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _sending
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  onPressed: _controller.text.trim().isEmpty
                                      ? null
                                      : _send,
                                  icon: const Icon(Icons.send_rounded),
                                  color: context.cs.primary,
                                ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
