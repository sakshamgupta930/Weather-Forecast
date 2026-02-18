

class QuoteModel {
  final String content;
  final String author;

  QuoteModel({required this.content, required this.author});

  factory QuoteModel.fromQuotable(Map<String, dynamic> json) {
    return QuoteModel(
      content: json['content'] ?? '',
      author: json['author'] ?? 'Unknown',
    );
  }

  factory QuoteModel.fromZenQuotes(Map<String, dynamic> json) {
    return QuoteModel(
      content: json['q'] ?? '',
      author: json['a'] ?? 'Unknown',
    );
  }

  factory QuoteModel.fallback() {
    return QuoteModel(
      content:
          'The best time to plant a tree was 20 years ago. The second best time is now.',
      author: 'Chinese Proverb',
    );
  }
}
