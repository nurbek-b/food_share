import 'dart:math' as math;

import '../../../../core/utils/formatters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../shared/widgets/error_view.dart';
import '../../../batch/presentation/widgets/batch_status_stepper.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/localized_labels.dart';
import '../../../batch/domain/entities/batch_entity.dart';
import '../../../order/presentation/widgets/order_banners.dart';
import '../../../safety/blocked_cubit.dart';
import '../bloc/map_bloc.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../../../core/config/map_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/glass.dart';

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
  Future<void> _moveCamera(double lat, double lng, double radiusMeters) async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    try {
      if (radiusMeters >= AppConstants.allRadiusMeters) {
        await controller.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(lat, lng), 12),
        );
        return;
      }
      // Fit the whole circle on screen.
      final dLat = radiusMeters / 111320;
      final dLng = radiusMeters / (111320 * math.cos(lat * math.pi / 180));
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(lat - dLat, lng - dLng),
            northeast: LatLng(lat + dLat, lng + dLng),
          ),
          48,
        ),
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
        listenWhen: (p, c) =>
            (p.userLat != c.userLat && c.userLat != null) ||
            p.radiusMeters != c.radiusMeters,
        listener: (context, state) {
          if (state.userLat != null && state.userLng != null) {
            _moveCamera(state.userLat!, state.userLng!, state.radiusMeters);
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
                circles: {
                  if (state.userLat != null &&
                      state.userLng != null &&
                      state.radiusMeters < AppConstants.allRadiusMeters)
                    Circle(
                      circleId: const CircleId('search-radius'),
                      center: LatLng(state.userLat!, state.userLng!),
                      radius: state.radiusMeters,
                      fillColor: AppColors.primary.withValues(alpha: 0.10),
                      strokeColor: AppColors.primary,
                      strokeWidth: 2,
                    ),
                },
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OrderBanners(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: _MapRadiusMenu(selected: state.radiusMeters),
                    ),
                  ],
                ),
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

/// Glass dropdown "Радиус: 5000 м ▾" — the circle on the map shows it.
class _MapRadiusMenu extends StatelessWidget {
  final double selected;
  const _MapRadiusMenu({required this.selected});

  String _value(BuildContext context, double meters) =>
      meters >= AppConstants.allRadiusMeters
      ? context.l10n.radiusAny
      : formatDistance(context.l10n, meters);

  @override
  Widget build(BuildContext context) {
    final fg = context.cs.onSurface;
    return PopupMenuButton<double>(
      tooltip: '',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: context.cs.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (m) => context.read<MapBloc>().add(MapRadiusChanged(m)),
      itemBuilder: (context) => [
        for (final m in AppConstants.feedRadiusOptionsMeters)
          PopupMenuItem<double>(
            value: m,
            height: 40,
            child: Row(
              children: [
                Expanded(child: Text(_value(context, m))),
                if (m == selected)
                  Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: context.cs.primary,
                  ),
              ],
            ),
          ),
      ],
      child: GlassSurface(
        radius: 12,
        tint: context.palette.glassTint,
        opacity: 0.85,
        blur: 16,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 34,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.social_distance, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                '${context.l10n.radiusLabel}: ${_value(context, selected)}',
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: fg),
            ],
          ),
        ),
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
                      BatchStageChip(batch: batch)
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
