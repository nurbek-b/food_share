import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../map/presentation/pages/address_picker_page.dart';
import '../bloc/seller_profile_bloc.dart';
import '../../../../shared/theme/theme_context.dart';

/// Lets the signed-in user edit their own contact info (name/phone/email/
/// address/bio) and manage their kitchen-photo gallery. Buyers see this
/// same form too — a phone/address isn't seller-exclusive, it's just more
/// useful once they start publishing batches.
class EditSellerProfilePage extends StatefulWidget {
  const EditSellerProfilePage({super.key});

  @override
  State<EditSellerProfilePage> createState() => _EditSellerProfilePageState();
}

class _EditSellerProfilePageState extends State<EditSellerProfilePage> {
  final _picker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    if (user != null) {
      context.read<SellerProfileBloc>().add(SellerProfileLoaded(user));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickAddress() async {
    final user = context.read<AuthBloc>().state.user;
    final pick = await context.push<AddressPick>(
      '/pick-address',
      extra: user?.latitude == null || user?.longitude == null
          ? null
          : AddressPick(
              latitude: user!.latitude!,
              longitude: user.longitude!,
              text: user.address ?? '',
              saveToProfile: true,
            ),
    );
    // Saved only with the user's explicit consent (checkbox in the picker).
    if (pick == null || !pick.saveToProfile || !mounted) return;
    _addressController.text = pick.text;
    context.read<SellerProfileBloc>().add(
      SellerProfileFieldChanged(
        address: pick.text,
        latitude: pick.latitude,
        longitude: pick.longitude,
      ),
    );
  }

  Future<void> _addPhotos() async {
    final files = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (files.isEmpty || !mounted) return;
    context.read<SellerProfileBloc>().add(
      SellerProfilePhotosPicked(files.map((f) => File(f.path)).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editProfile)),
      body: BlocConsumer<SellerProfileBloc, SellerProfileState>(
        listenWhen: (p, c) => c.saved && !p.saved,
        listener: (context, state) {
          // Auth-state stream doesn't re-fire on Firestore doc writes, so
          // the rest of the app (avatar, name shown elsewhere) needs an
          // explicit refresh to pick up the edit.
          context.read<AuthBloc>().add(const AuthUserRefreshed());
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.profileUpdated)));
          Navigator.of(context).maybePop();
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.kitchenPhotos,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.kitchenPhotosHint,
                  style: TextStyle(color: context.cs.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                _KitchenPhotoGrid(
                  photoUrls: state.kitchenPhotoUrls,
                  isUploading: state.isUploadingPhoto,
                  onAdd: _addPhotos,
                  onRemove: (url) => context.read<SellerProfileBloc>().add(
                    SellerProfilePhotoRemoved(url),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: context.l10n.name),
                  onChanged: (v) => context.read<SellerProfileBloc>().add(
                    SellerProfileFieldChanged(name: v),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  readOnly: true, // login identity, set automatically
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.l10n.phoneNumber,
                    suffixIcon: const Icon(Icons.lock_outline, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: context.l10n.email),
                  onChanged: (v) => context.read<SellerProfileBloc>().add(
                    SellerProfileFieldChanged(email: v),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _addressController,
                  readOnly: true,
                  onTap: _pickAddress,
                  decoration: InputDecoration(
                    labelText: context.l10n.address,
                    hintText: context.l10n.chooseOnMap,
                    suffixIcon: const Icon(Icons.map_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bioController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: context.l10n.bio,
                    hintText: context.l10n.bioHint,
                  ),
                  onChanged: (v) => context.read<SellerProfileBloc>().add(
                    SellerProfileFieldChanged(bio: v),
                  ),
                ),
                const SizedBox(height: 24),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      state.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                AppPrimaryButton(
                  label: context.l10n.saveChanges,
                  isLoading: state.isSaving,
                  onPressed: () => context.read<SellerProfileBloc>().add(
                    const SellerProfileSaved(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _KitchenPhotoGrid extends StatelessWidget {
  final List<String> photoUrls;
  final bool isUploading;
  final VoidCallback onAdd;
  final void Function(String url) onRemove;

  const _KitchenPhotoGrid({
    required this.photoUrls,
    required this.isUploading,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...photoUrls.map(
            (url) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      url,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => onRemove(url),
                      child: const CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: isUploading ? null : onAdd,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: isUploading
                  ? const Center(child: CircularProgressIndicator())
                  : const Icon(Icons.add_a_photo_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
