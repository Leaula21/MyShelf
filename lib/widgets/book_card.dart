import 'package:flutter/material.dart';
import '../pages/book_detail_page.dart';

class BookCard extends StatelessWidget {
  final Map<String, dynamic> book;
  final double width;
  final int? shelfCount;

  const BookCard({
    required this.book,
    this.width = 130,
    this.shelfCount,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final coverUrl = book['cover_image_url'] as String?;
    final title    = book['title']       as String? ?? '';
    final author   = book['author_name'] as String? ?? '';

    final bookMap = {
      'google_books_id': book['google_books_id'],
      'title':           title,
      'author':          author,
      'cover_image_url': coverUrl,
      'year':            book['published_year']?.toString() ?? '',
      'categories':      <String>[],
    };

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailPage(book: bookMap)),
      ),
      child: Container(
        width: width,
        margin: EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: Color(0xFFF5E9D3),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: coverUrl != null
                        ? Image.network(
                            coverUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(Icons.book, size: 40, color: Color(0xFFECC77D).withOpacity(0.4)),
                            ),
                          )
                        : Center(
                            child: Icon(Icons.book, size: 40, color: Color(0xFFECC77D).withOpacity(0.4)),
                          ),
                  ),
                  if (shelfCount != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bookmark, size: 12, color: Color(0xFFECC77D)),
                            SizedBox(width: 4),
                            Text(
                              '$shelfCount',
                              style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2),
            Text(
              author,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
