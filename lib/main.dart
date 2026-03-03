import 'package:flutter/material.dart';
import 'pages/accueil_page.dart';
import 'pages/bibliotheque_page.dart';
import 'pages/parcourir_page.dart';
import 'pages/communaute_page.dart';
import 'pages/profil_page.dart';
import 'pages/login_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyShelf',
      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Color(0xFFFDF5EC),
      ),
      home: LoginPage(),
      routes: {
        '/home':  (_) => HomePage(),
        '/login': (_) => LoginPage(),
      },
    );
  }
}

// ── Page principale ──────────────────────────────────────────

class HomePage extends StatefulWidget {
  final int initialIndex;

  const HomePage({this.initialIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _selectedIndex = widget.initialIndex;

  void _goToBibliotheque() {
    setState(() => _selectedIndex = 2);
  }

  void _goToParcourir() {
    setState(() => _selectedIndex = 1);
  }

  final List<IconData> icons = [
    Icons.home,
    Icons.search,
    Icons.library_books,
    Icons.people,
    Icons.person,
  ];

  final List<String> labels = [
    "Accueil",
    "Parcourir",
    "Bibliothèque",
    "Communauté",
    "Profil",
  ];

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0: return AccueilPage(onGoToBibliotheque: _goToBibliotheque, onGoToParcourir: _goToParcourir);
      case 1: return ParcourirPage();
      case 2: return BibliothequePage();
      case 3: return CommunautePage();
      case 4: return ProfilPage();
      default: return SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF5EC),
      body: _buildPage(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(icons.length, (index) {
                bool isSelected = _selectedIndex == index;
                return InkWell(
                  onTap: () => setState(() => _selectedIndex = index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icons[index], color: isSelected ? Colors.black : Colors.grey, size: 24),
                      SizedBox(height: 4),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected ? Colors.black : Colors.grey,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
