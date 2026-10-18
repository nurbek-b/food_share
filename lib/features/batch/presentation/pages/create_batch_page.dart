import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;

import '../../../../core/di/injection_container.dart';
import '../../../../core/services/geohash_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../map/presentation/pages/address_picker_page.dart';
import '../bloc/create_batch_bloc.dart';
import '../../../../shared/theme/theme_context.dart';

/// Seller-facing "publish a batch" form: title, description, photos,
/// optional short videos (any number), price, total quantity,
/// cooking/availability time, auto-detected location. On submit, media
/// uploads first (images, then videos if attached), then the batch doc is
/// written with `remainingQuantity = totalQuantity`.
class CreateBatchPage extends StatefulWidget {
  const CreateBatchPage({super.key});

  @override
  State<CreateBatchPage> createState() => _CreateBatchPageState();
}

class _CreateBatchPageState extends State<CreateBatchPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _picker = ImagePicker();
  DateTime _availabilityTime = DateTime.now().add(const Duration(hours: 1));
  AddressPick? _pickup;
  bool _pickupMissing = false;
  bool _tried = false;

  String? _err(ValidationError? e) => e == null
      ? null
      : switch (e) {
          ValidationError.titleLength => context.l10n.titleLengthError,
          ValidationError.priceInvalid => context.l10n.priceInvalidError,
          ValidationError.portionsInvalid => context.l10n.portionsInvalidError,
          _ => context.l10n.tooLongError,
        };

  @override
  void initState() {
    super.initState();
    // Start from the address saved in the profile, if the user has one.
    final u = context.read<AuthBloc>().state.user;
    if (u?.latitude != null &&
        u?.longitude != null &&
        (u?.address ?? '').isNotEmpty) {
      _pickup = AddressPick(
        latitude: u!.latitude!,
        longitude: u.longitude!,
        text: u.address!,
        saveToProfile: false,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty) return;
    if (!mounted) return;
    context.read<CreateBatchBloc>().add(
      CreateBatchImagesPicked(files.map((f) => File(f.path)).toList()),
    );
  }

  Future<void> _pickVideo(ImageSource source) async {
    // Keep clips short — this is a feed card accent, not a full recipe
    // video, and short clips upload faster over a seller's mobile connection.
    final file = await _picker.pickVideo(
      source: source,
      maxDuration: const Duration(seconds: 60),
    );
    if (file == null) return;

    File? thumbnail;
    try {
      final thumbPath = await vt.VideoThumbnail.thumbnailFile(
        video: file.path,
        imageFormat: vt.ImageFormat.JPEG,
        quality: 75,
      );
      if (thumbPath != null) thumbnail = File(thumbPath);
    } catch (_) {
      // Thumbnail generation is best-effort only — the upload still works
      // without a local preview image.
    }

    if (!mounted) return;
    context.read<CreateBatchBloc>().add(
      CreateBatchVideoPicked(video: File(file.path), thumbnail: thumbnail),
    );
  }

  void _showVideoSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: Text(context.l10n.filmNewVideo),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickVideo(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: Text(context.l10n.chooseFromLibrary),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickVideo(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvailabilityTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _availabilityTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_availabilityTime),
    );
    if (time == null) return;
    setState(() {
      _availabilityTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
    if (!mounted) return;
    context.read<CreateBatchBloc>().add(
      CreateBatchFieldChanged(availabilityTime: _availabilityTime),
    );
  }

  Future<void> _choosePickup() async {
    final pick = await context.push<AddressPick>(
      '/pick-address',
      extra: _pickup,
    );
    if (pick == null || !mounted) return;
    setState(() {
      _pickup = pick;
      _pickupMissing = false;
    });
    if (pick.saveToProfile) {
      final user = context.read<AuthBloc>().state.user;
      if (user != null) {
        await sl<UpdateSellerProfile>()(
          userId: user.id,
          address: pick.text,
          latitude: pick.latitude,
          longitude: pick.longitude,
        );
        if (mounted) context.read<AuthBloc>().add(const AuthUserRefreshed());
      }
    }
  }

  Future<void> _submit() async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;

    final invalid =
        Validators.dishTitle(_titleController.text) != null ||
        Validators.price(_priceController.text) != null ||
        Validators.portions(_quantityController.text) != null ||
        Validators.optionalText(_descriptionController.text, maxLength: 500) !=
            null;
    final pickup = _pickup;
    setState(() {
      _tried = true;
      _pickupMissing = pickup == null;
    });
    if (invalid || pickup == null) return;

    if (!mounted) return;
    context.read<CreateBatchBloc>().add(
      CreateBatchSubmitted(
        sellerId: user.id,
        sellerName: user.name ?? context.l10n.neighbour,
        sellerPhotoUrl: user.photoUrl,
        latitude: pickup.latitude,
        longitude: pickup.longitude,
        geohash: GeohashService.encode(pickup.latitude, pickup.longitude),
        pickupPlace: pickup.text,
        buildingId: user.buildingId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newBatch)),
      body: BlocConsumer<CreateBatchBloc, CreateBatchState>(
        listenWhen: (p, c) =>
            c.createdBatchId != null && p.createdBatchId == null,
        listener: (context, state) =>
            context.pushReplacement('/batch/${state.createdBatchId}'),
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ImagePickerGrid(
                  images: state.images,
                  onAdd: _pickImages,
                  onRemove: (i) => context.read<CreateBatchBloc>().add(
                    CreateBatchImageRemoved(i),
                  ),
                ),
                const SizedBox(height: 12),
                _VideoPickerGrid(
                  videos: state.videos,
                  thumbnails: state.videoThumbnails,
                  uploadProgress: state.isSubmitting
                      ? state.videoUploadProgress
                      : null,
                  onAdd: _showVideoSourceSheet,
                  onRemove: (i) => context.read<CreateBatchBloc>().add(
                    CreateBatchVideoRemoved(i),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _titleController,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: context.l10n.title,
                    errorText: _tried
                        ? _err(Validators.dishTitle(_titleController.text))
                        : null,
                  ),
                  onChanged: (v) => context.read<CreateBatchBloc>().add(
                    CreateBatchFieldChanged(title: v),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(
                    labelText: context.l10n.description,
                  ),
                  onChanged: (v) => context.read<CreateBatchBloc>().add(
                    CreateBatchFieldChanged(description: v),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.price,
                          suffixText: 'сом',
                          errorText: _tried
                              ? _err(Validators.price(_priceController.text))
                              : null,
                        ),
                        onChanged: (v) => context.read<CreateBatchBloc>().add(
                          CreateBatchFieldChanged(price: double.tryParse(v)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.totalQuantity,
                          errorText: _tried
                              ? _err(
                                  Validators.portions(_quantityController.text),
                                )
                              : null,
                        ),
                        onChanged: (v) => context.read<CreateBatchBloc>().add(
                          CreateBatchFieldChanged(
                            totalQuantity: int.tryParse(v),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.availableFrom),
                  subtitle: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(_availabilityTime)} · '
                    '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(_availabilityTime))}',
                  ),
                  trailing: const Icon(Icons.schedule),
                  onTap: _pickAvailabilityTime,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.pickupAddressSection),
                  subtitle: Text(
                    _pickup?.text ??
                        (_pickupMissing
                            ? context.l10n.addressRequired
                            : context.l10n.chooseOnMap),
                    style: _pickupMissing
                        ? const TextStyle(color: AppColors.error)
                        : null,
                  ),
                  trailing: const Icon(Icons.map_outlined),
                  onTap: _choosePickup,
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
                  label: context.l10n.publishBatch,
                  isLoading: state.isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ImagePickerGrid extends StatelessWidget {
  final List<File> images;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  const _ImagePickerGrid({
    required this.images,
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
          ...images.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      e.value,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => onRemove(e.key),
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
            onTap: onAdd,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_a_photo_outlined),
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional, multiple video attachments — mirrors [_ImagePickerGrid] but
/// each tile shows a play-icon preview, and while submitting the whole
/// grid overlays a single aggregate upload progress (video files are much
/// larger than a photo, so per-file progress isn't worth the complexity).
class _VideoPickerGrid extends StatelessWidget {
  final List<File> videos;
  final List<File?> thumbnails;

  /// Non-null only while actively uploading (0.0–1.0); null otherwise.
  final double? uploadProgress;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  const _VideoPickerGrid({
    required this.videos,
    required this.thumbnails,
    required this.uploadProgress,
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
          ...videos.asMap().entries.map((e) {
            final thumbnail = thumbnails.length > e.key
                ? thumbnails[e.key]
                : null;
            final isUploading = uploadProgress != null;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: thumbnail != null
                          ? Image.file(thumbnail, fit: BoxFit.cover, width: 100)
                          : Container(color: context.cs.surfaceContainerHigh),
                    ),
                  ),
                  if (!isUploading)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 18,
                      ),
                    )
                  else
                    CircularProgressIndicator(
                      value: uploadProgress,
                      color: Colors.white,
                    ),
                  if (!isUploading)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => onRemove(e.key),
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.videocam_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
