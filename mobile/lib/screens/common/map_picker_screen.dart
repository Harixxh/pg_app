import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../config/app_config.dart';

class MapPickerResult {
  final double lat;
  final double lng;
  final String address;

  MapPickerResult({
    required this.lat,
    required this.lng,
    required this.address,
  });
}

class MapPickerScreen extends StatefulWidget {
  final double initialLat;
  final double initialLng;

  const MapPickerScreen({
    super.key,
    this.initialLat = AppConfig.defaultLat,
    this.initialLng = AppConfig.defaultLng,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late LatLng _selected;
  String _address = 'Tap on map to pick PG location';
  final _searchCtrl = TextEditingController();
  GoogleMapController? _mapCtrl;
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    _selected = LatLng(widget.initialLat, widget.initialLng);
    _reverseGeocode(_selected);
  }

  Future<void> _reverseGeocode(LatLng pos) async {
    setState(() => _resolving = true);
    try {
      final placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = [
          p.street,
          p.subLocality,
          p.locality,
          p.postalCode,
        ].where((e) => e != null && e.isNotEmpty).toList();
        if (mounted) {
          setState(() => _address = parts.join(', '));
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _address =
            '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}');
      }
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  Future<void> _searchPlace() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;
    try {
      final locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final target = LatLng(locations.first.latitude, locations.first.longitude);
        setState(() => _selected = target);
        _mapCtrl?.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
        await _reverseGeocode(target);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not find that place')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick PG Location')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search area (e.g. Pallavaram, Chennai)',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _searchPlace(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _searchPlace,
                  child: const Text('Go'),
                ),
              ],
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: _selected, zoom: 14),
              onMapCreated: (c) => _mapCtrl = c,
              onTap: (pos) {
                setState(() => _selected = pos);
                _reverseGeocode(pos);
              },
              markers: {
                Marker(
                  markerId: const MarkerId('picked'),
                  position: _selected,
                  draggable: true,
                  onDragEnd: (pos) {
                    setState(() => _selected = pos);
                    _reverseGeocode(pos);
                  },
                ),
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _resolving ? 'Resolving address...' : _address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        MapPickerResult(
                          lat: _selected.latitude,
                          lng: _selected.longitude,
                          address: _address,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Confirm Location'),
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
