class QuoteModel {
  final String text;
  final String author;

  const QuoteModel({required this.text, required this.author});

  static const List<QuoteModel> builtInQuotes = [
    QuoteModel(text: 'Success is the sum of small efforts, repeated day in and day out.', author: 'Robert Collier'),
    QuoteModel(text: 'The secret of getting ahead is getting started.', author: 'Mark Twain'),
    QuoteModel(text: 'Believe you can and you are halfway there.', author: 'Theodore Roosevelt'),
    QuoteModel(text: 'Every morning brings new potential, but only if you make the most of it.', author: 'Unknown'),
    QuoteModel(text: 'Dream big, start small, act now.', author: 'Robin Sharma'),
    QuoteModel(text: 'Your future is created by what you do today, not tomorrow.', author: 'Robert Kiyosaki'),
    QuoteModel(text: 'Discipline is the bridge between goals and accomplishment.', author: 'Jim Rohn'),
    QuoteModel(text: 'Great things never come from comfort zones.', author: 'Unknown'),
    QuoteModel(text: 'Push yourself, because no one else is going to do it for you.', author: 'Unknown'),
    QuoteModel(text: 'Stay focused, go after your dreams, and keep moving toward your goals.', author: 'LL Cool J'),
    QuoteModel(text: 'Hard work beats talent when talent does not work hard.', author: 'Tim Notke'),
    QuoteModel(text: 'Do something today that your future self will thank you for.', author: 'Sean Patrick Flanery'),
    QuoteModel(text: 'Little by little, a little becomes a lot.', author: 'Tanzanian Proverb'),
    QuoteModel(text: 'The only way to do great work is to love what you do.', author: 'Steve Jobs'),
    QuoteModel(text: 'Opportunities do not happen. You create them.', author: 'Chris Grosser'),
    QuoteModel(text: 'It always seems impossible until it is done.', author: 'Nelson Mandela'),
    QuoteModel(text: 'Don’t watch the clock; do what it does. Keep going.', author: 'Sam Levenson'),
    QuoteModel(text: 'Action is the foundational key to all success.', author: 'Pablo Picasso'),
    QuoteModel(text: 'Start where you are. Use what you have. Do what you can.', author: 'Arthur Ashe'),
    QuoteModel(text: 'Strive for progress, not perfection.', author: 'Unknown'),
    QuoteModel(text: 'A journey of a thousand miles begins with a single step.', author: 'Lao Tzu'),
    QuoteModel(text: 'Focus on being productive instead of busy.', author: 'Tim Ferriss'),
    QuoteModel(text: 'Consistency is what transforms average into excellence.', author: 'Unknown'),
    QuoteModel(text: 'Work hard in silence, let your success be your noise.', author: 'Frank Ocean'),
    QuoteModel(text: 'You do not have to be great to start, but you have to start to be great.', author: 'Zig Ziglar'),
    QuoteModel(text: 'The harder you work for something, the greater you will feel when you achieve it.', author: 'Unknown'),
    QuoteModel(text: 'Wake up with determination. Go to bed with satisfaction.', author: 'Unknown'),
    QuoteModel(text: 'Small daily improvements over time lead to stunning results.', author: 'Robin Sharma'),
    QuoteModel(text: 'Your only limit is your mind.', author: 'Unknown'),
    QuoteModel(text: 'Make each day your masterpiece.', author: 'John Wooden'),
    QuoteModel(text: 'Never stop learning, because life never stops teaching.', author: 'Unknown'),
    QuoteModel(text: 'Courage is one step ahead of fear.', author: 'Coleman Young'),
  ];

  static QuoteModel getTodayQuote([DateTime? date]) {
    final now = date ?? DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays + 1;
    return builtInQuotes[dayOfYear % builtInQuotes.length];
  }
}
