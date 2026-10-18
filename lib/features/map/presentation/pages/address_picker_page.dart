import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/google_geocoding_service.dart';
import '../../../../core/services/google_places_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/theme/theme_context.dart';
import '../../../../core/config/map_styles.dart';

/// Result of [AddressPickerPage].
class AddressPick {
  final double latitude;
  final double longitude;
  final String text;

  /// The user agreed to store this address in their profile.
  final bool saveToProfile;

  const AddressPick({
    required this.latitude,
    required this.longitude,
    required this.text,
    required this.saveToProfile,
  });
}

/// Google Map + Google Places search. Tap the map (or pick a search result)
/// to choose the place: its street address (Google Geocoding) fills the field
/// below, where the seller can add details. Pops with an [AddressPick];
/// nothing is saved here — the caller decides.
class AddressPickerPage extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? initialText;

  const AddressPickerPage({
    super.key,
    this.initialLat,
    this.initialLng,
    this.initialText,
  });

  @override
  State<AddressPickerPage> createState() => _AddressPickerPageState();
}

class _AddressPickerPageState extends State<AddressPickerPage> {
  // Bishkek centre, used until we know better.
  static const _fallback = LatLng(42.8746, 74.5698);

  late LatLng _start;
  late final TextEditingController _text;
  final _search = TextEditingController();
  GoogleMapController? _map;
  Timer? _debounce;
  Timer? _addrDebounce;
  List<PlaceSuggestion> _addrSuggestions = const [];
  List<PlaceSuggestion> _suggestions = const [];
  double? _lat;
  double? _lng;
  bool _save = true;
  bool _locating = false;
  bool _resolving = false;
  bool _submitted = false;
  int _geoToken = 0;

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLat;
    _lng = widget.initialLng;
    _start = _lat != null ? LatLng(_lat!, _lng!) : _fallback;
    _text = TextEditingController(text: widget.initialText ?? '');
    if (_lat == null) _useMyLocation(silent: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _addrDebounce?.cancel();
    _map = null;
    _text.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Choose [point]: remember it and write its address into the field.
  Future<void> _select(
    LatLng point, {
    String? fallbackAddress,
    String? exactText,
  }) async {
    final token = ++_geoToken;
    setState(() {
      _lat = point.latitude;
      _lng = point.longitude;
      _resolving = exactText == null;
    });
    if (exactText != null) {
      // The user picked a concrete address suggestion: use it as typed.
      setState(() {
        _text.text = exactText;
        _text.selection = TextSelection.collapsed(offset: exactText.length);
      });
      return;
    }
    final line =
        await sl<GoogleGeocodingService>().reverse(
          point.latitude,
          point.longitude,
        ) ??
        fallbackAddress;
    if (!mounted || token != _geoToken) return;
    setState(() {
      _resolving = false;
      if (line != null && line.isNotEmpty) {
        _text.text = line;
        _text.selection = TextSelection.collapsed(offset: line.length);
      }
    });
  }

  Future<void> _moveTo(LatLng point) async {
    try {
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(point, 17));
    } catch (_) {
      // Map already disposed.
    }
  }

  Future<void> _useMyLocation({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final p = await LocationService().getCurrentPosition();
      final target = LatLng(p.latitude, p.longitude);
      await _moveTo(target);
      if (mounted) await _select(target);
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.locationDeniedHelp),
            action: SnackBarAction(
              label: context.l10n.openSettings,
              onPressed: Geolocator.openAppSettings,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (q.trim().length < 2) {
      setState(() => _suggestions = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final res = await sl<GooglePlacesService>().autocomplete(
        q,
        biasLat: _lat ?? _start.latitude,
        biasLng: _lng ?? _start.longitude,
      );
      if (mounted && _search.text == q) setState(() => _suggestions = res);
    });
  }

  Future<void> _pickSuggestion(PlaceSuggestion s) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _suggestions = const [];
      _search.text = s.title;
    });
    final place = await sl<GooglePlacesService>().details(s.placeId);
    if (place == null || !mounted) return;
    final point = LatLng(place.latitude, place.longitude);
    await _moveTo(point);
    if (mounted) await _select(point, fallbackAddress: place.address);
  }

  /// Autocomplete for the address field: streets / house numbers only.
  void _onAddressChanged(String q) {
    setState(() {});
    _addrDebounce?.cancel();
    if (q.trim().length < 3 || !MapsConfig.hasKey) {
      setState(() => _addrSuggestions = const []);
      return;
    }
    _addrDebounce = Timer(const Duration(milliseconds: 350), () async {
      final res = await sl<GooglePlacesService>().autocomplete(
        q,
        biasLat: _lat ?? _start.latitude,
        biasLng: _lng ?? _start.longitude,
        addressOnly: true,
      );
      if (mounted && _text.text == q) setState(() => _addrSuggestions = res);
    });
  }

  Future<void> _pickAddressSuggestion(PlaceSuggestion s) async {
    FocusScope.of(context).unfocus();
    setState(() => _addrSuggestions = const []);
    final place = await sl<GooglePlacesService>().details(s.placeId);
    if (place == null || !mounted) return;
    final point = LatLng(place.latitude, place.longitude);
    await _moveTo(point);
    if (mounted) await _select(point, exactText: s.title);
  }

  void _confirm() {
    setState(() => _submitted = true);
    final text = _text.text.trim();
    if (text.length < 3 || _lat == null || _lng == null) return;
    context.pop(
      AddressPick(
        latitude: _lat!,
        longitude: _lng!,
        text: text,
        saveToProfile: _save,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textError = _submitted && _text.text.trim().length < 3;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pickAddressTitle)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  style: context.isDark ? darkMapStyle : null,
                  initialCameraPosition: CameraPosition(
                    target: _start,
                    zoom: 16,
                  ),
                  onMapCreated: (c) => _map = c,
                  // Marker on the chosen place (tap, search result or my
                  // location).
                  markers: {
                    if (_lat != null && _lng != null)
                      Marker(
                        markerId: const MarkerId('picked'),
                        position: LatLng(_lat!, _lng!),
                      ),
                  },
                  // Tap = choose this place.
                  onTap: (p) {
                    FocusScope.of(context).unfocus();
                    setState(() => _suggestions = const []);
                    _select(p);
                  },
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
                if (MapsConfig.hasKey)
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: _SearchBox(
                      controller: _search,
                      hint: l10n.searchAddressHint,
                      suggestions: _suggestions,
                      onChanged: _onSearchChanged,
                      onPick: _pickSuggestion,
                    ),
                  ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: GlassButton(
                    onPressed: _locating ? null : _useMyLocation,
                    radius: 14,
                    height: 44,
                    padding: EdgeInsets.zero,
                    child: SizedBox(
                      width: 44,
                      child: _locating
                          ? const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.my_location,
                              color: context.cs.onSurface,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_addrSuggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      constraints: const BoxConstraints(maxHeight: 180),
                      decoration: BoxDecoration(
                        color: context.cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        children: [
                          for (final s in _addrSuggestions)
                            ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.home_work_outlined,
                                size: 20,
                              ),
                              title: Text(
                                s.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: s.subtitle.isEmpty
                                  ? null
                                  : Text(
                                      s.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                              onTap: () => _pickAddressSuggestion(s),
                            ),
                        ],
                      ),
                    ),
                  TextField(
                    controller: _text,
                    textInputAction: TextInputAction.done,
                    maxLength: 120,
                    onChanged: _onAddressChanged,
                    decoration: InputDecoration(
                      labelText: l10n.addressFieldLabel,
                      hintText: l10n.addressFieldHint,
                      errorText: textError ? l10n.addressRequired : null,
                      suffixIcon: _resolving
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                  Text(
                    l10n.addressPrivacyNote,
                    style: TextStyle(color: context.cs.onSurfaceVariant),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _save,
                    onChanged: (v) => setState(() => _save = v ?? false),
                    title: Text(l10n.saveAddressConsent),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          onPressed: () => context.pop(),
                          child: Text(
                            l10n.cancel,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: context.cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassButton.primary(
                          onPressed: _confirm,
                          child: Text(
                            l10n.selectAction,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass search field with the Places suggestions list under it.
class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<String> onChanged;
  final ValueChanged<PlaceSuggestion> onPick;

  const _SearchBox({
    required this.controller,
    required this.hint,
    required this.suggestions,
    required this.onChanged,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      radius: 18,
      opacity: 0.8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.search),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
          if (suggestions.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final s in suggestions)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined, size: 20),
                      title: Text(
                        s.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: s.subtitle.isEmpty
                          ? null
                          : Text(
                              s.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                      onTap: () => onPick(s),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
