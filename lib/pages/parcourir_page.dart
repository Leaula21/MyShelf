import 'package:flutter/material.dart';
import 'book_detail_page.dart';

class ParcourirPage extends StatefulWidget {
  @override
  State<ParcourirPage> createState() => _ParcourirPageState();
}

class _ParcourirPageState extends State<ParcourirPage> {
  int _selectedCategoryIndex = 0;
  int _selectedMoodIndex = 0;

  final List<Map<String, dynamic>> _moods = [
    {'name': 'Tous', 'emoji': '📚'},
    {'name': 'Joyeux', 'emoji': '😊'},
    {'name': 'Mélancolique', 'emoji': '😢'},
    {'name': 'Inspiré', 'emoji': '✨'},
    {'name': 'Détendu', 'emoji': '😌'},
    {'name': 'Aventurier', 'emoji': '🌍'},
    {'name': 'Concentré', 'emoji': '🧠'},
    {'name': 'Nostalgique', 'emoji': '💭'},
  ];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Tous', 'icon': Icons.apps},
    {'name': 'Roman', 'icon': Icons.auto_stories},
    {'name': 'Thriller', 'icon': Icons.psychology},
    {'name': 'Science-fiction', 'icon': Icons.rocket_launch},
    {'name': 'Fantasy', 'icon': Icons.castle},
    {'name': 'Biographie', 'icon': Icons.person},
  ];

  final List<Map<String, dynamic>> _popularBooks = [
    {
      'title': 'Dune',
      'author': 'Frank Herbert',
      'rating': 4.8,
      'coverColor': Color(0xFFD4A574),
    },
    {
      'title': '1984',
      'author': 'George Orwell',
      'rating': 4.7,
      'coverColor': Color(0xFF6B8E7A),
    },
    {
      'title': 'Le Petit Prince',
      'author': 'Antoine de Saint-Exupéry',
      'rating': 4.9,
      'coverColor': Color(0xFF7BA3C9),
    },
  ];

  final List<Map<String, dynamic>> _recentBooks = [
    {
      'title': 'Atomic Habits',
      'author': 'James Clear',
      'coverColor': Color(0xFFE8A38C),
    },
    {
      'title': 'The Midnight Library',
      'author': 'Matt Haig',
      'coverColor': Color(0xFF9B8AC4),
    },
    {
      'title': 'Project Hail Mary',
      'author': 'Andy Weir',
      'coverColor': Color(0xFF5B8DC9),
    },
    {
      'title': 'Klara and the Sun',
      'author': 'Kazuo Ishiguro',
      'coverColor': Color(0xFFECC77D),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Text(
                  "MyShelf",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Title
              Text(
                "Parcourir",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                "Découvrez de nouveaux livres à ajouter\nà votre bibliothèque",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              SizedBox(height: 20),

              // Search bar
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un livre, un auteur...',
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.grey[400],
                    ),
                    suffixIcon: Icon(
                      Icons.tune,
                      color: Colors.grey[400],
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Moods filter
             // Moods filter
Text(
  "Humeur",
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  ),
),
SizedBox(height: 12),
SizedBox(
  height: 190,
  child: GridView.builder(
    scrollDirection: Axis.horizontal,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.05,
    ),
    itemCount: _moods.length,
    itemBuilder: (context, index) {
      bool isSelected = _selectedMoodIndex == index;
      
      // Couleurs pastels pour chaque humeur
      final colors = [
        Color(0xFF6B8DB8), // Bleu
        Color(0xFFECC77D), // Jaune
        Color(0xFF8DC9A3), // Vert
        Color(0xFFDDA8CF), // Violet
        Color(0xFFE8A38C), // Corail
        Color(0xFFB8A8E8), // Lavande
        Color(0xFFA8D8E8), // Bleu clair
        Color(0xFFD4A574), // Beige
      ];
      
      // Icônes pour chaque humeur
      final icons = [
        Icons.apps,
        Icons.sentiment_satisfied_alt,
        Icons.sentiment_dissatisfied,
        Icons.auto_awesome,
        Icons.self_improvement,
        Icons.explore,
        Icons.psychology,
        Icons.cloud,
      ];
      
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedMoodIndex = index;
          });
        },
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isSelected 
                    ? colors[index].withOpacity(0.9)
                    : colors[index].withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icons[index],
                color: isSelected ? Colors.white : colors[index],
                size: 28,
              ),
            ),
            SizedBox(height: 6),
            Text(
              _moods[index]['name'],
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: isSelected
                    ? Colors.black87
                    : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    },
  ),
),
SizedBox(height: 20),

              // Categories
              Text(
                "Catégories",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Container(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    bool isSelected = _selectedCategoryIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 10),
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Color(0xFFECC77D)
                              : Color(0xFFF5E9D3),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _categories[index]['icon'],
                              size: 18,
                              color: isSelected
                                  ? Colors.white
                                  : Color(0xFF8B7355),
                            ),
                            SizedBox(width: 8),
                            Text(
                              _categories[index]['name'],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : Color(0xFF8B7355),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 30),

              // Popular section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Populaires",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Voir tout",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFE8A38C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Container(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _popularBooks.length,
                  itemBuilder: (context, index) {
                    return _buildPopularBookCard(_popularBooks[index]);
                  },
                ),
              ),
              SizedBox(height: 30),

              // Recent section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Ajoutés récemment",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Voir tout",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFE8A38C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ..._recentBooks.map((book) => _buildRecentBookCard(book)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularBookCard(Map<String, dynamic> book) {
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
      width: 140,
      margin: EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book cover
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: book['coverColor'],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    Icons.book,
                    size: 40,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                // Rating badge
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
                        Icon(Icons.star, size: 12, color: Color(0xFFECC77D)),
                        SizedBox(width: 4),
                        Text(
                          book['rating'].toString(),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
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
            book['title'],
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),
          Text(
            book['author'],
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildRecentBookCard(Map<String, dynamic> book) {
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
          // Book cover
          Container(
            width: 60,
            height: 80,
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
          // Book info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book['title'],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  book['author'],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          // Add button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFFF5E9D3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add,
              color: Color(0xFFECC77D),
              size: 22,
            ),
          ),
        ],
      ),
      ),
    );
  }
}
