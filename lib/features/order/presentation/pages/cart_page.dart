import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../map/presentation/pages/address_picker_page.dart';
import '../../domain/entities/order_entity.dart';
import '../bloc/order_bloc.dart';

/// Buyer picks a quantity, add-ons and pickup/delivery, then sends a request.
/// Payment is on pickup, so nothing is charged here. The seller then has
/// 10 minutes to answer. Totals are recomputed by the `createOrder` function.
class CartPage extends StatefulWidget {
  final BatchEntity batch;
  const CartPage({super.key, required this.batch});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int _quantity = 1;
  final Map<String, int> _addonCounts = {};
  bool _delivery = false;
  AddressPick? _address;
  bool _tried = false;

  BatchEntity get _batch => widget.batch;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthBloc>().state.user;
    if (u?.latitude != null &&
        u?.longitude != null &&
        (u?.address ?? '').isNotEmpty) {
      _address = AddressPick(
        latitude: u!.latitude!,
        longitude: u.longitude!,
        text: u.address!,
        saveToProfile: false,
      );
    }
  }

  double? get _distanceKm {
    final a = _address;
    if (a == null) return null;
    return GeoUtils.haversineMeters(
          lat1: _batch.latitude,
          lon1: _batch.longitude,
          lat2: a.latitude,
          lon2: a.longitude,
        ) /
        1000;
  }

  bool get _outOfRange {
    final d = _distanceKm;
    final r = _batch.deliveryRadiusKm;
    return _delivery && d != null && r != null && d > r;
  }

  int get _addonsTotal {
    var sum = 0;
    for (final a in _batch.addons) {
      sum += a.price * (_addonCounts[a.name] ?? 0);
    }
    return sum;
  }

  int get _fee => _delivery ? _batch.deliveryFee : 0;

  double get _total => _batch.price * _quantity + _addonsTotal + _fee;

  Future<void> _chooseAddress() async {
    final pick = await context.push<AddressPick>(
      '/pick-address',
      extra: _address,
    );
    if (pick == null || !mounted) return;
    setState(() => _address = pick);
  }

  void _submit() {
    final address = _address;
    setState(() => _tried = true);
    if (_delivery && (address == null || _outOfRange)) return;
    context.read<OrderBloc>().add(
      OrderRequested(
        batchId: _batch.id,
        quantity: _quantity,
        addons: [
          for (final a in _batch.addons)
            if ((_addonCounts[a.name] ?? 0) > 0)
              OrderAddon(
                name: a.name,
                price: a.price,
                count: _addonCounts[a.name]!,
              ),
        ],
        delivery: _delivery && address != null
            ? OrderDelivery(
                latitude: address.latitude,
                longitude: address.longitude,
                text: address.text,
              )
            : null,
      ),
    );
  }

  Widget _stepper({
    required int value,
    required VoidCallback? onMinus,
    required VoidCallback? onPlus,
    double size = 32,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          iconSize: size,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: onMinus,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: size > 28
                ? Theme.of(context).textTheme.headlineSmall
                : Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          iconSize: size,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onPlus,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final batch = _batch;
    final distance = _distanceKm;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkout)),
      body: BlocConsumer<OrderBloc, OrderState>(
        listenWhen: (p, c) => c.createdOrderId != null,
        // pushReplacement (not go): keeps the batch page / feed underneath so
        // the buyer can go back and keep browsing while the seller answers.
        listener: (context, state) =>
            context.pushReplacement('/order/${state.createdOrderId}'),
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      Text(
                        batch.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.priceEach(formatSom(batch.price)),
                        style: TextStyle(color: context.cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: _stepper(
                          value: _quantity,
                          onMinus: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                          onPlus: _quantity < batch.remainingQuantity
                              ? () => setState(() => _quantity++)
                              : null,
                        ),
                      ),
                      if (batch.addons.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.addonsTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        for (final a in batch.addons)
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.name),
                                    Text(
                                      '+${formatSom(a.price)}',
                                      style: TextStyle(
                                        color: context.cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _stepper(
                                size: 24,
                                value: _addonCounts[a.name] ?? 0,
                                onMinus: (_addonCounts[a.name] ?? 0) > 0
                                    ? () => setState(
                                        () => _addonCounts[a.name] =
                                            _addonCounts[a.name]! - 1,
                                      )
                                    : null,
                                onPlus: (_addonCounts[a.name] ?? 0) < 20
                                    ? () => setState(
                                        () => _addonCounts[a.name] =
                                            (_addonCounts[a.name] ?? 0) + 1,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                      ],
                      if (batch.deliveryAvailable &&
                          batch.deliveryRadiusKm != null) ...[
                        const SizedBox(height: 16),
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(
                              value: false,
                              icon: const Icon(Icons.directions_walk),
                              label: Text(l10n.fulfillmentPickup),
                            ),
                            ButtonSegment(
                              value: true,
                              icon: const Icon(Icons.delivery_dining_outlined),
                              label: Text(l10n.fulfillmentDelivery),
                            ),
                          ],
                          selected: {_delivery},
                          onSelectionChanged: (s) =>
                              setState(() => _delivery = s.first),
                        ),
                        if (_delivery) ...[
                          const SizedBox(height: 8),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.deliveryAddressLabel),
                            subtitle: Text(
                              _address?.text ??
                                  (_tried
                                      ? l10n.deliveryAddressRequired
                                      : l10n.deliveryAddressChoose),
                              style: _tried && _address == null
                                  ? TextStyle(color: context.palette.errorText)
                                  : null,
                            ),
                            trailing: const Icon(Icons.map_outlined),
                            onTap: _chooseAddress,
                          ),
                          if (distance != null)
                            Text(
                              _outOfRange
                                  ? l10n.deliveryOutOfRange(
                                      formatDistance(
                                        l10n,
                                        batch.deliveryRadiusKm! * 1000,
                                      ),
                                    )
                                  : l10n.deliveryDistance(
                                      formatDistance(l10n, distance * 1000),
                                    ),
                              style: TextStyle(
                                color: _outOfRange
                                    ? context.palette.errorText
                                    : context.cs.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ],
                      const SizedBox(height: 16),
                      if (_delivery)
                        Text(
                          _fee > 0
                              ? '${l10n.deliveryFeeLabel}: +${formatSom(_fee)}'
                              : '${l10n.deliveryFeeLabel}: ${l10n.deliveryFree}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.cs.onSurfaceVariant),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.total(formatSom(_total)),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.paymentOnPickup,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.orderFoodResponsibilityNote,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 18,
                          color: context.palette.errorText,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: TextStyle(color: context.palette.errorText),
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  l10n.requestHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: l10n.sendRequestToSeller,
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
