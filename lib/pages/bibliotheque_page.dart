import 'package:flutter/material.dart';
import '../services/shelf_service.dart';
import 'book_detail_page.dart';

class BibliothequePage extends StatefulWidget {
  @override
  State<BibliothequePage> createState() => _BibliothequePageState();
}

class _BibliothequePageState extends State<BibliothequePage> {
  bool _isLoadingShelves = true;
  bool _isLoadingBooks   = false;
  int  _selectedTabIndex = 0;

  // [{id: -1, name: 'Tous'}, {id: 1, name: 'À lire'}, ...]
  List<Map<String, dynamic>> _shelves      = [];
  List<Map<String, dynamic>> _currentBooks = [];

  @override
  void initState() {
    super.initState();
    _loadShelves();
  }

  Future<void> _loadShelves() async {
    setState(() => _isLoadingShelves = true);
    try {
      final shelves = await ShelfService.getShelves();
      if (!mounted) return;
      setState(() {
        _shelves = [
          {'id': -1, 'name': 'Tous'},
          ...shelves,
        ];
        _isLoadingShelves = false;
      });
      await _loadBooksForTab(0);
    } catch (_) {
      if (mounted) setState(() => _isLoadingShelves = false);
    }
  }

  Future<void> _loadBooksForTab(int tabIndex) async {
    if (_shelves.isEmpty) return;
    setState(() => _isLoadingBooks = true);
    try {
      List<Map<String, dynamic>> books;
      final selectedShelf = _shelves[tabIndex];

      if (selectedShelf['id'] == -1) {
        // "Tous" — livres de toutes les étagères (dédoublonnés)
        final realShelves = _shelves.where((s) => s['id'] != -1).toList();
        if (realShelves.isEmpty) {
          books = [];
        } else {
          final results = await Future.wait(
            realShelves.map((s) => ShelfService.getShelfBooks(s['id'] as int)),
          );
          final seen = <int>{};
          books = [];
          for (final shelfBooks in results) {
            for (final book in shelfBooks) {
              final bookId = book['book_id'] as int;
              if (!seen.contains(bookId)) {
                seen.add(bookId);
                books.add(book);
              }
            }
          }
        }
      } else {
        books = await ShelfService.getShelfBooks(selectedShelf['id'] as int);
      }

      if (mounted) setState(() { _currentBooks = books; _isLoadingBooks = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoadingBooks = false);
    }
  }

  Future<void> _deleteShelf(int index) async {
    final shelf = _shelves[index];
    final name  = shelf['name'] as String;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Supprimer l\'étagère'),
        content: Text('Supprimer "$name" et tous ses livres ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer', style: TextStyle(color: Color(0xFFE8A38C))),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ShelfService.deleteShelf(shelf['id'] as int);
      if (mounted) {
        setState(() {
          _shelves.removeAt(index);
          if (_selectedTabIndex >= _shelves.length) _selectedTabIndex = 0;
        });
        await _loadBooksForTab(_selectedTabIndex);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _toggleVisibility(int index) async {
    final shelf     = _shelves[index];
    final isPublic  = shelf['is_public'] == true || shelf['is_public'] == 1;
    try {
      await ShelfService.updateShelfVisibility(shelf['id'] as int, isPublic: !isPublic);
      if (mounted) setState(() => _shelves[index]['is_public'] = !isPublic);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour de la visibilité')),
      );
    }
  }

  Future<void> _removeBook(Map<String, dynamic> book) async {
    final shelfId = _shelves[_selectedTabIndex]['id'] == -1
        ? book['shelf_id'] as int
        : _shelves[_selectedTabIndex]['id'] as int;
    final bookId = book['book_id'] as int;
    try {
      await ShelfService.removeBookFromShelf(shelfId, bookId);
      if (mounted) setState(() => _currentBooks.remove(book));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression')),
        );
      }
    }
  }

  static const Map<String, String> _statusForName = {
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

  void _showMoveModal(Map<String, dynamic> book) {
    final currentShelfId = _shelves[_selectedTabIndex]['id'] == -1
        ? book['shelf_id'] as int
        : _shelves[_selectedTabIndex]['id'] as int;

    // Étagères cibles (toutes sauf "Tous" et l'étagère actuelle)
    final targets = _shelves
        .where((s) => s['id'] != -1 && s['id'] != currentShelfId)
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: Color(0xFFFDF5EC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Padding(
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
              Text('Déplacer vers...', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                book['title'] as String? ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 24),
              if (targets.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Aucune autre étagère disponible', style: TextStyle(color: Colors.grey)),
                )
              else
                ...targets.map((shelf) {
                  final name  = shelf['name'] as String;
                  final color = _colorForName[name]  ?? Color(0xFFD4A373);
                  final icon  = _iconForName[name]   ?? Icons.bookmark;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () async {
                        Navigator.pop(context);
                        try {
                          await ShelfService.moveBook(
                            fromShelfId: currentShelfId,
                            toShelfId:   shelf['id'] as int,
                            bookId:      book['book_id'] as int,
                            status:      _statusForName[name] ?? 'to_read',
                          );
                          if (mounted) {
                            setState(() => _currentBooks.remove(book));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Déplacé vers "$name"'),
                                backgroundColor: Color(0xFFECC77D),
                              ),
                            );
                          }
                        } catch (_) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Erreur lors du déplacement')),
                            );
                          }
                        }
                      },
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
                              child: Text(name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
        ),
      ),
    );
  }

  void _showAddShelfModal() {
    final nameController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          bool isPublic = false;
          return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFFFDF5EC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Padding(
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
                Text("Nouvelle étagère", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 24),
                Text("Nom", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
                  ),
                  child: TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Ex: Science-fiction',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // Toggle public/privé
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Étagère publique", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                        Text("Visible par les autres utilisateurs", style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                    Switch(
                      value: isPublic,
                      onChanged: (val) => setModalState(() => isPublic = val),
                      activeColor: Color(0xFFECC77D),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      Navigator.pop(ctx);
                      try {
                        final newShelf = await ShelfService.createShelf(name, isPublic: isPublic);
                        if (mounted) setState(() => _shelves.add(newShelf));
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFECC77D),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 0,
                    ),
                    child: Text("Ajouter", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: Color(0xFFECC77D),
        onRefresh: () => _loadBooksForTab(_selectedTabIndex),
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text("MyShelf",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: 2)),
                ),
                SizedBox(height: 30),
                Text("Ma bibliothèque", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("Retrouvez tous vos livres",
                    style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4)),
                SizedBox(height: 20),

                // Barre de recherche + bouton ajout étagère
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
                        ),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Rechercher...',
                            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                            prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    GestureDetector(
                      onTap: _showAddShelfModal,
                      child: Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          color: Color(0xFFECC77D),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0xFFECC77D).withOpacity(0.3), blurRadius: 10, offset: Offset(0, 2))],
                        ),
                        child: Icon(Icons.add, color: Colors.white, size: 28),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),

                Text("Mes étagères", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),

                if (_isLoadingShelves)
                  Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)))
                else ...[
                  // Onglets étagères
                  Container(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _shelves.length,
                      itemBuilder: (context, index) {
                        final isSelected   = _selectedTabIndex == index;
                        final shelf        = _shelves[index];
                        final isDeletable  = shelf['id'] != -1 &&
                            (shelf['is_default'] == false || shelf['is_default'] == 0);
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedTabIndex = index);
                            _loadBooksForTab(index);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                margin: EdgeInsets.only(right: 12),
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? Color(0xFFECC77D) : Color(0xFFF5E9D3),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Text(
                                  _shelves[index]['name'] as String,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                    color: isSelected ? Colors.white : Color(0xFF8B7355),
                                  ),
                                ),
                              ),
                              if (isDeletable) ...[
                                SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      onTap: () => _toggleVisibility(index),
                                      child: Icon(
                                        (shelf['is_public'] == true || shelf['is_public'] == 1)
                                            ? Icons.lock_open
                                            : Icons.lock_outline,
                                        size: 15,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () => _deleteShelf(index),
                                      child: Icon(Icons.delete_outline, size: 16, color: Color(0xFFE8A38C)),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 24),

                  // Livres
                  if (_isLoadingBooks)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(color: Color(0xFFECC77D)),
                      ),
                    )
                  else if (_currentBooks.isEmpty)
                    _buildEmptyState()
                  else
                    ..._currentBooks.map((book) => _buildBookCard(book)).toList(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.library_books_outlined, size: 60, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text("Aucun livre ici", style: TextStyle(fontSize: 16, color: Colors.grey[500])),
            SizedBox(height: 8),
            Text(
              "Recherchez un livre et ajoutez-le\nà cette étagère",
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(Map<String, dynamic> book) {
    final String title    = book['title'] as String? ?? '';
    final String author   = book['author_name'] as String? ?? '';
    final String? coverUrl = book['cover_image_url'] as String?;
    final String status   = book['status'] as String? ?? '';

    return Dismissible(
      key: Key('${book['book_id']}_${book['shelf_id']}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Color(0xFFE8A38C),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('Retirer le livre'),
            content: Text('Retirer "$title" de cette étagère ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Retirer', style: TextStyle(color: Color(0xFFE8A38C))),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => _removeBook(book),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailPage(book: {
              'google_books_id': book['google_books_id'],
              'title':           title,
              'author':          author,
              'cover_image_url': coverUrl,
              'year':            '',
            }),
          ),
        ),
        onLongPress: () => _showMoveModal(book),
        child: Container(
          margin: EdgeInsets.only(bottom: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Couverture
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: coverUrl != null
                    ? Image.network(
                        coverUrl,
                        width: 80, height: 120, fit: BoxFit.cover,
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
                    Text(title,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    SizedBox(height: 4),
                    Text(author, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                    SizedBox(height: 12),
                    if (status.isNotEmpty) _buildStatusBadge(status),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[300]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    const labels = {'to_read': 'À lire', 'reading': 'En cours', 'read': 'Terminé'};
    const colors = {
      'to_read': Color(0xFFECC77D),
      'reading': Color(0xFF7BA3C9),
      'read':    Color(0xFF8DC9A3),
    };
    final label = labels[status] ?? status;
    final color = colors[status] ?? Colors.grey;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _coverFallback() {
    return Container(
      width: 80, height: 120,
      decoration: BoxDecoration(
        color: Color(0xFFF5E9D3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.book, color: Color(0xFFECC77D), size: 30),
    );
  }
}
