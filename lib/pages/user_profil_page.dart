import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/shelf_service.dart';

class UserProfilPage extends StatefulWidget {
  final int userId;

  const UserProfilPage({required this.userId});

  @override
  State<UserProfilPage> createState() => _UserProfilPageState();
}

class _UserProfilPageState extends State<UserProfilPage> {
  bool _isLoading  = true;
  bool _isFollowing = false;
  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _publicShelves = [];

  final List<Color> _avatarColors = [
    Color(0xFFE8A38C), Color(0xFF7BA3C9), Color(0xFF9B8AC4),
    Color(0xFF8DC9A3), Color(0xFFECC77D), Color(0xFFD4A574),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        http.get(Uri.parse('${ApiService.baseUrl}/users/${widget.userId}')),
        ShelfService.getPublicShelvesForUser(widget.userId),
      ]);
      if (!mounted) return;
      setState(() {
        _user          = jsonDecode((results[0] as http.Response).body) as Map<String, dynamic>;
        _publicShelves = results[1] as List<Map<String, dynamic>>;
        _isLoading     = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleFollow() async {
    final token = await AuthService.getToken();
    if (token == null) return;
    final headers = {'Authorization': 'Bearer $token'};

    try {
      if (_isFollowing) {
        await http.delete(
          Uri.parse('${ApiService.baseUrl}/users/${widget.userId}/follow'),
          headers: headers,
        );
      } else {
        await http.post(
          Uri.parse('${ApiService.baseUrl}/users/${widget.userId}/follow'),
          headers: headers,
        );
      }
      setState(() {
        final delta   = _isFollowing ? -1 : 1;
        _isFollowing  = !_isFollowing;
        if (_user != null) {
          _user!['followers'] = (_user!['followers'] as int) + delta;
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFFFDF5EC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFECC77D))),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: Color(0xFFFDF5EC),
        appBar: AppBar(
          backgroundColor: Color(0xFFFDF5EC),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(child: Text("Utilisateur introuvable", style: TextStyle(color: Colors.grey))),
      );
    }

    final username  = _user!['username'] as String? ?? 'Utilisateur';
    final bio       = _user!['bio'] as String? ?? 'Membre de MyShelf.';
    final followers = _user!['followers'] as int? ?? 0;
    final following = _user!['following'] as int? ?? 0;
    final initial   = username[0].toUpperCase();
    final color     = _avatarColors[username.codeUnitAt(0) % _avatarColors.length];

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
          "Profil",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey[600]),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: 10),

              // Avatar
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Center(
                  child: Text(initial,
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              SizedBox(height: 16),

              // Username
              Text(username,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87)),
              SizedBox(height: 8),

              // Bio
              Text(bio,
                  style: TextStyle(fontSize: 13, color: Colors.grey[500], fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center),
              SizedBox(height: 16),

              // Followers / Following / Follow button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildFollowStat("$followers", "Abonnés"),
                  SizedBox(width: 24),
                  _buildFollowStat("$following", "Suivis"),
                  SizedBox(width: 24),
                  GestureDetector(
                    onTap: _toggleFollow,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isFollowing ? Colors.white : Color(0xFFE8A38C),
                        borderRadius: BorderRadius.circular(20),
                        border: _isFollowing ? Border.all(color: Color(0xFFE8A38C), width: 2) : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isFollowing ? Icons.check : Icons.add,
                            size: 14,
                            color: _isFollowing ? Color(0xFFE8A38C) : Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            _isFollowing ? "Suivi" : "Suivre",
                            style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: _isFollowing ? Color(0xFFE8A38C) : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),

              // Stats cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard("$followers", "Abonnés",     Color(0xFFE8A38C)),
                  _buildStatCard("$following", "Abonnements", Colors.black87),
                  _buildStatCard("—",          "Livres lus",  Colors.black87),
                ],
              ),
              SizedBox(height: 30),

              // Étagères publiques
              if (_publicShelves.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Aucune étagère publique',
                      style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                    ),
                  ),
                )
              else
                ..._publicShelves.map((shelf) {
                  final name = shelf['name'] as String? ?? '';
                  return Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lock_open, size: 14, color: Colors.grey[400]),
                            SizedBox(width: 6),
                            Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87)),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildBookPlaceholderRow(),
                      ],
                    ),
                  );
                }).toList(),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFollowStat(String value, String label) {
    return Row(
      children: [
        Text(value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFE8A38C))),
        Text(" $label", style: TextStyle(fontSize: 14, color: Colors.black87)),
      ],
    );
  }


  Widget _buildStatCard(String value, String label, Color valueColor) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: valueColor)),
            SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600]), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildBookPlaceholderRow() {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (_, i) => Container(
          width: 120,
          margin: EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120, height: 140,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                child: Center(child: Icon(Icons.menu_book, size: 40, color: Colors.grey[400])),
              ),
              SizedBox(height: 8),
              Text("—", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
