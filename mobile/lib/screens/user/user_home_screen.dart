import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/pg_provider.dart';
import '../../widgets/pg_card.dart';
import '../../widgets/quote_card.dart';
import '../../widgets/state_views.dart';
import 'compare_screen.dart';
import 'pg_details_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  String _locationLabel = 'Detecting location...';
  double _lat = AppConfig.defaultLat;
  double _lng = AppConfig.defaultLng;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _detectCurrentLocation();
    });
  }

  Future<void> _detectCurrentLocation() async {
    setState(() {
      _permissionDenied = false;
      _locationLabel = 'Detecting location...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _fallbackToDefault('Location services off (showing Chennai)');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _permissionDenied = true);
        _fallbackToDefault('Location permission denied (Chennai default)');
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;

      try {
        final placemarks = await placemarkFromCoordinates(_lat, _lng);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          _locationLabel = [p.subLocality, p.locality]
              .where((e) => e != null && e.isNotEmpty)
              .join(', ');
        }
      } catch (_) {
        _locationLabel = '${_lat.toStringAsFixed(3)}, ${_lng.toStringAsFixed(3)}';
      }

      if (mounted) {
        setState(() {});
        await context.read<PgProvider>().fetchNearbyPgs(_lat, _lng);
      }
    } catch (_) {
      _fallbackToDefault('Pallavaram, Chennai');
    }
  }

  Future<void> _fallbackToDefault(String label) async {
    _lat = AppConfig.defaultLat;
    _lng = AppConfig.defaultLng;
    if (!mounted) return;
    setState(() => _locationLabel = label);
    await context.read<PgProvider>().fetchNearbyPgs(_lat, _lng);
  }

  Future<void> _showChangeLocationDialog() async {
    final ctrl = TextEditingController();
    final place = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Location'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter area or city (e.g. Velachery, Chennai)',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Search'),
          ),
        ],
      ),
    );

    if (place == null || place.isEmpty) return;

    try {
      final locations = await locationFromAddress(place);
      if (locations.isNotEmpty && mounted) {
        _lat = locations.first.latitude;
        _lng = locations.first.longitude;
        setState(() => _locationLabel = place);
        await context.read<PgProvider>().fetchNearbyPgs(_lat, _lng);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not find "$place"')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final compareCount = pgProvider.compareIds.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PG Finder',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _locationLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _showChangeLocationDialog,
            icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
            label: const Text('Change'),
          ),
        ],
      ),
      floatingActionButton: compareCount >= 2
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompareScreen()),
              ),
              icon: const Icon(Icons.compare_arrows),
              label: Text('Compare ($compareCount)'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          await pgProvider.fetchNearbyPgs(_lat, _lng);
          await pgProvider.fetchPgOfTheWeekAndLatestWidget();
        },
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const QuoteCard(),
            if (_permissionDenied) ...[
              const SizedBox(height: 10),
              MaterialBanner(
                content: const Text(
                  'Location permission denied. Showing default area or tap Change Location.',
                ),
                actions: [
                  TextButton(
                    onPressed: _detectCurrentLocation,
                    child: const Text('Retry'),
                  ),
                  TextButton(
                    onPressed: _showChangeLocationDialog,
                    child: const Text('Change'),
                  ),
                ],
              ),
            ],
            if (pgProvider.pgOfTheWeek != null) ...[
              const SizedBox(height: 14),
              Text(
                'Featured: PG of the Week',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              PgCard(
                pg: pgProvider.pgOfTheWeek!,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PgDetailsScreen(pgId: pgProvider.pgOfTheWeek!.id),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nearby PGs (within 10 km)',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.my_location),
                  onPressed: _detectCurrentLocation,
                  tooltip: 'Use Current Location',
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (pgProvider.isLoadingNearby)
              const SizedBox(
                height: 220,
                child: LoadingStateView(message: 'Finding nearby PGs...'),
              )
            else if (pgProvider.nearbyError != null)
              ErrorStateView(
                message: pgProvider.nearbyError!,
                onRetry: () => pgProvider.fetchNearbyPgs(_lat, _lng),
              )
            else if (pgProvider.nearbyPgs.isEmpty)
              EmptyStateView(
                icon: Icons.location_off_outlined,
                title: 'No PG hostels available in this location.',
                subtitle: 'Try searching another area using Change Location.',
                action: FilledButton.icon(
                  onPressed: _showChangeLocationDialog,
                  icon: const Icon(Icons.search),
                  label: const Text('Change Location'),
                ),
              )
            else
              ...pgProvider.nearbyPgs.map(
                (pg) => PgCard(
                  pg: pg,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PgDetailsScreen(pgId: pg.id),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
