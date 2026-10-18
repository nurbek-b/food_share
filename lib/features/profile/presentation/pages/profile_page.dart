import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/cached_avatar.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../shared/theme/theme_context.dart';

/// "Profile" tab: cover photo with an overlapping avatar, name, bio, a
/// prominent "add dish" button and glass menu cards. Tapping the cover or the
/// avatar badge picks a new image, uploads it and refreshes [AuthBloc].
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _coverHeight = 210.0;
  static const _avatarRadius = 48.0;

  bool _uploadingCover = false;
  bool _uploadingAvatar = false;

  Future<void> _pick({required bool isCover}) async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.photoCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.photoGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: isCover ? 1600 : 800,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => isCover ? _uploadingCover = true : _uploadingAvatar = true);
    final result = await sl<UpdateProfileImage>()(
      file: File(picked.path),
      userId: user.id,
      isCover: isCover,
    );
    if (!mounted) return;
    setState(
      () => isCover ? _uploadingCover = false : _uploadingAvatar = false,
    );
    result.fold(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => context.read<AuthBloc>().add(const AuthUserRefreshed()),
    );
  }

  void _addDish() => context.push('/create-batch');

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.profile)),
        body: Center(child: Text(context.l10n.signInForProfile)),
      );
    }
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final bio = user.bio?.trim() ?? '';

    return Scaffold(
      backgroundColor: context.cs.surface,
      body: Stack(
        children: [
          const Positioned.fill(child: _GlassBackdrop()),
          ListView(
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              // ---- cover + avatar ----
              Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    onTap: _uploadingCover ? null : () => _pick(isCover: true),
                    child: SizedBox(
                      height: _coverHeight + top,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (user.coverUrl != null &&
                              user.coverUrl!.isNotEmpty)
                            CachedNetworkImage(
                              imageUrl: user.coverUrl!,
                              fit: BoxFit.cover,
                            )
                          else
                            DecoratedBox(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                ),
                              ),
                              child: Align(
                                alignment: const Alignment(0, 0.15),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: Colors.white70,
                                      size: 34,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.addCover,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      l10n.coverHint,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (_uploadingCover)
                            const ColoredBox(
                              color: Color(0x66000000),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: top + 8,
                    right: 12,
                    child: Row(
                      children: [
                        if (user.coverUrl != null && user.coverUrl!.isNotEmpty)
                          Tooltip(
                            message: l10n.changeCover,
                            child: GlassButton(
                              onPressed: () => _pick(isCover: true),
                              padding: EdgeInsets.zero,
                              height: 40,
                              radius: 14,
                              child: const SizedBox(
                                width: 40,
                                child: Icon(
                                  Icons.photo_camera_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        GlassButton(
                          onPressed: () => context.push('/settings'),
                          padding: EdgeInsets.zero,
                          height: 40,
                          radius: 14,
                          child: const SizedBox(
                            width: 40,
                            child: Icon(Icons.settings_outlined, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -_avatarRadius,
                    child: Center(
                      child: GestureDetector(
                        onTap: _uploadingAvatar
                            ? null
                            : () => _pick(isCover: false),
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: context.cs.surface,
                                shape: BoxShape.circle,
                              ),
                              child: _uploadingAvatar
                                  ? const SizedBox(
                                      width: _avatarRadius * 2,
                                      height: _avatarRadius * 2,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : CachedAvatar(
                                      imageUrl: user.photoUrl,
                                      radius: _avatarRadius,
                                    ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 4,
                              child: GestureDetector(
                                onTap: _uploadingAvatar
                                    ? null
                                    : () => _pick(isCover: false),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.photo_camera,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: _avatarRadius + 12),

              // ---- identity ----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      user.name ?? l10n.you,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (user.phoneNumber != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          user.phoneNumber!,
                          style: TextStyle(color: context.cs.onSurfaceVariant),
                        ),
                      ),
                    const SizedBox(height: 12),
                    GlassButton(
                      onPressed: () => context.push('/profile/edit'),
                      height: 36,
                      radius: 14,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.edit_outlined, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            l10n.editShort,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    if (user.isSellerMode || bio.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: GlassSurface(
                          radius: 20,
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            bio.isEmpty ? l10n.bioPlaceholder : bio,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              height: 1.35,
                              color: bio.isEmpty
                                  ? context.palette.textDisabled
                                  : context.cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---- prominent add-dish button (seller mode only) ----
              if (user.isSellerMode) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GlassButton.primary(
                    onPressed: _addDish,
                    height: 56,
                    radius: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_circle_outline,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.addDish,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ---- menu ----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (!user.isSellerMode)
                      _MenuCard(
                        children: [
                          SwitchListTile(
                            title: Text(l10n.sellerMode),
                            subtitle: Text(l10n.sellerModeSubtitle),
                            value: user.isSellerMode,
                            onChanged: (value) => context.read<AuthBloc>().add(
                              AuthSellerModeToggled(value),
                            ),
                          ),
                        ],
                      ),
                    if (user.isSellerMode)
                      _MenuCard(
                        children: [
                          _tile(
                            Icons.receipt_long_outlined,
                            l10n.salesTitle,
                            '/sales',
                          ),
                          _tile(
                            Icons.restaurant_menu,
                            l10n.myBatches,
                            '/my-batches',
                          ),
                          _tile(
                            Icons.qr_code_2_rounded,
                            l10n.paymentQrTitle,
                            '/payment-qr',
                          ),
                          SwitchListTile(
                            title: Text(l10n.sellerMode),
                            subtitle: Text(l10n.sellerModeSubtitle),
                            value: user.isSellerMode,
                            onChanged: (value) => context.read<AuthBloc>().add(
                              AuthSellerModeToggled(value),
                            ),
                          ),
                        ],
                      ),
                    _MenuCard(
                      children: [
                        _tile(
                          Icons.receipt_long_outlined,
                          l10n.orderHistory,
                          '/orders',
                        ),
                        _tile(
                          Icons.chat_bubble_outline,
                          l10n.chatsTitle,
                          '/chats',
                        ),
                        _tile(
                          Icons.favorite_border,
                          l10n.favoriteSellers,
                          '/favorites',
                        ),
                        if (user.isSellerMode)
                          _tile(
                            Icons.storefront_outlined,
                            l10n.viewPublicProfile,
                            '/seller/${user.id}',
                          ),
                      ],
                    ),
                    _MenuCard(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.logout,
                            color: AppColors.error,
                          ),
                          title: Text(
                            l10n.signOut,
                            style: const TextStyle(color: AppColors.error),
                          ),
                          onTap: () => _confirmSignOut(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, String route) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.push(route),
  );

  void _confirmSignOut(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.signOutQuestion),
        content: Text(context.l10n.signOutDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
            child: Text(context.l10n.signOut),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<Widget> children;
  const _MenuCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(const Divider(height: 1, indent: 56));
      items.add(children[i]);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        width: double.infinity,
        child: GlassSurface(
          radius: 22,
          child: Material(
            type: MaterialType.transparency,
            child: Column(children: items),
          ),
        ),
      ),
    );
  }
}

/// Soft colour blobs behind the page so the glass surfaces have something
/// to blur.
class _GlassBackdrop extends StatelessWidget {
  const _GlassBackdrop();

  @override
  Widget build(BuildContext context) {
    Widget blob(Color c, double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)]),
      ),
    );
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 260,
            left: -120,
            child: blob(AppColors.secondary.withValues(alpha: 0.30), 360),
          ),
          Positioned(
            top: 560,
            right: -140,
            child: blob(AppColors.accent.withValues(alpha: 0.28), 380),
          ),
          Positioned(
            top: 900,
            left: -100,
            child: blob(AppColors.primary.withValues(alpha: 0.22), 340),
          ),
        ],
      ),
    );
  }
}
