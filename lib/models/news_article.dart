class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.author,
    required this.location,
    required this.publishedDateTimeLabel,
    required this.readTime,
    required this.isBreaking,
    required this.accentColorValue,
    required this.tags,
    required this.content,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final String author;
  final String location;
  final String publishedDateTimeLabel;
  final int readTime;
  final bool isBreaking;
  final int accentColorValue;
  final List<String> tags;
  final List<String> content;
}
