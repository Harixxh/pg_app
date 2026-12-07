import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pg_provider.dart';

class OwnerFavouritesScreen extends StatelessWidget {
  const OwnerFavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final auth = context.watch<AuthProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Favourites Count')),
      body: RefreshIndicator(
        onRefresh: () => pgProvider.fetchOwnerDashboard(auth.user?.pgId),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                child: Column(
                  children: [
                    Icon(Icons.favorite, size: 64, color: cs.primary),
                    const SizedBox(height: 14),
                    Text(
                      '${pgProvider.ownerFavouriteCount}',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Users Favourited Your PG',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'For user privacy, only the total favourite count is shown.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
