import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/di/injection_container.dart';
import '../../l10n/l10n.dart';
import '../../shared/theme/app_colors.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import '../notifications/notifications_cubit.dart';
import '../order/domain/entities/order_entity.dart';
import '../order/domain/usecases/order_usecases.dart';
import '../order/presentation/widgets/order_status_badge.dart';
import '../profile/presentation/widgets/payment_qr_button.dart';
import 'chat_service.dart';
import '../../shared/theme/theme_context.dart';

class _Unsent {
  final String id;
  final String text;
  final File? file;
  const _Unsent(this.id, this.text, {this.file});
}

/// Chat between the buyer and the seller of one order.
class ChatPage extends StatefulWidget {
  final String orderId;
  const ChatPage({super.key, required this.orderId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _service = sl<ChatService>();
  final List<_Unsent> _unsent = [];

  @override
  void initState() {
    super.initState();
    sl<NotificationsCubit>().markChatRead(widget.orderId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(
    String uid,
    String text, {
    String? existingId,
    File? file,
  }) async {
    final id = existingId ?? _service.newId(widget.orderId);
    if (file != null && !_unsent.any((u) => u.id == id)) {
      // Show the photo right away while it uploads.
      setState(() => _unsent.add(_Unsent(id, text, file: file)));
    }
    try {
      String? imageUrl;
      if (file != null) {
        imageUrl = await _service.uploadImage(
          orderId: widget.orderId,
          userId: uid,
          file: file,
        );
      }
      await _service.send(
        orderId: widget.orderId,
        messageId: id,
        senderId: uid,
        text: text,
        imageUrl: imageUrl,
      );
      if (mounted) setState(() => _unsent.removeWhere((u) => u.id == id));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (!_unsent.any((u) => u.id == id)) {
          _unsent.add(_Unsent(id, text, file: file));
        }
      });
    }
  }

  Future<void> _attach(String uid) async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.chatCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chatGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return;
    _send(uid, '', file: File(picked.path));
  }

  void _submit(String uid) {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > ChatService.maxLength) return;
    _controller.clear();
    setState(() {});
    _send(uid, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<AuthBloc>().state.user?.id;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder(
      stream: sl<WatchOrder>()(widget.orderId),
      builder: (context, orderSnap) {
        final order = orderSnap.data?.fold((_) => null, (o) => o);
        final isBuyer = order?.buyerId == uid;
        final other = order == null
            ? ''
            : (isBuyer ? order.sellerName : order.buyerName);
        final closed = order != null && !_chatOpen(order.status);
        final quick = isBuyer
            ? [l10n.quickComeIn10, l10n.quickWhereFind, l10n.quickIsReady]
            : [l10n.quickReadyWaiting];

        return Scaffold(
          appBar: AppBar(
            title: Text(other),
            actions: [
              if (isBuyer && order != null)
                IconButton(
                  tooltip: l10n.paymentQrPay,
                  icon: const Icon(Icons.qr_code_2_rounded),
                  onPressed: () => showSellerPaymentQr(context, order.sellerId),
                ),
            ],
            bottom: order == null
                ? null
                : PreferredSize(
                    preferredSize: const Size.fromHeight(44),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.batchTitle,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          OrderStatusBadge(status: order.status),
                        ],
                      ),
                    ),
                  ),
          ),
          body: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<ChatMessage>>(
                  stream: _service.watch(widget.orderId),
                  builder: (context, snap) {
                    final msgs = snap.data ?? const <ChatMessage>[];
                    final ids = msgs.map((m) => m.id).toSet();
                    final pending = _unsent.where((u) => !ids.contains(u.id));
                    if (msgs.isEmpty && pending.isEmpty) {
                      return Center(
                        child: Text(
                          l10n.chatEmpty,
                          style: TextStyle(color: context.cs.onSurfaceVariant),
                        ),
                      );
                    }
                    return ListView(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final u in pending.toList().reversed)
                          _Bubble(
                            text: u.text,
                            localFile: u.file,
                            mine: true,
                            failed: true,
                            onRetry: () => _send(
                              uid,
                              u.text,
                              existingId: u.id,
                              file: u.file,
                            ),
                          ),
                        for (final m in msgs)
                          _Bubble(
                            text: m.text,
                            imageUrl: m.imageUrl,
                            mine: m.senderId == uid,
                            time: m.createdAt,
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (closed)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.chatClosed,
                    style: TextStyle(color: context.cs.onSurfaceVariant),
                  ),
                )
              else
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      12,
                      4,
                      12,
                      8 + MediaQuery.of(context).viewInsets.bottom * 0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final q in quick)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                    label: Text(q),
                                    onPressed: () => _send(uid, q),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconButton(
                              tooltip: l10n.chatAttach,
                              onPressed: () => _attach(uid),
                              icon: const Icon(Icons.attach_file_rounded),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                minLines: 1,
                                maxLines: 4,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  hintText: l10n.chatMessageHint,
                                  errorText:
                                      _controller.text.length >
                                          ChatService.maxLength
                                      ? l10n.chatTooLong(
                                          _controller.text.length,
                                          ChatService.maxLength,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              tooltip: l10n.chatSend,
                              onPressed: () => _submit(uid),
                              icon: const Icon(Icons.send_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  bool _chatOpen(OrderStatus s) =>
      s == OrderStatus.pending ||
      s == OrderStatus.accepted ||
      s == OrderStatus.onTheWay ||
      s == OrderStatus.completed;
}

class _Bubble extends StatelessWidget {
  final String text;
  final String? imageUrl;
  final File? localFile;
  final bool mine;
  final bool failed;
  final DateTime? time;
  final VoidCallback? onRetry;
  const _Bubble({
    required this.text,
    this.imageUrl,
    this.localFile,
    required this.mine,
    this.failed = false,
    this.time,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine
              ? context.cs.primaryContainer
              : context.cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (imageUrl != null || localFile != null)
              Padding(
                padding: EdgeInsets.only(bottom: text.isEmpty ? 0 : 8),
                child: GestureDetector(
                  onTap: imageUrl == null
                      ? null
                      : () => _openPhoto(context, imageUrl!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: localFile != null
                        ? Image.file(localFile!, width: 220, fit: BoxFit.cover)
                        : CachedNetworkImage(
                            imageUrl: imageUrl!,
                            width: 220,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const SizedBox(
                              width: 220,
                              height: 160,
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: (_, _, _) => const SizedBox(
                              width: 220,
                              height: 120,
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                  ),
                ),
              ),
            if (text.isNotEmpty) Text(text),
            if (failed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.chatNotSent,
                    style: const TextStyle(color: AppColors.error),
                  ),
                  TextButton(onPressed: onRetry, child: Text(l10n.chatRetry)),
                ],
              )
            else if (time != null)
              Text(
                MaterialLocalizations.of(context).formatTimeOfDay(
                  TimeOfDay.fromDateTime(time!),
                  alwaysUse24HourFormat: true,
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: context.cs.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void _openPhoto(BuildContext context, String url) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: InteractiveViewer(
            maxScale: 5,
            child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
          ),
        ),
      ),
    ),
  );
}
