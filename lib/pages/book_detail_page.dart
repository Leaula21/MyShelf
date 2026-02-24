import 'package:flutter/material.dart';
import '../main.dart';
import '../services/shelf_service.dart';
import '../services/comment_service.dart';
import '../services/auth_service.dart';
import 'author_page.dart';

class BookDetailPage extends StatefulWidget {
  final Map<String, dynamic> book;
  const BookDetailPage({required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  int?  _bookDbId;
  int?  _currentUserId;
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
      await _loadComments(bookId);
    } catch (_) {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  Future<void> _loadComments(int bookId) async {
    setState(() => _isLoadingComments = true);
    try {
      final comments = await CommentService.getComments(bookId);
      if (mounted) setState(() { _comments = comments; _isLoadingComments = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoadingComments = false);
    }
  }

  Future<void> _deleteComment(int commentId) async {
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
      if (mounted) setState(() => _comments.removeWhere((c) => c['id'] == commentId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression')),
        );
      }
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
              SizedBox(height: 20),

              // Tags (catégories Google Books)
              _buildTags(widget.book['categories']),
              SizedBox(height: 24),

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

              // Bouton continuer
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFECC77D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  child: Text("Continuer à lire",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
              SizedBox(height: 20),

              // Stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat(_comments.length.toString(), 'Commentaires'),
                  _buildStat('—', 'Favoris'),
                  _buildAddButton(context),
                ],
              ),
              SizedBox(height: 24),

              // En-tête section commentaires
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Rédiger un commentaire',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                  IconButton(
                    icon: Icon(Icons.edit, size: 20, color: Color(0xFFECC77D)),
                    onPressed: _bookDbId != null ? () => _showCommentModal(context) : null,
                  ),
                ],
              ),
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
                  onTap: () => _deleteComment(comment['id'] as int),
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
    if (_selectedRating == 0 || _controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez mettre une note et un commentaire')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      if (widget.existingComment != null) {
        await CommentService.updateComment(
          commentId: widget.existingComment!['id'] as int,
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
              isEdit ? 'Modifier le commentaire' : 'Donner une note à ce livre',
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
                hintText: 'Rédigez votre commentaire',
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
