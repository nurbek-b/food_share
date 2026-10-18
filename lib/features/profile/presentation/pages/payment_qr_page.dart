import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Seller uploads a payment QR (bank / wallet app); buyers see it on their
/// order and in the order chat.
class PaymentQrPage extends StatefulWidget {
  const PaymentQrPage({super.key});

  @override
  State<PaymentQrPage> createState() => _PaymentQrPageState();
}

class _PaymentQrPageState extends State<PaymentQrPage> {
  bool _uploading = false;

  Future<void> _pick() async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 90,
    );
    if (picked == null || !mounted) return;
    setState(() => _uploading = true);
    final result = await sl<UpdateProfileImage>()(
      file: File(picked.path),
      userId: user.id,
      isCover: false,
      isPaymentQr: true,
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    result.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) => context.read<AuthBloc>().add(const AuthUserRefreshed()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final url = context.watch<AuthBloc>().state.user?.paymentQrUrl;
    final has = url != null && url.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentQrTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.paymentQrSellerHint,
            style: TextStyle(color: context.cs.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Container(
            height: 320,
            decoration: BoxDecoration(
              color: context.cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: _uploading
                ? const Center(child: CircularProgressIndicator())
                : has
                ? CachedNetworkImage(imageUrl: url, fit: BoxFit.contain)
                : Center(
                    child: Icon(
                      Icons.qr_code_2_rounded,
                      size: 96,
                      color: context.cs.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _uploading ? null : _pick,
            icon: const Icon(Icons.upload_rounded),
            label: Text(has ? l10n.paymentQrReplace : l10n.paymentQrUpload),
          ),
        ],
      ),
    );
  }
}
