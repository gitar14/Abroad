class StudyArticle {
  const StudyArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.dateLabel,
    required this.summary,
    required this.imageAsset,
    required this.content,
  });

  final int id;
  final String title;
  final String category;
  final String author;
  final String dateLabel;
  final String summary;
  final String imageAsset;
  final String content;

  factory StudyArticle.fromMap(Map<String, Object?> map) {
    return StudyArticle(
      id: map['id'] as int? ?? 0,
      title: map['title'] as String? ?? 'Untitled Article',
      category: map['category'] as String? ?? 'Study Guide',
      author: map['author'] as String? ?? 'abroad',
      dateLabel: map['date_label'] as String? ?? '',
      summary: map['summary'] as String? ?? '',
      imageAsset: map['image_asset'] as String? ?? 'assets/images/article.png',
      content: map['content'] as String? ?? '',
    );
  }
}
