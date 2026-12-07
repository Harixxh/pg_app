import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pg_provider.dart';
import '../../widgets/quote_card.dart';
import '../../widgets/state_views.dart';
import 'owner_edit_pg_screen.dart';

class OwnerHomeScreen extends StatelessWidget {
  const OwnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final auth = context.watch<AuthProvider>();
    final pg = pgProvider.ownerPg;
    final fmt = NumberFormat('#,##,###', 'en_IN');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          if (pg != null)
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OwnerEditPgScreen(pg: pg)),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit PG'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => pgProvider.fetchOwnerDashboard(auth.user?.pgId),
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const QuoteCard(),
            const SizedBox(height: 16),
            if (pgProvider.isLoadingOwner)
              const SizedBox(
                height: 220,
                child: LoadingStateView(message: 'Loading your PG...'),
              )
            else if (pgProvider.ownerError != null)
              ErrorStateView(
                message: pgProvider.ownerError!,
                onRetry: () => pgProvider.fetchOwnerDashboard(auth.user?.pgId),
              )
            else if (pg == null)
              EmptyStateView(
                icon: Icons.apartment_outlined,
                title: 'No PG Listed Yet',
                subtitle: 'Add your PG details so students & employees can find it.',
                action: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const OwnerEditPgScreen()),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Create PG Listing'),
                ),
              )
            else ...[
              Text(
                'Your PG Listing',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pg.photos.isNotEmpty)
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: pg.photos.length,
                          itemBuilder: (_, i) => SizedBox(
                            width: 280,
                            child: CachedNetworkImage(
                              imageUrl: AppConfig.resolveImageUrl(pg.photos[i]),
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2)),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            ),
                          ),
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
                                      .titleLarge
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
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(pg.address),
                          const SizedBox(height: 4),
                          Text('Contact: ${pg.contact}'),
                          const SizedBox(height: 6),
                          Text(
                            '${pg.roomType} • ${pg.food} Food • Sharing: ${pg.sharing.join(", ")}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: pg.features
                                .map((f) => Chip(label: Text(f)))
                                .toList(),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OwnerEditPgScreen(pg: pg),
                                    ),
                                  ),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Edit PG'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        Theme.of(context).colorScheme.error,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Delete PG?'),
                                        content: const Text(
                                            'This will permanently remove your PG listing so you can add a new one.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true && context.mounted) {
                                      final ok = await pgProvider
                                          .deleteOwnerPg(pg.id);
                                      if (ok && context.mounted) {
                                        await auth.refreshMe();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                                content: Text('PG deleted')),
                                          );
                                        }
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Delete PG'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
