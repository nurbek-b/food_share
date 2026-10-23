import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/theme_context.dart';

/// Max radius a seller can offer, in km (30 000 m).
const double kMaxDeliveryRadiusKm = 30;

/// The seller types the radius in meters; it is stored in km.
double? parseDeliveryRadius(String s) {
  final m = int.tryParse(s.trim());
  return m == null ? null : m / 1000;
}

bool isDeliveryRadiusValid(String s) {
  final v = parseDeliveryRadius(s);
  return v != null && v >= 0.1 && v <= kMaxDeliveryRadiusKm;
}

/// Stored km -> meters text for the field and labels ("3000").
String formatDeliveryRadius(double? km) {
  if (km == null) return '';
  return (km * 1000).round().toString();
}

/// Empty = free delivery.
int parseDeliveryFee(String s) => int.tryParse(s.trim()) ?? 0;

bool isDeliveryFeeValid(String s) {
  if (s.trim().isEmpty) return true;
  final v = int.tryParse(s.trim());
  return v != null && v >= 0 && v <= 9999;
}

/// "With delivery" switch + radius (km) and fee fields, shared by the
/// create/edit forms.
class DeliverySection extends StatelessWidget {
  const DeliverySection({
    super.key,
    required this.enabled,
    required this.radiusController,
    required this.feeController,
    required this.showError,
    required this.onToggle,
    required this.onRadiusChanged,
  });

  final bool enabled;
  final TextEditingController radiusController;
  final TextEditingController feeController;
  final bool showError;
  final ValueChanged<bool> onToggle;
  final VoidCallback onRadiusChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.delivery_dining_outlined),
          title: Text(l10n.deliverySwitch),
          subtitle: Text(
            l10n.deliverySwitchHint,
            style: TextStyle(color: context.cs.onSurfaceVariant),
          ),
          value: enabled,
          onChanged: onToggle,
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: radiusController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    onChanged: (_) => onRadiusChanged(),
                    decoration: InputDecoration(
                      labelText: l10n.deliveryRadiusLabel,
                      suffixText: l10n.deliveryRadiusSuffix,
                      errorText:
                          showError &&
                              !isDeliveryRadiusValid(radiusController.text)
                          ? l10n.deliveryRadiusError
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: feeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    onChanged: (_) => onRadiusChanged(),
                    decoration: InputDecoration(
                      labelText: l10n.deliveryFeeLabel,
                      hintText: l10n.deliveryFree,
                      suffixText: 'сом',
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
