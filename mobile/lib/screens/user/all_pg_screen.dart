import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pg_provider.dart';
import '../../widgets/pg_card.dart';
import '../../widgets/state_views.dart';
import 'compare_screen.dart';
import 'pg_details_screen.dart';

class AllPgScreen extends StatefulWidget {
  const AllPgScreen({super.key});

  @override
  State<AllPgScreen> createState() => _AllPgScreenState();
}

class _AllPgScreenState extends State<AllPgScreen> {
  final _searchCtrl = TextEditingController();
  String? _gender;
  String? _roomType;
  String? _food;
  String? _sharing;
  final _minRentCtrl = TextEditingController();
  final _maxRentCtrl = TextEditingController();
  String _sort = 'newest';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyFilters());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _minRentCtrl.dispose();
    _maxRentCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyFilters() async {
    await context.read<PgProvider>().fetchAllPgs(
          q: _searchCtrl.text.trim(),
          gender: _gender,
          roomType: _roomType,
          food: _food,
          sharing: _sharing,
          minRent: _minRentCtrl.text.trim(),
          maxRent: _maxRentCtrl.text.trim(),
          sort: _sort,
        );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filter PGs',
                        style: Theme.of(ctx).textTheme.titleLarge),
                    TextButton(
                      onPressed: () {
                        setModal(() {
                          _gender = null;
                          _roomType = null;
                          _food = null;
                          _sharing = null;
                          _minRentCtrl.clear();
                          _maxRentCtrl.clear();
                          _sort = 'newest';
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  value: _gender,
                  decoration: const InputDecoration(labelText: 'Gender Type'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Any')),
                    DropdownMenuItem(value: 'Boys', child: Text('Boys')),
                    DropdownMenuItem(value: 'Girls', child: Text('Girls')),
                    DropdownMenuItem(value: 'Unisex', child: Text('Unisex')),
                  ],
                  onChanged: (v) => setModal(() => _gender = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  value: _roomType,
                  decoration: const InputDecoration(labelText: 'Room Type'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Any')),
                    DropdownMenuItem(value: 'AC', child: Text('AC')),
                    DropdownMenuItem(value: 'Non-AC', child: Text('Non-AC')),
                    DropdownMenuItem(value: 'Both', child: Text('Both')),
                  ],
                  onChanged: (v) => setModal(() => _roomType = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  value: _food,
                  decoration: const InputDecoration(labelText: 'Food'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Any')),
                    DropdownMenuItem(value: 'With', child: Text('With Food')),
                    DropdownMenuItem(
                        value: 'Without', child: Text('Without Food')),
                  ],
                  onChanged: (v) => setModal(() => _food = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  value: _sharing,
                  decoration: const InputDecoration(labelText: 'Sharing'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Any')),
                    DropdownMenuItem(value: '1', child: Text('1 Sharing')),
                    DropdownMenuItem(value: '2', child: Text('2 Sharing')),
                    DropdownMenuItem(value: '3', child: Text('3 Sharing')),
                    DropdownMenuItem(value: '4', child: Text('4 Sharing')),
                  ],
                  onChanged: (v) => setModal(() => _sharing = v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _minRentCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Min Rent'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _maxRentCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Max Rent'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _sort,
                  decoration: const InputDecoration(labelText: 'Sort By'),
                  items: const [
                    DropdownMenuItem(value: 'newest', child: Text('Newest')),
                    DropdownMenuItem(
                        value: 'rentAsc', child: Text('Rent: Low to High')),
                    DropdownMenuItem(
                        value: 'rentDesc', child: Text('Rent: High to Low')),
                    DropdownMenuItem(
                        value: 'rating', child: Text('Top Rated')),
                  ],
                  onChanged: (v) => setModal(() => _sort = v ?? 'newest'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _applyFilters();
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final compareCount = pgProvider.compareIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All PG Hostels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: _openFilterSheet,
            tooltip: 'Filter PGs',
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by PG name or area...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _applyFilters();
                        },
                      )
                    : null,
              ),
              onSubmitted: (_) => _applyFilters(),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: pgProvider.isLoadingAll
                ? const LoadingStateView(message: 'Loading PGs...')
                : pgProvider.allError != null
                    ? ErrorStateView(
                        message: pgProvider.allError!,
                        onRetry: _applyFilters,
                      )
                    : pgProvider.allPgs.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.search_off,
                            title: 'No matching PGs found',
                            subtitle: 'Try clearing or adjusting your filters.',
                          )
                        : RefreshIndicator(
                            onRefresh: _applyFilters,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(14),
                              itemCount: pgProvider.allPgs.length,
                              itemBuilder: (_, i) {
                                final pg = pgProvider.allPgs[i];
                                return PgCard(
                                  pg: pg,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PgDetailsScreen(pgId: pg.id),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
