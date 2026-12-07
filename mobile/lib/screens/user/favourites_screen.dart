import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pg_provider.dart';
import '../../widgets/pg_card.dart';
import '../../widgets/state_views.dart';
import 'compare_screen.dart';
import 'pg_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final compareCount = pgProvider.compareIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: [
          if (compareCount >= 2)
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompareScreen()),
              ),
              icon: const Icon(Icons.compare_arrows),
              label: Text('Compare ($compareCount)'),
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
      body: pgProvider.isLoadingFavs
          ? const LoadingStateView(message: 'Loading favourites...')
          : pgProvider.favError != null
              ? ErrorStateView(
                  message: pgProvider.favError!,
                  onRetry: pgProvider.fetchFavourites,
                )
              : pgProvider.favourites.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.favorite_border,
                      title: 'No favourites yet',
                      subtitle:
                          'Tap the heart icon on any PG to save and compare later.',
                    )
                  : RefreshIndicator(
                      onRefresh: pgProvider.fetchFavourites,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: pgProvider.favourites.length,
                        itemBuilder: (_, i) {
                          final pg = pgProvider.favourites[i];
                          return PgCard(
                            pg: pg,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PgDetailsScreen(pgId: pg.id),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
