import 'package:flutter/material.dart';

class StatistiquesPage extends StatefulWidget {
  @override
  State<StatistiquesPage> createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends State<StatistiquesPage> {
  int _selectedPeriodIndex = 1; // 0=Semaine, 1=Mois, 2=Année

  final List<String> _periods = ['Semaine', 'Mois', 'Année'];

  // Données simulées par période
  final List<Map<String, dynamic>> _data = [
    // Semaine
    {
      'booksRead': 1,
      'pagesRead': 187,
      'timeSpent': '5h 30min',
      'barLabels': ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
      'barValues': [0.3, 0.6, 0.2, 0.8, 0.4, 1.0, 0.5],
    },
    // Mois
    {
      'booksRead': 4,
      'pagesRead': 842,
      'timeSpent': '22h 15min',
      'barLabels': ['S1', 'S2', 'S3', 'S4'],
      'barValues': [0.5, 0.8, 0.6, 1.0],
    },
    // Année
    {
      'booksRead': 28,
      'pagesRead': 6540,
      'timeSpent': '180h',
      'barLabels': ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'],
      'barValues': [0.4, 0.6, 0.8, 0.5, 0.7, 0.3, 0.9, 1.0, 0.6, 0.7, 0.4, 0.2],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final current = _data[_selectedPeriodIndex];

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
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16),

              // Period selector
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
                        onTap: () {
                          setState(() => _selectedPeriodIndex = index);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(0xFFECC77D)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            child: Text(
                              _periods[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : Color(0xFF8B7355),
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

              // Stats cards row
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      value: "${current['booksRead']}",
                      label: "Livres lus",
                      icon: Icons.menu_book,
                      color: Color(0xFFECC77D),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      value: "${current['pagesRead']}",
                      label: "Pages lues",
                      icon: Icons.description,
                      color: Color(0xFFE8A38C),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              _buildStatCard(
                value: current['timeSpent'],
                label: "Temps de lecture",
                icon: Icons.schedule,
                color: Color(0xFF7BA3C9),
                wide: true,
              ),
              SizedBox(height: 30),

              // Chart section
              Text(
                "Activité de lecture",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(
                          (current['barLabels'] as List).length,
                          (index) {
                            final values = current['barValues'] as List;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: FractionallySizedBox(
                                        heightFactor: values[index],
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFFECC77D),
                                                Color(0xFFF5D494),
                                              ],
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: List.generate(
                        (current['barLabels'] as List).length,
                        (index) {
                          return Expanded(
                            child: Center(
                              child: Text(
                                (current['barLabels'] as List)[index],
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Genres section
              Text(
                "Genres préférés",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              _buildGenreRow("Roman", 0.7, Color(0xFFECC77D)),
              _buildGenreRow("Science-fiction", 0.55, Color(0xFF7BA3C9)),
              _buildGenreRow("Thriller", 0.4, Color(0xFFE8A38C)),
              _buildGenreRow("Biographie", 0.25, Color(0xFF9B8AC4)),
              _buildGenreRow("Fantasy", 0.15, Color(0xFF8DC9A3)),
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
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "7 jours consécutifs",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Continuez comme ça !",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.9),
                          ),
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
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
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
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGenreRow(String genre, double progress, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              genre,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: Color(0xFFF5E9D3),
                borderRadius: BorderRadius.circular(5),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
          Text(
            "${(progress * 100).round()}%",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
