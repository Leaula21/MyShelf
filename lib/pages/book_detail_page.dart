import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../services/shelf_service.dart';
import '../services/comment_service.dart';
import '../services/auth_service.dart';
import '../services/mood_service.dart';
import 'author_page.dart';

class BookDetailPage extends StatefulWidget {
  final Map<String, dynamic> book;
  const BookDetailPage({required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  int?   _bookDbId;
  int?   _currentUserId;
  int    _shelfCount         = 0;
  double _averageRating      = 0.0;
  String? _dominantMood;
  String? _userVote;
  int     _totalMoodVotes    = 0;
  bool    _isVoting          = false;
  List<Map<String, dynamic>> _comments       = [];
  bool                       _isLoadingComments = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Récupérer l'utilisateur courant
    final user = await AuthService.getCurrentUser();
    if (user != null && mounted) {
      setState(() => _currentUserId = user['id'] as int?);
    }

    // Sauvegarder le livre en BDD pour avoir son ID interne
    final googleBooksId = widget.book['google_books_id'] as String?;
    if (googleBooksId == null || googleBooksId.isEmpty) {
      if (mounted) setState(() => _isLoadingComments = false);
      return;
    }

    try {
      final bookId = await ShelfService.saveBook(widget.book);
      if (!mounted) return;
      setState(() => _bookDbId = bookId);

      final googleBooksId = widget.book['google_books_id'] as String;
      final count = await ApiService.getBookShelfCount(googleBooksId);
      if (mounted) setState(() => _shelfCount = count);

      final moodData = await MoodService.getMood(googleBooksId);
      if (mounted) {
        setState(() {
          _dominantMood   = moodData['dominant_mood'] as String?;
          _userVote       = moodData['user_vote']     as String?;
          _totalMoodVotes = (moodData['total'] as num?)?.toInt() ?? 0;
        });
      }

      await _loadComments(bookId);
    } catch (_) {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  Future<void> _loadComments(int bookId) async {
    setState(() => _isLoadingComments = true);
    try {
      final comments = await CommentService.getComments(bookId);
      if (mounted) {
        final rated = comments.where((c) => c['rating'] != null).toList();
        final avg   = rated.isEmpty
            ? 0.0
            : rated.map((c) => (c['rating'] as num).toDouble()).reduce((a, b) => a + b) / rated.length;
        setState(() {
          _comments      = comments;
          _averageRating = double.parse(avg.toStringAsFixed(1));
          _isLoadingComments = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  Future<void> _deleteComment(String commentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Supprimer le commentaire'),
        content: Text('Voulez-vous vraiment supprimer ce commentaire ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer', style: TextStyle(color: Color(0xFFE8A38C))),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await CommentService.deleteComment(commentId);
      if (mounted) setState(() => _comments.removeWhere((c) => c['id'].toString() == commentId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression')),
        );
      }
    }
  }

  Future<void> _voteMood(String mood) async {
    if (_isVoting) return;
    final googleBooksId = widget.book['google_books_id'] as String? ?? '';
    if (googleBooksId.isEmpty) return;
    setState(() => _isVoting = true);
    try {
      final data = await MoodService.vote(googleBooksId, mood);
      if (mounted) setState(() {
        _dominantMood   = data['dominant_mood'] as String?;
        _userVote       = data['user_vote']     as String?;
        _totalMoodVotes = (data['total'] as num?)?.toInt() ?? 0;
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de voter pour le moment')),
      );
    } finally {
      if (mounted) setState(() => _isVoting = false);
    }
  }

  void _showShelfModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFDF5EC),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => ShelfModal(book: widget.book),
    );
  }

  void _showCommentModal(BuildContext context, {Map<String, dynamic>? existingComment}) {
    if (_bookDbId == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFFFDF5EC),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => CommentModal(
        bookDbId: _bookDbId!,
        existingComment: existingComment,
      ),
    ).then((_) {
      if (_bookDbId != null) _loadComments(_bookDbId!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color   coverColor    = widget.book['coverColor'] ?? Colors.grey[300]!;
    final String  title         = widget.book['title'] ?? '';
    final String  author        = widget.book['author'] ?? '';
    final String  year          = widget.book['year'] ?? '';
    final String? coverImageUrl = widget.book['cover_image_url'] as String?;
    final String? description   = widget.book['description'] as String?;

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
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: 2, color: Colors.black87),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: 20),

              // Couverture
              Container(
                width: 200, height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: Offset(0, 10))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: coverImageUrl != null
                      ? Image.network(
                          coverImageUrl,
                          width: 200, height: 280, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _coverFallback(coverColor),
                        )
                      : _coverFallback(coverColor),
                ),
              ),
              SizedBox(height: 24),

              // Titre & Auteur
              Text(
                title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AuthorPage(authorName: author)),
                ),
                child: Text(
                  year.isNotEmpty ? '$author - $year' : author,
                  style: TextStyle(
                    fontSize: 14, color: Color(0xFFE8A38C),
                    decoration: TextDecoration.underline, decorationColor: Color(0xFFE8A38C),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 12),

              // Tags : catégorie + humeur dominante
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  if ((widget.book['categories'] as List?)?.isNotEmpty == true)
                    _buildTag(
                      (widget.book['categories'] as List).first.toString(),
                      Color(0xFF9DC4C3),
                    ),
                  if (_dominantMood != null)
                    Builder(builder: (_) {
                      final idx  = MoodService.moodNames.indexOf(_dominantMood!);
                      final col  = idx >= 0 ? _moodColors[idx] : Color(0xFFECC77D);
                      final icon = idx >= 0 ? _moodIcons[idx] : Icons.mood;
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 13, color: Colors.white),
                            SizedBox(width: 5),
                            Text(
                              _dominantMood!,
                              style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
              SizedBox(height: 12),

              // Note moyenne
              if (!_isLoadingComments)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ...List.generate(5, (i) {
                      if (i < _averageRating.floor()) {
                        return Icon(Icons.star, color: Color(0xFFECC77D), size: 18);
                      } else if (i < _averageRating && _averageRating - i >= 0.5) {
                        return Icon(Icons.star_half, color: Color(0xFFECC77D), size: 18);
                      } else {
                        return Icon(Icons.star_border, color: Color(0xFFECC77D), size: 18);
                      }
                    }),
                    SizedBox(width: 6),
                    Text(
                      _averageRating > 0
                          ? '$_averageRating (${_comments.length} note${_comments.length > 1 ? 's' : ''})'
                          : 'Pas encore noté',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              SizedBox(height: 16),

              // Description
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  description ?? 'Aucune description disponible.',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.5),
                ),
              ),
              SizedBox(height: 20),

              // Stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat(_comments.length.toString(), 'Commentaires'),
                  _buildStat('$_shelfCount', 'En étagères'),
                  _buildAddButton(context),
                ],
              ),
              SizedBox(height: 24),

              // Section vote humeur
              _buildMoodSection(),
              SizedBox(height: 24),

              // En-tête section commentaires
              Builder(builder: (_) {
                final userComment = _currentUserId == null ? null
                    : _comments.cast<Map<String, dynamic>>()
                        .where((c) => c['user_id'] == _currentUserId)
                        .fold<Map<String, dynamic>?>(null, (acc, c) => acc ?? c);
                final hasComment = userComment != null;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hasComment ? 'Modifier ma note' : 'Rédiger un commentaire',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit, size: 20, color: Color(0xFFECC77D)),
                      onPressed: _bookDbId != null
                          ? () => _showCommentModal(context, existingComment: userComment)
                          : null,
                    ),
                  ],
                );
              }),
              SizedBox(height: 16),

              // Liste commentaires
              if (_isLoadingComments)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(color: Color(0xFFECC77D)),
                  ),
                )
              else if (_comments.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Aucun commentaire pour l\'instant.\nSoyez le premier à donner votre avis !',
                      style: TextStyle(color: Colors.grey[400], fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ..._comments.map((c) => Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _buildCommentCard(context, c),
                )).toList(),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  // ── Widgets helpers ──────────────────────────────────────────

  Widget _coverFallback(Color color) {
    return Container(
      width: 200, height: 280,
      color: color,
      child: Icon(Icons.book, size: 60, color: Colors.white.withOpacity(0.4)),
    );
  }

  Widget _buildTags(dynamic rawCategories) {
    final List<String> categories = (rawCategories as List<dynamic>?)
            ?.map((e) => e.toString())
            .take(3) // max 3 tags affichés
            .toList() ??
        [];

    if (categories.isEmpty) return SizedBox.shrink();

    final List<Color> tagColors = [
      Color(0xFF9DC4C3),
      Color(0xFFE8A38C),
      Color(0xFFECC77D),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: categories.asMap().entries.map((entry) {
        return _buildTag(entry.value, tagColors[entry.key % tagColors.length]);
      }).toList(),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
    );
  }

  static const List<Color> _moodColors = [
    Color(0xFFECC77D), // Joyeux      — doré
    Color(0xFF7BA3C9), // Mélancolique — bleu
    Color(0xFF9B8AC4), // Inspiré      — violet
    Color(0xFF8DC9A3), // Détendu      — vert
    Color(0xFFD4A374), // Aventurier   — ocre
    Color(0xFF6B8DB8), // Concentré    — bleu foncé
    Color(0xFFDDA8CF), // Nostalgique  — rose
    Color(0xFFE8849C), // Romantique   — rouge rosé
  ];

  static const List<IconData> _moodIcons = [
    Icons.wb_sunny,          // Joyeux
    Icons.water_drop,        // Mélancolique
    Icons.lightbulb_outline, // Inspiré
    Icons.spa,               // Détendu
    Icons.explore,           // Aventurier
    Icons.psychology,        // Concentré
    Icons.hourglass_empty,   // Nostalgique
    Icons.favorite,          // Romantique
  ];

  Widget _buildMoodSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Text(
            'Quelle humeur ce livre vous donne ?',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
          ),

          // Humeur dominante
          SizedBox(height: 12),
          Builder(builder: (_) {
            if (_dominantMood == null) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.how_to_vote_outlined, size: 20, color: Colors.grey[300]),
                    SizedBox(width: 10),
                    Text(
                      'Soyez le premier à voter !',
                      style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                    ),
                  ],
                ),
              );
            }
            final idx  = MoodService.moodNames.indexOf(_dominantMood!);
            final col  = idx >= 0 ? _moodColors[idx] : Color(0xFFECC77D);
            final icon = idx >= 0 ? _moodIcons[idx] : Icons.mood;
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: col.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: col.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: col,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 26, color: Colors.white),
                  ),
                  SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Humeur dominante',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                      SizedBox(height: 2),
                      Text(
                        _dominantMood!,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: col),
                      ),
                      Text(
                        '$_totalMoodVotes vote${_totalMoodVotes > 1 ? 's' : ''} de la communauté',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: 16),

          // Grille des humeurs
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: MoodService.moodNames.length,
            itemBuilder: (_, i) {
              final moodName = MoodService.moodNames[i];
              final color    = _moodColors[i];
              final isVoted  = _userVote == moodName;
              return GestureDetector(
                onTap: _isVoting ? null : () => _voteMood(moodName),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isVoted ? color : color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isVoted
                        ? [BoxShadow(color: color.withOpacity(0.35), blurRadius: 8, offset: Offset(0, 3))]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _moodIcons[i],
                        size: 26,
                        color: isVoted ? Colors.white : color.withOpacity(0.85),
                      ),
                      SizedBox(height: 6),
                      Text(
                        moodName,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isVoted ? FontWeight.w700 : FontWeight.w500,
                          color: isVoted ? Colors.white : color.withOpacity(0.85),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFECC77D))),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showShelfModal(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(color: Color(0xFFECC77D), borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Icon(Icons.add, color: Colors.white, size: 18),
            SizedBox(width: 4),
            Text('Ajouter', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentCard(BuildContext context, Map<String, dynamic> comment) {
    final String username = comment['username'] as String? ?? 'Anonyme';
    final int    rating   = (comment['rating'] as num?)?.toInt() ?? 0;
    final String content  = comment['content'] as String? ?? '';
    final bool   isOwn    = _currentUserId != null && comment['user_id'] == _currentUserId;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFF5E9D3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFE8A38C),
                child: Text(username[0].toUpperCase(),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              SizedBox(width: 8),
              Text(username,
                  style: TextStyle(
                    fontSize: 12, color: Color(0xFFE8A38C), fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline, decorationColor: Color(0xFFE8A38C),
                  )),
              Spacer(),
              ...List.generate(5, (i) => Icon(
                i < rating ? Icons.star : Icons.star_border,
                color: Color(0xFFE8A38C), size: 14,
              )),
              if (isOwn) ...[
                SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showCommentModal(context, existingComment: comment),
                  child: Icon(Icons.edit, size: 16, color: Colors.grey[500]),
                ),
                SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _deleteComment(comment['id'].toString()),
                  child: Icon(Icons.delete_outline, size: 16, color: Color(0xFFE8A38C)),
                ),
              ],
            ],
          ),
          SizedBox(height: 12),
          Text(content, style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, Icons.home,         'Accueil',      0),
            _buildNavItem(context, Icons.search,       'Parcourir',    1),
            _buildNavItem(context, Icons.library_books,'Bibliothèque', 2),
            _buildNavItem(context, Icons.people,       'Communauté',   3),
            _buildNavItem(context, Icons.person,       'Profil',       4),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, int index) {
    return InkWell(
      onTap: () => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomePage(initialIndex: index)),
        (route) => false,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.grey[400], size: 24),
          SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[400])),
        ],
      ),
    );
  }
}

// ── Modal ajout à une étagère ────────────────────────────────

class ShelfModal extends StatefulWidget {
  final Map<String, dynamic> book;
  const ShelfModal({required this.book});

  @override
  State<ShelfModal> createState() => _ShelfModalState();
}

class _ShelfModalState extends State<ShelfModal> {
  List<Map<String, dynamic>> _shelves = [];
  bool _isLoading = true;
  bool _isSaving  = false;

  static const Map<String, String>   _statusForName = {
    'À lire':   'to_read',
    'En cours': 'reading',
    'Terminé':  'read',
    'Terminés': 'read',
  };
  static const Map<String, IconData> _iconForName = {
    'À lire':   Icons.auto_stories,
    'En cours': Icons.menu_book,
    'Terminé':  Icons.check_circle,
    'Terminés': Icons.check_circle,
  };
  static const Map<String, Color> _colorForName = {
    'À lire':   Color(0xFFECC77D),
    'En cours': Color(0xFF7BA3C9),
    'Terminé':  Color(0xFF8DC9A3),
    'Terminés': Color(0xFF8DC9A3),
  };

  @override
  void initState() {
    super.initState();
    _loadShelves();
  }

  Future<void> _loadShelves() async {
    try {
      final shelves = await ShelfService.getShelves();
      if (mounted) setState(() { _shelves = shelves; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addToShelf(Map<String, dynamic> shelf) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final shelfId   = shelf['id'] as int;
      final shelfName = shelf['name'] as String;
      final status    = _statusForName[shelfName] ?? 'to_read';

      final bookId = await ShelfService.saveBook(widget.book);
      await ShelfService.addBookToShelf(shelfId, bookId, status);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ajouté à "$shelfName" !'),
            backgroundColor: Color(0xFFECC77D),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'ajout')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          SizedBox(height: 20),
          Text('Ajouter à une étagère',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          SizedBox(height: 24),
          if (_isLoading || _isSaving)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(color: Color(0xFFECC77D)),
              ),
            )
          else if (_shelves.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Aucune étagère disponible', style: TextStyle(color: Colors.grey)),
            )
          else
            ..._shelves.map((shelf) {
              final name  = shelf['name'] as String;
              final color = _colorForName[name]  ?? Color(0xFFD4A373);
              final icon  = _iconForName[name]   ?? Icons.bookmark;
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => _addToShelf(shelf),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(25)),
                          child: Icon(icon, color: Colors.white, size: 24),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Text(name,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ── Modal commentaire (création + modification) ──────────────

class CommentModal extends StatefulWidget {
  final int                    bookDbId;
  final Map<String, dynamic>?  existingComment;

  const CommentModal({required this.bookDbId, this.existingComment});

  @override
  State<CommentModal> createState() => _CommentModalState();
}

class _CommentModalState extends State<CommentModal> {
  late int                    _selectedRating;
  late TextEditingController  _controller;
  bool                        _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedRating = (widget.existingComment?['rating'] as num?)?.toInt() ?? 0;
    _controller = TextEditingController(
      text: widget.existingComment?['content'] as String? ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez sélectionner une note')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      if (widget.existingComment != null) {
        await CommentService.updateComment(
          commentId: widget.existingComment!['id'].toString(),
          rating:    _selectedRating,
          content:   _controller.text.trim(),
        );
      } else {
        await CommentService.postComment(
          bookId:  widget.bookDbId,
          rating:  _selectedRating,
          content: _controller.text.trim(),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la publication')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingComment != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            SizedBox(height: 20),
            Text(
              isEdit ? 'Modifier la note' : 'Noter ce livre',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            SizedBox(height: 20),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedRating = index + 1),
                    child: Icon(
                      index < _selectedRating ? Icons.star : Icons.star_border,
                      color: Color(0xFFE8A38C), size: 40,
                    ),
                  );
                }),
              ),
            ),
            SizedBox(height: 24),
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Rédigez votre commentaire (optionnel)',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE8A38C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : Text(
                        isEdit ? 'Modifier' : 'Publier',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
