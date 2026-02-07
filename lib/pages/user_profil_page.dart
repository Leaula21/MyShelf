import 'package:flutter/material.dart';

class UserProfilPage extends StatefulWidget {
  final String userName;

  const UserProfilPage({required this.userName});

  @override
  State<UserProfilPage> createState() => _UserProfilPageState();
}

class _UserProfilPageState extends State<UserProfilPage> {
  bool _isFollowing = false;
  final Map<String, bool> _shelfExpanded = {
    'Favoris': true,
    'En cours': true,
  };

  // Données simulées par utilisateur
  static final Map<String, Map<String, dynamic>> _usersData = {
    'Olivia': {
      'description': 'Passionnée de romans et de thrillers.',
      'booksRead': 24,
      'reviews': 12,
      'followers': 156,
      'following': 42,
      'avatarColor': Color(0xFFE8A38C),
      'followersList': [
        {'name': 'Lucas', 'color': Color(0xFF7BA3C9)},
        {'name': 'Emma', 'color': Color(0xFF9B8AC4)},
        {'name': 'Thomas', 'color': Color(0xFF8DC9A3)},
        {'name': 'Sophie', 'color': Color(0xFFECC77D)},
        {'name': 'Nathan', 'color': Color(0xFFD4A574)},
      ],
      'followingList': [
        {'name': 'Emma', 'color': Color(0xFF9B8AC4)},
        {'name': 'Thomas', 'color': Color(0xFF8DC9A3)},
        {'name': 'Clara', 'color': Color(0xFFE8A38C)},
      ],
      'recentBooks': [
        {'title': 'The Alchemist', 'author': 'Paulo Coelho', 'rating': 5},
        {'title': '1984', 'author': 'George Orwell', 'rating': 4},
        {'title': 'Dune', 'author': 'Frank Herbert', 'rating': 5},
      ],
    },
    'Lucas': {
      'description': 'Fan de science-fiction et de fantasy.',
      'booksRead': 31,
      'reviews': 18,
      'followers': 89,
      'following': 67,
      'avatarColor': Color(0xFF7BA3C9),
      'followersList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
        {'name': 'Emma', 'color': Color(0xFF9B8AC4)},
        {'name': 'Hugo', 'color': Color(0xFFD4A574)},
      ],
      'followingList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
        {'name': 'Thomas', 'color': Color(0xFF8DC9A3)},
        {'name': 'Emma', 'color': Color(0xFF9B8AC4)},
        {'name': 'Léa', 'color': Color(0xFFECC77D)},
      ],
      'recentBooks': [
        {'title': 'Dune', 'author': 'Frank Herbert', 'rating': 5},
        {'title': 'Project Hail Mary', 'author': 'Andy Weir', 'rating': 5},
        {'title': 'The Martian', 'author': 'Andy Weir', 'rating': 4},
      ],
    },
    'Emma': {
      'description': 'Lectrice assidue, toujours un livre à la main.',
      'booksRead': 42,
      'reviews': 25,
      'followers': 312,
      'following': 95,
      'avatarColor': Color(0xFF9B8AC4),
      'followersList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
        {'name': 'Lucas', 'color': Color(0xFF7BA3C9)},
        {'name': 'Thomas', 'color': Color(0xFF8DC9A3)},
        {'name': 'Sophie', 'color': Color(0xFFECC77D)},
      ],
      'followingList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
        {'name': 'Lucas', 'color': Color(0xFF7BA3C9)},
        {'name': 'Nathan', 'color': Color(0xFFD4A574)},
      ],
      'recentBooks': [
        {'title': 'The Midnight Library', 'author': 'Matt Haig', 'rating': 5},
        {'title': 'Klara and the Sun', 'author': 'Kazuo Ishiguro', 'rating': 4},
        {'title': 'Le Petit Prince', 'author': 'Antoine de Saint-Exupéry', 'rating': 5},
      ],
    },
    'Thomas': {
      'description': 'Amateur de développement personnel.',
      'booksRead': 15,
      'reviews': 7,
      'followers': 34,
      'following': 28,
      'avatarColor': Color(0xFF8DC9A3),
      'followersList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
        {'name': 'Lucas', 'color': Color(0xFF7BA3C9)},
      ],
      'followingList': [
        {'name': 'Emma', 'color': Color(0xFF9B8AC4)},
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
      ],
      'recentBooks': [
        {'title': 'Atomic Habits', 'author': 'James Clear', 'rating': 5},
        {'title': 'Think And Grow Rich', 'author': 'Napoleon Hill', 'rating': 4},
      ],
    },
  };

  Map<String, dynamic> _getUserData() {
    if (_usersData.containsKey(widget.userName)) {
      return _usersData[widget.userName]!;
    }
    return {
      'description': 'Membre de MyShelf.',
      'booksRead': 5,
      'reviews': 2,
      'followers': 10,
      'following': 8,
      'avatarColor': Color(0xFFECC77D),
      'followersList': [
        {'name': 'Olivia', 'color': Color(0xFFE8A38C)},
      ],
      'followingList': [
        {'name': 'Lucas', 'color': Color(0xFF7BA3C9)},
      ],
      'recentBooks': [],
    };
  }

  void _showPeopleModal(String title, List people) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          color: Color(0xFFFDF5EC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Padding(
              padding: EdgeInsets.only(top: 12),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: people.length,
                itemBuilder: (context, index) {
                  final person = people[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserProfilPage(userName: person['name']),
                        ),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: person['color'],
                            child: Text(
                              person['name'][0],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              person['name'],
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.grey[400],
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _getUserData();
    final Color avatarColor = data['avatarColor'];
    final List recentBooks = data['recentBooks'] as List;
    final int followers = data['followers'] + (_isFollowing ? 1 : 0);
    final int following = data['following'];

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
          "Profil - Autre utilisateur",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: 20),

              // MyShelf Logo
              Text(
                "MyShelf",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 30),

              // Welcome text
              Text(
                "Bienvenue @user",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 24),

              // Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.black87,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Name
              Text(
                widget.userName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 12),

              // Follow stats inline
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _showPeopleModal(
                      "Abonnés",
                      (data['followersList'] as List?) ?? [],
                    ),
                    child: Row(
                      children: [
                        Text(
                          "$followers",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE8A38C),
                          ),
                        ),
                        Text(
                          " Abonnés",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => _showPeopleModal(
                      "Abonnements",
                      (data['followingList'] as List?) ?? [],
                    ),
                    child: Row(
                      children: [
                        Text(
                          "$following",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE8A38C),
                          ),
                        ),
                        Text(
                          " Suivis",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  // Follow button as badge
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isFollowing = !_isFollowing;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isFollowing ? Colors.white : Color(0xFFE8A38C),
                        borderRadius: BorderRadius.circular(20),
                        border: _isFollowing
                            ? Border.all(color: Color(0xFFE8A38C), width: 2)
                            : null,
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
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isFollowing ? Color(0xFFE8A38C) : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Description
              Text(
                "Average book enjoyer",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30),

              // Stats cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard("54", "Livres cette année", Color(0xFFE8A38C)),
                  _buildStatCard("8", "Etagères", Colors.black87),
                  _buildStatCard("3", "commentaires", Colors.black87),
                ],
              ),
              SizedBox(height: 30),

              // Favoris Section
              _buildShelfHeader("Favoris"),
              if (_shelfExpanded['Favoris']!) ...[
                SizedBox(height: 16),
                _buildBookPlaceholderRow(),
              ],
              SizedBox(height: 20),

              // En cours Section
              _buildShelfHeader("En cours"),
              if (_shelfExpanded['En cours']!) ...[
                SizedBox(height: 16),
                _buildBookPlaceholderRow(),
              ],
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShelfHeader(String title) {
    bool isExpanded = _shelfExpanded[title] ?? true;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _shelfExpanded[title] = !isExpanded;
            });
          },
          child: Icon(
            isExpanded ? Icons.visibility : Icons.visibility_off,
            color: isExpanded ? Color(0xFFE8A38C) : Colors.grey[400],
            size: 22,
          ),
        ),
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
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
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
        itemBuilder: (context, index) {
          return Container(
            width: 120,
            margin: EdgeInsets.only(right: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.menu_book,
                      size: 40,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Book Title",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "Author Name",
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}