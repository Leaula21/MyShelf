import 'package:flutter/material.dart';
import 'book_detail_page.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AccueilPage extends StatefulWidget {
  final VoidCallback onGoToBibliotheque;
  final VoidCallback onGoToParcourir;

  AccueilPage({required this.onGoToBibliotheque, required this.onGoToParcourir});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  int  _booksRead    = 0;
  bool _statsLoaded  = false;

  List<Map<String, dynamic>> _recommendedBooks = [];
  bool                       _loadingReco      = true;

  // Objectif mensuel fixe
  static const int _monthlyGoal = 4;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadRecommendations();
  }

  Future<void> _loadStats() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return;
      final stats = await ApiService.getStats(token, 'month');
      if (mounted) {
        setState(() {
          _booksRead   = (stats['books_read'] as num?)?.toInt() ?? 0;
          _statsLoaded = true;
        });
      }
    } catch (_) {}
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

              // Welcome message
              Text(
                "Bienvenue @user",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),

              // Action cards row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onGoToParcourir,
                      child: _buildActionCard(
                        context,
                        title: "Découvrir",
                        subtitle: "Les livres à découvrir",
                        color: Color(0xFFD4A373),
                        icon: Icons.arrow_forward,
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onGoToBibliotheque,
                      child: _buildActionCard(
                        context,
                        title: "Ma bibliothèque",
                        subtitle: "Vos livres, vos listes ...",
                        color: Color(0xFFCDB4A0),
                        icon: Icons.arrow_forward,
                        decorationIcon: Icons.auto_stories,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Reading goal card
              _buildReadingGoalCard(),
              SizedBox(height: 30),

              // Recommendations section
              _buildSectionTitle('Recommandés pour vous',
                  subtitle: 'Basé sur les lectures de la communauté'),
              SizedBox(height: 16),

              if (_loadingReco)
                Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)))
              else if (_recommendedBooks.isEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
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
                    itemBuilder: (context, index) =>
                        _buildRecoCard(_recommendedBooks[index]),
                  ),
                ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    IconData? decorationIcon,
  }) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Decoration icon (background)
          if (decorationIcon != null)
            Positioned(
              right: -10,
              top: -10,
              child: Icon(
                decorationIcon,
                size: 80,
                color: Colors.white.withOpacity(0.2),
              ),
            ),

          // Content
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),

                // Arrow button
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: color == Color(0xFFD4A373) ? Color(0xFFD4A373) : Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingGoalCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE2C5A8), Color(0xFFEDD5BC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -10,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withOpacity(0.15),
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _statsLoaded
                    ? "Vous avez lu $_booksRead livre${_booksRead > 1 ? 's' : ''} ce mois-ci."
                    : "Chargement...",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Objectif de lecture atteint à",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              SizedBox(height: 12),

              // Progress bar with percentage
              Builder(builder: (_) {
                final double progress = (_booksRead / _monthlyGoal).clamp(0.0, 1.0);
                final int percent    = (progress * 100).round();
                return Row(
                  children: [
                    Text(
                      "$percent%",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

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
              Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildRecoCard(Map<String, dynamic> book) {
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
        width: 130,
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: coverUrl != null
                    ? Image.network(coverUrl, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(Icons.book, size: 36, color: Color(0xFFECC77D).withOpacity(0.4))))
                    : Center(child: Icon(Icons.book, size: 36, color: Color(0xFFECC77D).withOpacity(0.4))),
              ),
            ),
            SizedBox(height: 10),
            Text(title,  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            SizedBox(height: 2),
            Text(author, style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
