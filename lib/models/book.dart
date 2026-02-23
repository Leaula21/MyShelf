class Book {
  final String googleBooksId;
  final String title;
  final String? authorName;
  final String? description;
  final String? coverImageUrl;
  final int?    pageCount;
  final int?    publishedYear;
  final double? averageRating;
  final int?    commentCount;

  Book({
    required this.googleBooksId,
    required this.title,
    this.authorName,
    this.description,
    this.coverImageUrl,
    this.pageCount,
    this.publishedYear,
    this.averageRating,
    this.commentCount,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      googleBooksId: json['google_books_id'] ?? '',
      title:         json['title'] ?? '',
      authorName:    json['author_name'],
      description:   json['description'],
      coverImageUrl: json['cover_image_url'],
      pageCount:     json['page_count'],
      publishedYear: json['published_year'],
      averageRating: json['average_rating'] != null
          ? (json['average_rating'] as num).toDouble()
          : null,
      commentCount: json['comment_count'],
    );
  }

  /// Convertit en Map pour passer à BookDetailPage
  Map<String, dynamic> toMap() => {
    'google_books_id': googleBooksId,
    'title':           title,
    'author':          authorName ?? '',
    'coverColor':      null,
    'cover_image_url': coverImageUrl,
    'description':     description,
    'rating':          averageRating,
    'year':            publishedYear?.toString() ?? '',
  };
}
