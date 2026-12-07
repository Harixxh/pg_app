import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/pg_model.dart';
import '../models/quote_model.dart';

class WidgetService {
  static const String androidWidgetName = 'PgHomeWidgetProvider';

  static Future<void> updateWidget({PgModel? latestPg}) async {
    if (kIsWeb) return;
    try {
      final quote = QuoteModel.getTodayQuote();
      await HomeWidget.saveWidgetData<String>(
        'quote_text',
        '"${quote.text}" — ${quote.author}',
      );

      if (latestPg != null) {
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_name',
          latestPg.name,
        );
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_info',
          'Rs. ${latestPg.rentMin} - Rs. ${latestPg.rentMax} • ${latestPg.address.split(',').first}',
        );
      } else {
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_name',
          'Explore PGs near you',
        );
        await HomeWidget.saveWidgetData<String>(
          'latest_pg_info',
          'Tap to open PG Finder',
        );
      }

      await HomeWidget.updateWidget(
        androidName: androidWidgetName,
      );
    } catch (e) {
      debugPrint('HomeWidget update skipped: $e');
    }
  }
}
