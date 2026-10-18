import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/app_primary_button.dart';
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
  bool _tried = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (t == null) return;
    setState(
      () => _time = DateTime(date.year, date.month, date.day, t.hour, t.minute),
    );
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (Validators.dishTitle(_title.text) != null ||
        Validators.price(_price.text) != null ||
        Validators.optionalText(_description.text, maxLength: 500) != null) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await sl<UpdateBatch>()(
      widget.batch.withEdits(
        title: _title.text.trim(),
        description: _description.text.trim(),
        price: double.parse(_price.text.trim()),
        availabilityTime: _time,
      ),
    );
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
