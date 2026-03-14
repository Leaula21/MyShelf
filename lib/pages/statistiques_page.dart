import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class StatistiquesPage extends StatefulWidget {
  @override
  State<StatistiquesPage> createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends State<StatistiquesPage> {
  int _selectedPeriodIndex = 1; // 0=Semaine, 1=Mois, 2=Année

  final List<String> _periods     = ['Semaine', 'Mois', 'Année'];
  final List<String> _periodKeys  = ['week', 'month', 'year'];

  // Stats par période (chargées depuis l'API)
  final Map<String, Map<String, dynamic>> _stats = {
    'week':  {'books_read': 0, 'pages_read': 0, 'time_spent_minutes': 0, 'current_streak': 0},
    'month': {'books_read': 0, 'pages_read': 0, 'time_spent_minutes': 0, 'current_streak': 0},
    'year':  {'books_read': 0, 'pages_read': 0, 'time_spent_minutes': 0, 'current_streak': 0},
  };

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllStats();
  }

  Future<void> _loadAllStats() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) { if (mounted) setState(() => _isLoading = false); return; }

      final results = await Future.wait([
        ApiService.getStats(token, 'week'),
        ApiService.getStats(token, 'month'),
        ApiService.getStats(token, 'year'),
      ]);

      if (mounted) {
        setState(() {
          _stats['week']  = results[0];
          _stats['month'] = results[1];
          _stats['year']  = results[2];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatTime(int minutes) {
    if (minutes == 0) return '0 min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}min';
    if (m == 0) return '${h}h';
    return '${h}h ${m}min';
  }

  @override
  Widget build(BuildContext context) {
    final periodKey = _periodKeys[_selectedPeriodIndex];
    final current   = _stats[periodKey]!;

    final booksRead    = (current['books_read']         as num?)?.toInt()    ?? 0;
    final pagesRead    = (current['pages_read']         as num?)?.toInt()    ?? 0;
    final timeMinutes  = (current['time_spent_minutes'] as num?)?.toInt()    ?? 0;
    final streak       = (current['current_streak']     as num?)?.toInt()    ?? 0;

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
          "Statistiques",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFECC77D)))
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16),

                    // Sélecteur de période
                    Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Color(0xFFF5E9D3),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: List.generate(3, (index) {
                          bool isSelected = _selectedPeriodIndex == index;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedPeriodIndex = index),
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
                    SizedBox(height: 24),

                    // Cartes stats
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            value: '$booksRead',
                            label: 'Livres lus',
                            icon: Icons.menu_book,
                            color: Color(0xFFECC77D),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            value: '$pagesRead',
                            label: 'Pages lues',
                            icon: Icons.description,
                            color: Color(0xFFE8A38C),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _buildStatCard(
                      value: _formatTime(timeMinutes),
                      label: 'Temps de lecture',
                      icon: Icons.schedule,
                      color: Color(0xFF7BA3C9),
                      wide: true,
                    ),
                    SizedBox(height: 30),

                    // Streak
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFE8A38C), Color(0xFFF0B8A8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(Icons.local_fire_department, color: Colors.white, size: 30),
                          ),
                          SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                streak > 0 ? '$streak jour${streak > 1 ? 's' : ''} consécutif${streak > 1 ? 's' : ''}' : 'Pas encore de série',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: 4),
                              Text(
                                streak > 0 ? 'Continuez comme ça !' : 'Commencez à lire pour démarrer une série !',
                                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
    bool wide = false,
  }) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }
}
