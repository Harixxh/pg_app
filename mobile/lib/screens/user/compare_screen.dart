import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/pg_provider.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pgProvider = context.watch<PgProvider>();
    final pgs = pgProvider.compareList;
    final fmt = NumberFormat('#,##,###', 'en_IN');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare PGs'),
        actions: [
          if (pgs.isNotEmpty)
            TextButton(
              onPressed: () {
                pgProvider.clearCompare();
                Navigator.pop(context);
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: pgs.length < 2
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Select at least 2 PGs to compare side by side.'),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  columns: [
                    const DataColumn(label: Text('Attribute')),
                    ...pgs.map(
                      (pg) => DataColumn(
                        label: SizedBox(
                          width: 140,
                          child: Text(
                            pg.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                  rows: [
                    DataRow(cells: [
                      const DataCell(Text('Rent Range')),
                      ...pgs.map((pg) => DataCell(Text(
                          'Rs. ${fmt.format(pg.rentMin)} - ${fmt.format(pg.rentMax)}'))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Gender')),
                      ...pgs.map((pg) => DataCell(Text(pg.genderType))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Sharing')),
                      ...pgs.map((pg) => DataCell(
                          Text(pg.sharing.map((s) => '$s').join(', ')))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Room Type')),
                      ...pgs.map((pg) => DataCell(Text(pg.roomType))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Food')),
                      ...pgs.map((pg) => DataCell(Text(pg.food))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Rating')),
                      ...pgs.map((pg) => DataCell(Text(pg.averageRating > 0
                          ? '${pg.averageRating.toStringAsFixed(1)} ★'
                          : 'New'))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Features')),
                      ...pgs.map((pg) => DataCell(SizedBox(
                            width: 140,
                            child: Text(pg.features.join(', ')),
                          ))),
                    ]),
                    DataRow(cells: [
                      const DataCell(Text('Location')),
                      ...pgs.map((pg) => DataCell(SizedBox(
                            width: 140,
                            child: Text(pg.address, maxLines: 2),
                          ))),
                    ]),
                  ],
                ),
              ),
            ),
    );
  }
}
