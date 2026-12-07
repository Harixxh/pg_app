import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_config.dart';
import '../../models/pg_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pg_provider.dart';
import '../../widgets/state_views.dart';

class PgDetailsScreen extends StatefulWidget {
  final String pgId;
  const PgDetailsScreen({super.key, required this.pgId});

  @override
  State<PgDetailsScreen> createState() => _PgDetailsScreenState();
}

class _PgDetailsScreenState extends State<PgDetailsScreen> {
  PgModel? _pg;
  bool _loading = true;
  String? _error;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pg = await context.read<PgProvider>().fetchPgById(widget.pgId);
      if (mounted) {
        setState(() {
          _pg = pg;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _callOwner(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sharePg(PgModel pg) async {
    await Share.share(
      'Check out ${pg.name} at ${pg.address}\nRent: Rs. ${pg.rentMin} - Rs. ${pg.rentMax}/month\nContact: ${pg.contact}',
    );
  }

  Future<void> _showAddReviewDialog(PgModel pg) async {
    int rating = 5;
    final commentCtrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Rate & Review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    icon: Icon(
                      star <= rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setDialog(() => rating = star),
                  );
                }),
              ),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Share your experience...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && mounted) {
      try {
        final updated = await context.read<PgProvider>().addReview(
              pgId: pg.id,
              rating: rating,
              comment: commentCtrl.text.trim(),
            );
        if (updated != null && mounted) {
          setState(() => _pg = updated);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Review submitted!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final isOwner = context.watch<AuthProvider>().isOwner;
    final fmt = NumberFormat('#,##,###', 'en_IN');

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('PG Details')),
        body: const LoadingStateView(message: 'Loading PG details...'),
      );
    }

    if (_error != null || _pg == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('PG Details')),
        body: ErrorStateView(
          message: _error ?? 'PG not found',
          onRetry: _load,
        ),
      );
    }

    final pg = _pg!;
    final isFav = pgProvider.isFavourite(pg.id);
    final isCompared = pgProvider.isSelectedForCompare(pg.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(pg.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _sharePg(pg),
            tooltip: 'Share PG',
          ),
          if (!isOwner)
            IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.redAccent : null,
              ),
              onPressed: () => pgProvider.toggleFavourite(pg),
            ),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 240,
            child: pg.photos.isEmpty
                ? Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.apartment, size: 64),
                  )
                : Stack(
                    children: [
                      PageView.builder(
                        itemCount: pg.photos.length,
                        onPageChanged: (i) => setState(() => _photoIndex = i),
                        itemBuilder: (_, i) => CachedNetworkImage(
                          imageUrl: AppConfig.resolveImageUrl(pg.photos[i]),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 48),
                        ),
                      ),
                      if (pg.photos.length > 1)
                        Positioned(
                          bottom: 10,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${_photoIndex + 1} / ${pg.photos.length}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pg.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Chip(label: Text(pg.genderType)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Rs. ${fmt.format(pg.rentMin)} - Rs. ${fmt.format(pg.rentMax)} / month',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.bed_outlined, size: 18),
                      label: Text('Sharing: ${pg.sharing.join(", ")}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.ac_unit, size: 18),
                      label: Text(pg.roomType),
                    ),
                    Chip(
                      avatar: const Icon(Icons.restaurant_outlined, size: 18),
                      label: Text('${pg.food} Food'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone),
                  title: Text(pg.contact),
                  subtitle: const Text('Tap to call PG'),
                  trailing: FilledButton.tonalIcon(
                    onPressed: () => _callOwner(pg.contact),
                    icon: const Icon(Icons.call),
                    label: const Text('Call'),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on),
                  title: Text(pg.address),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 180,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(pg.lat, pg.lng),
                        zoom: 15,
                      ),
                      markers: {
                        Marker(
                          markerId: MarkerId(pg.id),
                          position: LatLng(pg.lat, pg.lng),
                          infoWindow: InfoWindow(title: pg.name),
                        ),
                      },
                      liteModeEnabled: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Amenities & Features',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      pg.features.map((f) => Chip(label: Text(f))).toList(),
                ),
                if (!isOwner) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pgProvider.toggleCompare(pg.id),
                          icon: Icon(isCompared
                              ? Icons.check_box
                              : Icons.check_box_outline_blank),
                          label: Text(
                              isCompared ? 'Added to Compare' : 'Compare'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _showAddReviewDialog(pg),
                          icon: const Icon(Icons.rate_review_outlined),
                          label: const Text('Add Review'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Reviews (${pg.reviewCount})',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    if (pg.averageRating > 0)
                      Text(
                        '${pg.averageRating.toStringAsFixed(1)} ★',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (pg.reviews.isEmpty)
                  const Text('No reviews yet.')
                else
                  ...pg.reviews.map(
                    (r) => Card(
                      child: ListTile(
                        title: Text(r.userName),
                        subtitle: Text(r.comment),
                        trailing: Text('${r.rating} ★',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
