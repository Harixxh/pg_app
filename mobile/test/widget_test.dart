import 'package:flutter_test/flutter_test.dart';
import 'package:pg_app/models/quote_model.dart';

void main() {
  test('QuoteModel returns a valid quote for today', () {
    final quote = QuoteModel.getTodayQuote(DateTime(2026, 12, 7));
    expect(quote.text.isNotEmpty, true);
    expect(quote.author.isNotEmpty, true);
  });
}
