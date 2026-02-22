import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'modifier_profil_page.dart';
import 'statistiques_page.dart';
import 'infos_personnelles_page.dart';
import 'user_profil_page.dart';

class ProfilPage extends StatefulWidget {
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _followers = [];
  List<Map<String, dynamic>> _following = [];

  int _selectedPeriodIndex = 1;
  int _goalValue = 4;

  final List<String> _periods    = ['Semaine', 'Mois', 'Année'];
  final List<String> _periodKeys = ['semaine', 'mois', 'annee'];

  final List<Color> _avatarColors = [
    Color(0xFFE8A38C), Color(0xFF7BA3C9), Color(0xFF9B8AC4),
    Color(0xFF8DC9A3), Color(0xFFECC77D), Color(0xFFD4A574),
  ];

  Color _colorForIndex(int i) => _avatarColors[i % _avatarColors.length];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await AuthService.getToken();
    if (token == null) return;
    final headers = {'Authorization': 'Bearer $token'};

    try {
      final results = await Future.wait([
        http.get(Uri.parse('${ApiService.baseUrl}/users/me'), headers: headers),
        http.get(Uri.parse('${ApiService.baseUrl}/users/me/followers'), headers: headers),
        http.get(Uri.parse('${ApiService.baseUrl}/users/me/following'), headers: headers),
      ]);

      if (!mounted) return;

      final user      = jsonDecode(results[0].body) as Map<String, dynamic>;
      final followers = (jsonDecode(results[1].body) as List).cast<Map<String, dynamic>>();
      final following = (jsonDecode(results[2].body) as List).cast<Map<String, dynamic>>();

      final periodKey   = user['reading_goal_period'] as String?;
      final periodIndex = _periodKeys.indexOf(periodKey ?? 'mois');

      setState(() {
        _user                = user;
        _followers           = followers;
        _following           = following;
        _goalValue           = (user['reading_goal'] as int?) ?? 4;
        _selectedPeriodIndex = periodIndex >= 0 ? periodIndex : 1;
        _isLoading           = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGoal(int goal, int periodIndex) async {
    final token = await AuthService.getToken();
    if (token == null) return;
    await http.put(
      Uri.parse('${ApiService.baseUrl}/users/me'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'reading_goal':        goal,
        'reading_goal_period': _periodKeys[periodIndex],
      }),
    );
  }

  Future<void> _unfollow(int userId) async {
    final token = await AuthService.getToken();
    if (token == null) return;
    await http.delete(
      Uri.parse('${ApiService.baseUrl}/users/$userId/follow'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  // ── Modals ────────────────────────────────────────────────────

  void _showFollowersModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
          decoration: BoxDecoration(
            color: Color(0xFFFDF5EC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20),
                child: Text("Mes abonnés (${_followers.length})",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Flexible(
                child: _followers.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Aucun abonné pour l'instant", style: TextStyle(color: Colors.grey[500])),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _followers.length,
                        itemBuilder: (_, i) {
                          final p = _followers[i];
                          final name = p['username'] as String;
                          return Container(
                            margin: EdgeInsets.only(bottom: 10),
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(context,
                                        MaterialPageRoute(builder: (_) => UserProfilPage(userId: p['id'] as int)));
                                  },
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: _colorForIndex(i),
                                        child: Text(name[0].toUpperCase(),
                                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ),
                                      SizedBox(width: 14),
                                      Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showFollowingModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
          decoration: BoxDecoration(
            color: Color(0xFFFDF5EC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20),
                child: Text("Mes abonnements (${_following.length})",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Flexible(
                child: _following.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Vous ne suivez personne pour l'instant",
                            style: TextStyle(color: Colors.grey[500])),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _following.length,
                        itemBuilder: (_, i) {
                          final p = _following[i];
                          final name = p['username'] as String;
                          return Container(
                            margin: EdgeInsets.only(bottom: 10),
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(context,
                                        MaterialPageRoute(builder: (_) => UserProfilPage(userId: p['id'] as int)));
                                  },
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: _colorForIndex(i),
                                        child: Text(name[0].toUpperCase(),
                                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ),
                                      SizedBox(width: 14),
                                      Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                Spacer(),
                                GestureDetector(
                                  onTap: () async {
                                    await _unfollow(p['id'] as int);
                                    setModal(() => _following.removeAt(i));
                                    setState(() {});
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Color(0xFFE8A38C), width: 1.5),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text("Se désabonner",
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFE8A38C))),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showGoalPicker() {
    int tempGoal   = _goalValue;
    int tempPeriod = _selectedPeriodIndex;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: BoxDecoration(
            color: Color(0xFFFDF5EC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                SizedBox(height: 20),
                Text("Objectif de lecture", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("Combien de livres souhaitez-vous lire ?",
                    style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                SizedBox(height: 24),

                // Period selector
                Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Color(0xFFF5E9D3), borderRadius: BorderRadius.circular(25)),
                  child: Row(
                    children: List.generate(3, (index) {
                      bool isSelected = tempPeriod == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setModal(() => tempPeriod = index),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? Color(0xFFECC77D) : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Center(
                              child: Text(
                                _periods[index],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                  color: isSelected ? Colors.white : Color(0xFF8B7355),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(height: 30),

                // Number picker
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () { if (tempGoal > 1) setModal(() => tempGoal--); },
                      child: Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: Color(0xFFF5E9D3), shape: BoxShape.circle),
                        child: Icon(Icons.remove, color: Color(0xFF8B7355)),
                      ),
                    ),
                    SizedBox(width: 32),
                    Column(
                      children: [
                        Text("$tempGoal",
                            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFFECC77D))),
                        Text(tempGoal > 1 ? "livres" : "livre",
                            style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                      ],
                    ),
                    SizedBox(width: 32),
                    GestureDetector(
                      onTap: () => setModal(() => tempGoal++),
                      child: Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: Color(0xFFECC77D), shape: BoxShape.circle),
                        child: Icon(Icons.add, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        _goalValue           = tempGoal;
                        _selectedPeriodIndex = tempPeriod;
                      });
                      Navigator.pop(context);
                      await _saveGoal(tempGoal, tempPeriod);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFECC77D),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 0,
                    ),
                    child: Text("Enregistrer",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)));
    }

    final username = _user?['username'] as String? ?? 'Utilisateur';
    final bio      = _user?['bio'] as String? ?? 'Passionné de lecture et de découvertes littéraires.';
    final double progress = (_goalValue > 0 ? 0 / _goalValue : 0.0).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Text("MyShelf",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: 2)),
              ),
              SizedBox(height: 30),

              // Profile card
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(color: Color(0xFFECC77D), shape: BoxShape.circle),
                      child: Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    SizedBox(height: 16),
                    Text(username,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text(
                      bio,
                      style: TextStyle(fontSize: 13, color: Colors.grey[500], fontStyle: FontStyle.italic),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Preview public profile
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => UserProfilPage(userId: _user!['id'] as int))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.visibility, size: 18, color: Color(0xFFE8A38C)),
                    SizedBox(width: 6),
                    Text("Voir mon profil public",
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFE8A38C))),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Stats (followers / following)
              Container(
                padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    GestureDetector(
                      onTap: _showFollowersModal,
                      child: _buildStat("${_followers.length}", "Abonnés"),
                    ),
                    Container(width: 1, height: 40, color: Colors.grey[200]),
                    GestureDetector(
                      onTap: _showFollowingModal,
                      child: _buildStat("${_following.length}", "Abonnements"),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Reading goal
              Text("Objectif de lecture",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              GestureDetector(
                onTap: _showGoalPicker,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFECC77D), Color(0xFFF5D494)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("0 / $_goalValue livres",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text("Par ${_periods[_selectedPeriodIndex].toLowerCase()}",
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("${(progress * 100).round()}% atteint",
                              style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9))),
                          Text("Modifier",
                              style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white,
                                decoration: TextDecoration.underline, decorationColor: Colors.white,
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Menu
              Text("Paramètres", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),

              _buildMenuItem(
                icon: Icons.edit, title: "Modifier le profil", color: Color(0xFFECC77D),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ModifierProfilPage())),
              ),
              _buildMenuItem(
                icon: Icons.bar_chart, title: "Statistiques de lecture", color: Color(0xFF7BA3C9),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => StatistiquesPage())),
              ),
              _buildMenuItem(
                icon: Icons.lock_outline, title: "Informations personnelles", color: Color(0xFFE8A38C),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => InfosPersonnellesPage())),
              ),
              _buildMenuItem(
                icon: Icons.help_outline, title: "Aide & Support", color: Color(0xFF9B8AC4),
              ),
              SizedBox(height: 20),

              // Logout
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Color(0xFFE8A38C), width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: Text("Se déconnecter",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFE8A38C))),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFECC77D))),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 22),
          ],
        ),
      ),
    );
  }
}
