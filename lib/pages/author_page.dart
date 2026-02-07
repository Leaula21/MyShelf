import 'package:flutter/material.dart';
import 'book_detail_page.dart';

class AuthorPage extends StatelessWidget {
  final String authorName;

  const AuthorPage({required this.authorName});

  // Livres simulés par auteur
  static final Map<String, List<Map<String, dynamic>>> _authorBooks = {
    'Paulo Coelho': [
      {
        'title': 'The Alchemist',
        'year': '1988',
        'coverColor': Color(0xFFB8C5A3),
        'rating': 4.8,
      },
      {
        'title': 'Brida',
        'year': '1990',
        'coverColor': Color(0xFF9B8AC4),
        'rating': 4.2,
      },
      {
        'title': 'Veronika Decides to Die',
        'year': '1998',
        'coverColor': Color(0xFFE8A38C),
        'rating': 4.3,
      },
    ],
    'Dan Brown': [
      {
        'title': 'The Da Vinci Code',
        'year': '2003',
        'coverColor': Color(0xFFC94444),
        'rating': 4.5,
      },
      {
        'title': 'Angels & Demons',
        'year': '2000',
        'coverColor': Color(0xFF5B8DC9),
        'rating': 4.4,
      },
      {
        'title': 'Inferno',
        'year': '2013',
        'coverColor': Color(0xFFD4A574),
        'rating': 4.1,
      },
    ],
    'Napoleon Hill': [
      {
        'title': 'Think And Grow Rich',
        'year': '1937',
        'coverColor': Color(0xFF5B8DC9),
        'rating': 4.6,
      },
      {
        'title': 'Outwitting the Devil',
        'year': '2011',
        'coverColor': Color(0xFF6B8E7A),
        'rating': 4.3,
      },
    ],
    'Frank Herbert': [
      {
        'title': 'Dune',
        'year': '1965',
        'coverColor': Color(0xFFD4A574),
        'rating': 4.8,
      },
      {
        'title': 'Dune Messiah',
        'year': '1969',
        'coverColor': Color(0xFF8B7355),
        'rating': 4.4,
      },
      {
        'title': 'Children of Dune',
        'year': '1976',
        'coverColor': Color(0xFFB8A8E8),
        'rating': 4.3,
      },
    ],
    'George Orwell': [
      {
        'title': '1984',
        'year': '1949',
        'coverColor': Color(0xFF6B8E7A),
        'rating': 4.7,
      },
      {
        'title': 'Animal Farm',
        'year': '1945',
        'coverColor': Color(0xFFE8A38C),
        'rating': 4.6,
      },
    ],
    'Antoine de Saint-Exupéry': [
      {
        'title': 'Le Petit Prince',
        'year': '1943',
        'coverColor': Color(0xFF7BA3C9),
        'rating': 4.9,
      },
      {
        'title': 'Vol de nuit',
        'year': '1931',
        'coverColor': Color(0xFF5B8DC9),
        'rating': 4.4,
      },
    ],
    'James Clear': [
      {
        'title': 'Atomic Habits',
        'year': '2018',
        'coverColor': Color(0xFFE8A38C),
        'rating': 4.7,
      },
    ],
    'Matt Haig': [
      {
        'title': 'The Midnight Library',
        'year': '2020',
        'coverColor': Color(0xFF9B8AC4),
        'rating': 4.5,
      },
      {
        'title': 'The Humans',
        'year': '2013',
        'coverColor': Color(0xFF7BA3C9),
        'rating': 4.3,
      },
    ],
    'Andy Weir': [
      {
        'title': 'Project Hail Mary',
        'year': '2021',
        'coverColor': Color(0xFF5B8DC9),
        'rating': 4.7,
      },
      {
        'title': 'The Martian',
        'year': '2011',
        'coverColor': Color(0xFFE8A38C),
        'rating': 4.8,
      },
    ],
    'Kazuo Ishiguro': [
      {
        'title': 'Klara and the Sun',
        'year': '2021',
        'coverColor': Color(0xFFECC77D),
        'rating': 4.4,
      },
      {
        'title': 'Never Let Me Go',
        'year': '2005',
        'coverColor': Color(0xFF8DC9A3),
        'rating': 4.5,
      },
    ],
  };

  List<Map<String, dynamic>> _getBooksForAuthor() {
    if (_authorBooks.containsKey(authorName)) {
      return _authorBooks[authorName]!.map((book) {
        return {...book, 'author': authorName};
      }).toList();
    }
    // Livres par défaut si l'auteur n'est pas dans la liste
    return [
      {
        'title': 'Oeuvre principale',
        'author': authorName,
        'year': '2020',
        'coverColor': Color(0xFFECC77D),
        'rating': 4.5,
      },
      {
        'title': 'Second ouvrage',
        'author': authorName,
        'year': '2022',
        'coverColor': Color(0xFFE8A38C), 
        'rating': 4.2,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final books = _getBooksForAuthor();

    return Scaffold(
      backgroundColor: Color(0xFFFDF5EC),
      appBar: AppBar(
        backgroundColor: Color(0xFFFDF5EC),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          "MyShelf",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: 20),

              // Author avatar
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Color(0xFFE8A38C),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  size: 55,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 16),

              // Author name
              Text(
                authorName,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),

              // Author description
              Text(
                "Auteur de ${books.length} livre${books.length > 1 ? 's' : ''}",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 24),

              // Stats
              Container(
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat("${books.length}", "Livres"),
                    Container(width: 1, height: 36, color: Colors.grey[200]),
                    _buildStat(
                      books.isNotEmpty
                          ? (books.map((b) => (b['rating'] as num).toDouble()).reduce((a, b) => a + b) / books.length).toStringAsFixed(1)
                          : '-',
                      "Note moyenne",
                    ),
                    Container(width: 1, height: 36, color: Colors.grey[200]),
                    _buildStat(
                      books.isNotEmpty ? books.first['year'] : '-',
                      "1ère publication",
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Books section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Ses livres",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Books list
              ...books.map((book) => _buildBookCard(context, book)).toList(),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFECC77D),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildBookCard(BuildContext context, Map<String, dynamic> book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailPage(book: book),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Cover
            Container(
              width: 60,
              height: 85,
              decoration: BoxDecoration(
                color: book['coverColor'],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  Icons.book,
                  size: 24,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
            ),
            SizedBox(width: 16),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    book['year'] ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (book['rating'] != null) ...[
                    SizedBox(height: 8),
                    Row(
                      children: [
                        ...List.generate(5, (i) {
                          return Icon(
                            i < (book['rating'] as num).round()
                                ? Icons.star
                                : Icons.star_border,
                            color: Color(0xFFECC77D),
                            size: 16,
                          );
                        }),
                        SizedBox(width: 6),
                        Text(
                          book['rating'].toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
