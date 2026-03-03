import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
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

  List<Map<String, dynamic>> _popularBooks    = [];
  bool                       _loadingPopular  = true;
  List<Map<String, dynamic>> _recommendedBooks = [];
  bool                       _loadingReco      = true;

  @override
  void initState() {
    super.initState();
    _loadPopular();
    _loadRecommendations();
  }

  Future<void> _loadPopular() async {
    try {
      final books = await ApiService.getPopularBooks();
      if (mounted) setState(() { _popularBooks = books; _loadingPopular = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingPopular = false);
    }
  }

  Future<void> _loadRecommendations() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) { if (mounted) setState(() => _loadingReco = false); return; }
      final books = await ApiService.getRecommendations(token);
      if (mounted) setState(() { _recommendedBooks = books; _loadingReco = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingReco = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Construit la query API en combinant texte + filtre catégorie
  // Google Books cherche nativement dans le titre ET l'auteur avec le paramètre q
  String _buildApiQuery(String userText) {
    final text    = userText.trim();
    final subject = _selectedCategoryIndex > 0
        ? _categories[_selectedCategoryIndex]['subject'] as String?
        : null;
    if (subject != null && text.isNotEmpty) return '$text subject:$subject';
    if (subject != null) return 'subject:$subject';
    return text;
  }

  Future<void> _onMoodTap(int index) async {
    setState(() => _selectedMoodIndex = index);
    await _applyFilters();
  }

  void _onCategoryTap(int index) {
    setState(() => _selectedCategoryIndex = index);
    _applyFilters();
  }

  Future<void> _search(String _) async => _applyFilters();

  Future<void> _applyFilters() async {
    final hasMood     = _selectedMoodIndex > 0;
    final hasCategory = _selectedCategoryIndex > 0;
    final searchText  = _searchController.text.trim();

    // Aucun filtre → page normale
    if (!hasMood && !hasCategory && searchText.isEmpty) {
      setState(() { _searchResults = []; _hasSearched = false; _searchError = null; });
      return;
    }

    setState(() { _isSearching = true; _searchError = null; _hasSearched = true; });

    try {
      if (hasMood && (hasCategory || searchText.isNotEmpty)) {
        // Combiné : intersection humeur (DB) ∩ catégorie/texte (Google Books)
        final moodName  = _moods[_selectedMoodIndex];
        final apiQuery  = _buildApiQuery(searchText);
        final moodBooks = await MoodService.getBooksByMood(moodName);
        final moodIds   = moodBooks.map((b) => b['google_books_id'] as String).toSet();
        final apiBooks  = await ApiService.searchBooks(apiQuery);
        final combined  = apiBooks.where((b) => moodIds.contains(b['google_books_id'] as String)).toList();
        setState(() { _searchResults = combined.map((e) => Book.fromJson(e)).toList(); _isSearching = false; });

      } else if (hasMood) {
        // Seulement humeur → DB
        final books = await MoodService.getBooksByMood(_moods[_selectedMoodIndex]);
        setState(() { _searchResults = books.map((e) => Book.fromJson(e)).toList(); _isSearching = false; });

      } else {
        // Seulement catégorie / texte → Google Books
        final apiQuery = _buildApiQuery(searchText);
        if (apiQuery.isEmpty) {
          setState(() { _searchResults = []; _hasSearched = false; _isSearching = false; });
          return;
        }
        final results = await ApiService.searchBooks(apiQuery);
        setState(() { _searchResults = results.map((e) => Book.fromJson(e)).toList(); _isSearching = false; });
      }
    } catch (_) {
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
              SizedBox(height: 20),

              // ── FILTRES (toujours visibles) ──────────────────────
              // Humeurs
              Text("Humeur", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildMoodsGrid(),
              SizedBox(height: 16),

              // Catégories
              Text("Catégories", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildCategoriesList(),
              SizedBox(height: 24),

              // ── RÉSULTATS ou PAGE NORMALE ────────────────────────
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
              ] else ...[
                // Populaires
                _buildSectionTitle('Populaires'),
                SizedBox(height: 16),
                if (_loadingPopular)
                  Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)))
                else if (_popularBooks.isEmpty)
                  Text('Aucun livre populaire pour l\'instant.',
                      style: TextStyle(fontSize: 13, color: Colors.grey[400]))
                else
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _popularBooks.length,
                      itemBuilder: (context, index) => _buildPopularBookCard(_popularBooks[index]),
                    ),
                  ),
                SizedBox(height: 30),

                // Recommandés
                _buildSectionTitle('Recommandés pour vous',
                    subtitle: 'Basé sur les lectures de la communauté'),
                SizedBox(height: 16),
                if (_loadingReco)
                  Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)))
                else if (_recommendedBooks.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Ajoutez des livres à vos étagères pour obtenir des recommandations personnalisées.',
                      style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                    ),
                  )
                else
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _recommendedBooks.length,
                      itemBuilder: (context, index) => _buildPopularBookCard(_recommendedBooks[index]),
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
    final count    = _searchResults.length;
    final s        = count > 1 ? 's' : '';
    final catName  = _selectedCategoryIndex > 0 ? _categories[_selectedCategoryIndex]['name'] as String : null;
    final moodName = _selectedMoodIndex > 0 ? _moods[_selectedMoodIndex] : null;
    final text     = _searchController.text.trim();

    if (moodName != null && catName != null && text.isNotEmpty)
      return '$count livre$s · $moodName + $catName + « $text »';
    if (moodName != null && catName != null)
      return '$count livre$s · humeur « $moodName » dans $catName';
    if (moodName != null && text.isNotEmpty)
      return '$count livre$s · humeur « $moodName » + « $text »';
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

  // ── Titre de section ─────────────────────────────────────────
  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: subtitle != null ? 36 : 22,
          decoration: BoxDecoration(
            color: Color(0xFFECC77D),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            if (subtitle != null) ...[
              SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ],
        ),
      ],
    );
  }

  // ── Carte livre populaire ─────────────────────────────────────────
  Widget _buildPopularBookCard(Map<String, dynamic> book) {
    final coverUrl   = book['cover_image_url'] as String?;
    final title      = book['title'] as String? ?? '';
    final author     = book['author_name'] as String? ?? '';
    final shelfCount = (book['shelf_count'] as num?)?.toInt() ?? 0;

    // Convertit en format attendu par BookDetailPage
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
        width: 140,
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
                        ? Image.network(coverUrl, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(child: Icon(Icons.book, size: 40, color: Color(0xFFECC77D).withOpacity(0.4))))
                        : Center(child: Icon(Icons.book, size: 40, color: Color(0xFFECC77D).withOpacity(0.4))),
                  ),
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bookmark, size: 12, color: Color(0xFFECC77D)),
                          SizedBox(width: 4),
                          Text('$shelfCount', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(title,  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            SizedBox(height: 2),
            Text(author, style: TextStyle(fontSize: 11, color: Colors.grey[600]),    maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
