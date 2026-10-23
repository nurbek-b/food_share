import '../../../../shared/widgets/cupertino_date_time_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/feed_refresh_signal.dart';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../core/services/geohash_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../map/presentation/pages/address_picker_page.dart';
import '../../batch_quantity_service.dart';
import '../widgets/delivery_section.dart';
import '../widgets/dish_details_form.dart';
import '../widgets/dish_details_section.dart';
import '../widgets/dish_type_picker.dart';
import '../../domain/entities/batch_entity.dart';
import '../../domain/usecases/batch_usecases.dart';
import '../../../../shared/theme/theme_context.dart';

/// Edit title, description, price and ready time of a published dish.
/// Stock is Cloud-Function-only, so the portion count is not editable.
class EditBatchPage extends StatefulWidget {
  final BatchEntity batch;
  const EditBatchPage({super.key, required this.batch});

  @override
  State<EditBatchPage> createState() => _EditBatchPageState();
}

class _EditBatchPageState extends State<EditBatchPage> {
  late final _title = TextEditingController(text: widget.batch.title);
  late final _description = TextEditingController(
    text: widget.batch.description,
  );
  late final _price = TextEditingController(
    text: widget.batch.price.round().toString(),
  );
  late DateTime _time = widget.batch.availabilityTime;
  late String _category = normalizeDishType(widget.batch.category);
  final _picker = ImagePicker();
  late final List<String> _imageUrls = [...widget.batch.imageUrls];
  final List<File> _newImages = [];
  late final _quantity = TextEditingController(
    text: widget.batch.totalQuantity.toString(),
  );
  AddressPick? _newPickup;

  /// Portions already reserved or sold: the new total can't go below this.
  int get _locked => widget.batch.reservedQuantity + widget.batch.soldQuantity;
  int? get _qty => int.tryParse(_quantity.text.trim());
  bool get _qtyOk {
    final q = _qty;
    return q != null && q >= (_locked < 1 ? 1 : _locked) && q <= 500;
  }

  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (files.isEmpty || !mounted) return;
    setState(() => _newImages.addAll(files.map((f) => File(f.path))));
  }

  Future<void> _choosePickup() async {
    final pick = await context.push<AddressPick>(
      '/pick-address',
      extra: _newPickup,
    );
    if (pick == null || !mounted) return;
    setState(() => _newPickup = pick);
  }

  Widget _photoTile(Widget image, VoidCallback onRemove) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: image),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: const CircleAvatar(
                radius: 11,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoStrip() {
    final tiles = <Widget>[
      for (var i = 0; i < _imageUrls.length; i++)
        _photoTile(
          CachedNetworkImage(imageUrl: _imageUrls[i], fit: BoxFit.cover),
          () => setState(() => _imageUrls.removeAt(i)),
        ),
      for (var i = 0; i < _newImages.length; i++)
        _photoTile(
          Image.file(_newImages[i], fit: BoxFit.cover),
          () => setState(() => _newImages.removeAt(i)),
        ),
      InkWell(
        onTap: _pickImages,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            border: Border.all(color: context.cs.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.add_a_photo_outlined),
        ),
      ),
    ];
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tiles.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) => tiles[index],
      ),
    );
  }

  late bool _delivery = widget.batch.deliveryAvailable;
  late final _details = DishDetailsForm(initial: widget.batch);
  late final _fee = TextEditingController(
    text: widget.batch.deliveryFee > 0
        ? widget.batch.deliveryFee.toString()
        : '',
  );
  late final _radius = TextEditingController(
    text: formatDeliveryRadius(widget.batch.deliveryRadiusKm),
  );
  bool _tried = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _radius.dispose();
    _fee.dispose();
    _details.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showCupertinoDateTimePicker(
      context,
      initial: _time,
      min: DateTime.now().subtract(const Duration(days: 1)),
      max: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if ((_imageUrls.isEmpty && _newImages.isEmpty) ||
        !_qtyOk ||
        !_details.isValid ||
        (_delivery &&
            (!isDeliveryRadiusValid(_radius.text) ||
                !isDeliveryFeeValid(_fee.text))) ||
        Validators.dishTitle(_title.text) != null ||
        Validators.price(_price.text) != null ||
        Validators.optionalText(_description.text, maxLength: 500) != null) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    var urls = List<String>.of(_imageUrls);
    if (_newImages.isNotEmpty) {
      final up = await sl<UploadBatchImages>()(
        files: _newImages,
        sellerId: widget.batch.sellerId,
      );
      final uploaded = up.fold<List<String>?>((f) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = f.message;
          });
        }
        return null;
      }, (u) => u);
      if (uploaded == null) return;
      urls = [...urls, ...uploaded];
    }
    final newTotal = _qty!;
    if (newTotal != widget.batch.totalQuantity) {
      try {
        await BatchQuantityService.setTotal(widget.batch.id, newTotal);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _error = e.toString();
        });
        return;
      }
    }
    final pickup = _newPickup;
    final result = await sl<UpdateBatch>()(
      widget.batch.withEdits(
        imageUrls: urls,
        latitude: pickup?.latitude,
        longitude: pickup?.longitude,
        geohash: pickup == null
            ? null
            : GeohashService.encode(pickup.latitude, pickup.longitude),
        pickupPlace: pickup?.text,
        title: _title.text.trim(),
        category: _category,
        description: _description.text.trim(),
        price: double.parse(_price.text.trim()),
        availabilityTime: _time,
        pickupEnd: _time.add(const Duration(hours: 2)),
        ingredients: _details.ingredients.text.trim(),
        caloriesPer100g: _details.caloriesValue,
        portionGrams: _details.gramsValue,
        dietaryTags: _details.tags.toList(),
        allergens: _details.allergens.toList(),
        addons: _details.addonList,
        deliveryAvailable: _delivery,
        deliveryFee: _delivery ? parseDeliveryFee(_fee.text) : 0,
        deliveryRadiusKm: _delivery ? parseDeliveryRadius(_radius.text) : null,
      ),
    );
    // The dish is saved: remove the photos the seller took out from Storage
    // too (non-fatal if a file is already gone).
    if (result.isRight()) {
      final removed = widget.batch.imageUrls.where((u) => !urls.contains(u));
      for (final u in removed) {
        await sl<StorageService>().deleteImage(u);
      }
    }
    if (!mounted) return;
    result.fold(
      (f) => setState(() {
        _saving = false;
        _error = f.message;
      }),
      (_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.batchSaved)));
        requestFeedRefresh();
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editBatchTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _photoStrip(),
          if (_tried && _imageUrls.isEmpty && _newImages.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.editPhotoRequired,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          const SizedBox(height: 12),
          DishTypePicker(
            selected: _category,
            onChanged: (c) => setState(() => _category = c),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.title,
              errorText: _tried && Validators.dishTitle(_title.text) != null
                  ? l10n.titleLengthError
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(labelText: l10n.description),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.price,
              suffixText: 'сом',
              errorText: _tried && Validators.price(_price.text) != null
                  ? l10n.priceInvalidError
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.editQuantityLabel,
              helperText: _locked > 0
                  ? l10n.editQuantityHint('$_locked')
                  : null,
              errorText: _tried && !_qtyOk
                  ? l10n.editQuantityError('${_locked < 1 ? 1 : _locked}')
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          const PackagingNotice(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.availableFrom),
            subtitle: Text(
              '${loc.formatMediumDate(_time)} · '
              '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(_time), alwaysUse24HourFormat: true)}',
            ),
            trailing: const Icon(Icons.schedule),
            onTap: _pickTime,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.pickupAddressSection),
            subtitle: Text(_newPickup?.text ?? l10n.editPickupUnchanged),
            trailing: const Icon(Icons.map_outlined),
            onTap: _choosePickup,
          ),
          DishDetailsSection(
            form: _details,
            showError: _tried,
            onChanged: () => setState(() {}),
          ),
          DeliverySection(
            enabled: _delivery,
            radiusController: _radius,
            feeController: _fee,
            showError: _tried,
            onToggle: (v) => setState(() => _delivery = v),
            onRadiusChanged: () => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.editBatchNote,
            style: TextStyle(color: context.cs.onSurfaceVariant),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: l10n.saveChanges,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
