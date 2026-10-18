import '../../../../core/utils/formatters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/freshness_badge.dart';
import '../../../../core/utils/freshness_calculator.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../order/presentation/widgets/order_banners.dart';
import '../../../safety/blocked_cubit.dart';
import '../bloc/map_bloc.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../../../core/config/map_styles.dart';

/// Map view of nearby batches (Airbnb-style "see it on a map"). Tapping a
/// pin shows a small preview card at the bottom; tapping the card opens the
/// full batch detail page.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _controller;

  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const MapStarted());
  }

  @override
  void dispose() {
    _controller = null;
    super.dispose();
  }

  /// The GoogleMap widget is replaced by a spinner/error view while loading,
  /// which disposes its controller. Moving the camera of a disposed controller
  /// throws, so drop stale controllers and guard the call.
  Future<void> _moveCamera(double lat, double lng) async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15),
      );
    } on StateError {
      _controller = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.nearby)),
      body: BlocConsumer<MapBloc, MapState>(
        listenWhen: (p, c) => p.userLat != c.userLat && c.userLat != null,
        listener: (context, state) {
          if (state.userLat != null && state.userLng != null) {
            _moveCamera(state.userLat!, state.userLng!);
          }
        },
        builder: (context, state) {
          if (state.isLoading &&
              state.batches.isEmpty &&
              state.userLat == null) {
            _controller = null; // GoogleMap is not in the tree
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage != null && state.batches.isEmpty) {
            _controller = null;
            return ErrorView(
              message: state.errorMessage!,
              onRetry: () => context.read<MapBloc>().add(const MapStarted()),
            );
          }

          final initialLat = state.userLat ?? 0;
          final initialLng = state.userLng ?? 0;

          final blocked = context.watch<BlockedCubit>().ids;
          // Unavailable dishes (sold out / paused) stay on the map, violet.
          final markers = state.batches
              .where((b) => !blocked.contains(b.sellerId))
              .map((batch) {
                return Marker(
                  markerId: MarkerId(batch.id),
                  position: LatLng(batch.latitude, batch.longitude),
                  icon: batch.isOrderable
                      ? BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueOrange,
                        )
                      : BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueViolet,
                        ),
                  onTap: () =>
                      context.read<MapBloc>().add(MapPinSelected(batch.id)),
                );
              })
              .toSet();

          return Stack(
            children: [
              GoogleMap(
                style: context.isDark ? darkMapStyle : null,
                initialCameraPosition: CameraPosition(
                  target: LatLng(initialLat, initialLng),
                  zoom: 14,
                ),
                onMapCreated: (controller) => _controller = controller,
                markers: markers,
                // Keeps the built-in location button below the order banner.
                padding: const EdgeInsets.only(top: 72),
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                onTap: (_) =>
                    context.read<MapBloc>().add(const MapSelectionCleared()),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: const OrderBanners(),
              ),
              if (state.selectedBatch != null)
                Positioned(
                  left: 16,
                  right: 16,
                  // Sit above the floating glass nav bar.
                  bottom: MediaQuery.paddingOf(context).bottom + 16,
                  child: _BatchPreviewCard(
                    batch: state.selectedBatch!,
                    onTap: () =>
                        context.push('/batch/${state.selectedBatch!.id}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BatchPreviewCard extends StatelessWidget {
  final BatchEntity batch;
  final VoidCallback onTap;

  const _BatchPreviewCard({required this.batch, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final freshness = FreshnessCalculator.compute(
      cookedAt: batch.cookedAt,
      remainingQuantity: batch.remainingQuantity,
    );
    final unavailable = batchUnavailableReason(context.l10n, batch);

    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: batch.imageUrls.isEmpty
                    ? Container(
                        width: 56,
                        height: 56,
                        color: context.cs.surfaceContainerHighest,
                      )
                    : CachedNetworkImage(
                        imageUrl: batch.imageUrls.first,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      batch.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      batch.sellerName,
                      style: TextStyle(
                        color: context.cs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (unavailable == null)
                      FreshnessBadge(status: freshness)
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${context.l10n.batchUnavailable} · $unavailable',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                formatSom(batch.price),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
