import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class CommunautePage extends StatefulWidget {
  @override
  State<CommunautePage> createState() => _CommunautePageState();
}

class _CommunautePageState extends State<CommunautePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _userResults   = [];
  bool                       _isSearching   = false;
  bool                       _hasSearched   = false;
  Timer?                     _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() { _userResults = []; _hasSearched = false; _isSearching = false; });
      return;
    }
    _debounce = Timer(Duration(milliseconds: 400), () => _searchUsers(value.trim()));
  }

  Future<void> _searchUsers(String query) async {
    setState(() { _isSearching = true; _hasSearched = true; });
    try {
      final token = await AuthService.getToken();
      if (token == null) { setState(() => _isSearching = false); return; }
      final results = await ApiService.searchUsers(token, query);
      if (mounted) setState(() { _userResults = results; _isSearching = false; });
    } catch (_) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Text(
                'Communauté',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            SizedBox(height: 16),

            // Barre de recherche utilisateurs
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un utilisateur...',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                    prefixIcon: Icon(Icons.person_search, color: Colors.grey[400], size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close, color: Colors.grey[400], size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() { _userResults = []; _hasSearched = false; });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Résultats de recherche OU tabs
            if (_hasSearched)
              Expanded(child: _buildUserResults())
            else ...[
              // Tabs
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Color(0xFFF5E9D3),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: Color(0xFFECC77D),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: EdgeInsets.all(2),
                    labelColor: Colors.white,
                    unselectedLabelColor: Color(0xFF8B7355),
                    labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Fil'),
                      Tab(text: 'Mon activité'),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),

              Expanded(
                child: TabBarView(
                  children: [
                    _ActivityList(mine: false),
                    _ActivityList(mine: true),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUserResults() {
    if (_isSearching) {
      return Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)));
    }
    if (_userResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_off_outlined, size: 56, color: Colors.grey[300]),
            SizedBox(height: 12),
            Text('Aucun utilisateur trouvé', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 24),
      itemCount: _userResults.length,
      itemBuilder: (context, index) => _buildUserCard(_userResults[index]),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final String username = user['username'] as String? ?? '?';
    final colors = [
      Color(0xFFE8A38C), Color(0xFF9DC4C3), Color(0xFFECC77D),
      Color(0xFF7BA3C9), Color(0xFF8DC9A3), Color(0xFFDDA8CF),
    ];
    final color = colors[username.codeUnitAt(0) % colors.length];

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            child: Text(
              username[0].toUpperCase(),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          SizedBox(width: 14),
          Text(
            username,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

// ── Liste d'activités (feed ou perso) ───────────────────────

class _ActivityList extends StatefulWidget {
  final bool mine;
  const _ActivityList({required this.mine});

  @override
  State<_ActivityList> createState() => _ActivityListState();
}

class _ActivityListState extends State<_ActivityList> with AutomaticKeepAliveClientMixin {
  List<Map<String, dynamic>> _activities = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final token = await AuthService.getToken();
      if (token == null) { setState(() => _isLoading = false); return; }
      final data = await ApiService.getActivities(token, mine: widget.mine);
      if (mounted) setState(() { _activities = data; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)));
    }

    if (_activities.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 60, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(
              widget.mine ? 'Aucune activité pour l\'instant.' : 'Aucune activité dans votre fil.',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            if (!widget.mine) ...[
              SizedBox(height: 8),
              Text(
                'Suivez des utilisateurs pour voir leur activité.',
                style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: Color(0xFFECC77D),
      onRefresh: _load,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 24),
        itemCount: _activities.length,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: _buildCard(_activities[index]),
        ),
      ),
    );
  }

  // ── Card activité ─────────────────────────────────────────

  Widget _buildCard(Map<String, dynamic> a) {
    final String   username  = a['username'] as String? ?? '?';
    final String   type      = a['type']     as String? ?? '';
    final String   bookTitle = a['book_title'] as String? ?? '';
    final String   timeStr   = _formatTime(a['created_at'] as String?);
    final dynamic  rawMeta   = a['metadata'];
    final Map<String, dynamic> meta = rawMeta is String
        ? (jsonDecode(rawMeta) as Map<String, dynamic>)
        : (rawMeta as Map<String, dynamic>? ?? {});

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
                radius: 18,
                backgroundColor: _avatarColor(username),
                child: Text(
                  username[0].toUpperCase(),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              SizedBox(width: 10),
              Text(
                username,
                style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: Color(0xFFE8A38C),
                  decoration: TextDecoration.underline, decorationColor: Color(0xFFE8A38C),
                ),
              ),
              Spacer(),
              Text(timeStr, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
          SizedBox(height: 12),
          _buildContent(type, bookTitle, meta),
        ],
      ),
    );
  }

  Widget _buildContent(String type, String bookTitle, Map<String, dynamic> meta) {
    switch (type) {
      case 'comment':
        final int    rating  = (meta['rating'] as num?)?.toInt() ?? 0;
        final String preview = meta['preview'] as String? ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey[600]),
                SizedBox(width: 6),
                Text('a noté ', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                Flexible(
                  child: Text(
                    bookTitle,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: List.generate(5, (i) => Icon(
                i < rating ? Icons.star : Icons.star_border,
                color: Color(0xFFE8A38C), size: 14,
              )),
            ),
            if (preview.isNotEmpty) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"$preview"',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700], fontStyle: FontStyle.italic, height: 1.4),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );

      case 'shelf':
        final String shelfName = meta['shelf_name'] as String? ?? 'une étagère';
        final IconData icon;
        switch (shelfName) {
          case 'En cours':  icon = Icons.menu_book; break;
          case 'À lire':    icon = Icons.auto_stories; break;
          case 'Terminé':
          case 'Terminés':  icon = Icons.check_circle; break;
          default:          icon = Icons.library_books;
        }
        return Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            SizedBox(width: 6),
            Flexible(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  children: [
                    TextSpan(text: 'a ajouté '),
                    TextSpan(
                      text: bookTitle,
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    TextSpan(text: ' dans '),
                    TextSpan(
                      text: shelfName,
                      style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE8A38C)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      default:
        return SizedBox.shrink();
    }
  }

  Color _avatarColor(String username) {
    final colors = [
      Color(0xFFE8A38C), Color(0xFF9DC4C3), Color(0xFFECC77D),
      Color(0xFF7BA3C9), Color(0xFF8DC9A3), Color(0xFFDDA8CF),
    ];
    return colors[username.codeUnitAt(0) % colors.length];
  }

  String _formatTime(String? raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes}min';
    if (diff.inHours < 24)   return 'Il y a ${diff.inHours}h';
    if (diff.inDays == 1)    return 'Hier';
    return 'Il y a ${diff.inDays} jours';
  }
}
