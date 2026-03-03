import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/mood_service.dart';
import 'book_detail_page.dart';

class ParcourirPage extends StatefulWidget {
  @override
  State<ParcourirPage> createState() => _ParcourirPageState();
}

class _ParcourirPageState extends State<ParcourirPage> {
  int _selectedCategoryIndex = 0;
  int _selectedMoodIndex     = 0;

  final TextEditingController _searchController = TextEditingController();

  // État de la recherche
  List<Book> _searchResults  = [];
  bool       _isSearching    = false;
  bool       _hasSearched    = false;
  String?    _searchError;

  final List<String> _moods = [
    'Tous',
    ...MoodService.moodNames,
  ];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Tous',             'icon': Icons.apps},
    {'name': 'Fiction',          'icon': Icons.auto_stories,   'subject': 'Fiction'},
    {'name': 'Romance',          'icon': Icons.favorite,       'subject': 'Romance'},
    {'name': 'Thriller',         'icon': Icons.psychology,     'subject': 'Thriller'},
    {'name': 'Mystery',          'icon': Icons.search,         'subject': 'Mystery'},
    {'name': 'Science Fiction',  'icon': Icons.rocket_launch,  'subject': 'Science Fiction'},
    {'name': 'Fantasy',          'icon': Icons.castle,         'subject': 'Fantasy'},
    {'name': 'Horror',           'icon': Icons.nights_stay,    'subject': 'Horror'},
    {'name': 'Biography',        'icon': Icons.person,         'subject': 'Biography'},
    {'name': 'History',          'icon': Icons.history_edu,    'subject': 'History'},
    {'name': 'Comics',           'icon': Icons.draw,           'subject': 'Comics'},
    {'name': 'Juvenile Fiction', 'icon': Icons.child_care,     'subject': 'Juvenile Fiction'},
  ];

  // Livres populaires statiques (en attendant un vrai endpoint)
  final List<Map<String, dynamic>> _popularBooks = [
    {'title': 'Dune',          'author': 'Frank Herbert',              'rating': 4.8, 'coverColor': Color(0xFFD4A574)},
    {'title': '1984',          'author': 'George Orwell',              'rating': 4.7, 'coverColor': Color(0xFF6B8E7A)},
    {'title': 'Le Petit Prince','author': 'Antoine de Saint-Exupéry', 'rating': 4.9, 'coverColor': Color(0xFF7BA3C9)},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Construit la query API en combinant texte + filtre catégorie
  String _buildApiQuery(String userText) {
    final subject = _selectedCategoryIndex > 0
        ? _categories[_selectedCategoryIndex]['subject'] as String?
        : null;
    if (subject != null && userText.trim().isNotEmpty) return '${userText.trim()} subject:$subject';
    if (subject != null) return 'subject:$subject';
    return userText.trim();
  }

  Future<void> _onMoodTap(int index) async {
    setState(() => _selectedMoodIndex = index);
    if (index == 0) {
      // "Tous" — on remet la page normale
      setState(() { _searchResults = []; _hasSearched = false; _searchError = null; });
      return;
    }
    final moodName = _moods[index];
    setState(() { _isSearching = true; _searchError = null; _hasSearched = true; });
    try {
      final books = await MoodService.getBooksByMood(moodName);
      setState(() {
        _searchResults = books.map((e) => Book.fromJson(e)).toList();
        _isSearching   = false;
      });
    } catch (_) {
      setState(() { _isSearching = false; _searchError = 'Impossible de charger les résultats.'; });
    }
  }

  void _onCategoryTap(int index) {
    setState(() => _selectedCategoryIndex = index);
    final searchText = _searchController.text.trim();
    if (index == 0 && searchText.isEmpty) {
      setState(() { _searchResults = []; _hasSearched = false; _searchError = null; });
      return;
    }
    _search(searchText);
  }

  Future<void> _search(String query) async {
    final apiQuery = _buildApiQuery(query);

    if (apiQuery.isEmpty) {
      setState(() { _searchResults = []; _hasSearched = false; _searchError = null; });
      return;
    }

    setState(() { _isSearching = true; _searchError = null; _hasSearched = true; });

    try {
      final results = await ApiService.searchBooks(apiQuery);
      setState(() {
        _searchResults = results.map((e) => Book.fromJson(e)).toList();
        _isSearching   = false;
      });
    } catch (e) {
      setState(() { _isSearching = false; _searchError = 'Impossible de charger les résultats.'; });
    }
  }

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
              Text("Parcourir", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                "Découvrez de nouveaux livres à ajouter\nà votre bibliothèque",
                style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
              ),
              SizedBox(height: 20),

              // Barre de recherche
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
                ),
                child: TextField(
                  controller: _searchController,
                  onSubmitted: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un livre, un auteur...',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close, color: Colors.grey[400]),
                            onPressed: () {
                              _searchController.clear();
                              _search(''); // relance avec catégorie seule si une est sélectionnée
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                  onChanged: (value) => setState(() {}), // pour afficher/cacher la croix
                ),
              ),
              SizedBox(height: 24),

              // ── RÉSULTATS DE RECHERCHE ──────────────────────────
              if (_hasSearched) ...[
                if (_isSearching)
                  Center(child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(color: Color(0xFFECC77D)),
                  ))
                else if (_searchError != null)
                  _buildErrorState()
                else if (_searchResults.isEmpty)
                  _buildEmptyState()
                else
                  _buildSearchResults(),
              ]

              // ── PAGE NORMALE (pas de recherche) ─────────────────
              else ...[
                // Humeurs
                Text("Humeur", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                _buildMoodsGrid(),
                SizedBox(height: 20),

                // Catégories
                Text("Catégories", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                _buildCategoriesList(),
                SizedBox(height: 30),

                // Populaires
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Populaires", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("Voir tout", style: TextStyle(fontSize: 14, color: Color(0xFFE8A38C), fontWeight: FontWeight.w500)),
                  ],
                ),
                SizedBox(height: 16),
                Container(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _popularBooks.length,
                    itemBuilder: (context, index) => _buildPopularBookCard(_popularBooks[index]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _buildResultsLabel() {
    final count   = _searchResults.length;
    final s       = count > 1 ? 's' : '';
    final catName = _selectedCategoryIndex > 0
        ? _categories[_selectedCategoryIndex]['name'] as String : null;
    final moodName = _selectedMoodIndex > 0
        ? _moods[_selectedMoodIndex] : null;
    final text    = _searchController.text.trim();

    if (moodName != null) return '$count livre$s avec humeur « $moodName »';
    if (catName != null && text.isNotEmpty) return '$count résultat$s pour « $text » dans $catName';
    if (catName != null) return '$count résultat$s dans $catName';
    return '$count résultat$s pour « $text »';
  }

  // ── Résultats de recherche ───────────────────────────────────
  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _buildResultsLabel(),
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        SizedBox(height: 16),
        ...(_searchResults.map((book) => _buildSearchResultCard(book)).toList()),
      ],
    );
  }

  Widget _buildSearchResultCard(Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookDetailPage(book: book.toMap())),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Couverture
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.coverImageUrl != null
                  ? Image.network(
                      book.coverImageUrl!,
                      width: 60, height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _coverFallback(),
                    )
                  : _coverFallback(),
            ),
            SizedBox(width: 16),
            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    book.authorName ?? '',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  if (book.publishedYear != null) ...[
                    SizedBox(height: 4),
                    Text(
                      '${book.publishedYear}${book.pageCount != null ? ' · ${book.pageCount} pages' : ''}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }

  Widget _coverFallback() {
    return Container(
      width: 60, height: 80,
      decoration: BoxDecoration(color: Color(0xFFF5E9D3), borderRadius: BorderRadius.circular(8)),
      child: Icon(Icons.book, color: Color(0xFFECC77D), size: 28),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text("Aucun résultat", style: TextStyle(fontSize: 16, color: Colors.grey[500])),
            SizedBox(height: 8),
            Text("Essayez avec un autre titre ou auteur", style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.wifi_off, size: 60, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(_searchError!, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _search(_searchController.text),
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFECC77D), elevation: 0),
              child: Text("Réessayer", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Humeurs grid ────────────────────────────────────────────
  Widget _buildMoodsGrid() {
    final colors = [
      Color(0xFF6B8DB8), Color(0xFFECC77D), Color(0xFF7BA3C9), Color(0xFF9B8AC4),
      Color(0xFF8DC9A3), Color(0xFFD4A374), Color(0xFF6B8DB8), Color(0xFFDDA8CF),
      Color(0xFFE8849C),
    ];
    final icons = [
      Icons.apps, Icons.wb_sunny, Icons.water_drop,
      Icons.lightbulb_outline, Icons.spa, Icons.explore,
      Icons.psychology, Icons.hourglass_empty, Icons.favorite,
    ];

    return SizedBox(
      height: 190,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.05,
        ),
        itemCount: _moods.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedMoodIndex == index;
          return GestureDetector(
            onTap: () => _onMoodTap(index),
            child: Column(
              children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: isSelected ? colors[index].withOpacity(0.9) : colors[index].withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icons[index], color: isSelected ? Colors.white : colors[index], size: 28),
                ),
                SizedBox(height: 6),
                Text(
                  _moods[index],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.black87 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Catégories list ─────────────────────────────────────────
  Widget _buildCategoriesList() {
    return Container(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () => _onCategoryTap(index),
            child: Container(
              margin: EdgeInsets.only(right: 10),
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? Color(0xFFECC77D) : Color(0xFFF5E9D3),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(_categories[index]['icon'], size: 18, color: isSelected ? Colors.white : Color(0xFF8B7355)),
                  SizedBox(width: 8),
                  Text(
                    _categories[index]['name'],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : Color(0xFF8B7355),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Carte livre populaire ────────────────────────────────────
  Widget _buildPopularBookCard(Map<String, dynamic> book) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
      ),
      child: Container(
        width: 140,
        margin: EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: book['coverColor'],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Stack(
                children: [
                  Center(child: Icon(Icons.book, size: 40, color: Colors.white.withOpacity(0.3))),
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 12, color: Color(0xFFECC77D)),
                          SizedBox(width: 4),
                          Text(book['rating'].toString(), style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(book['title'], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            SizedBox(height: 2),
            Text(book['author'], style: TextStyle(fontSize: 11, color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
