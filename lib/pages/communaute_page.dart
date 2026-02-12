import 'package:flutter/material.dart';
import 'user_profil_page.dart';

class CommunautePage extends StatelessWidget {
  final List<Map<String, dynamic>> _activities = [
    {
      'user': 'Olivia',
      'avatarColor': Color(0xFFE8A38C),
      'type': 'comment',
      'book': 'L\'Alchimiste',
      'comment':
          'Un livre magnifique qui m\'a fait réfléchir sur le sens de la vie. Je le recommande à tous ceux qui cherchent l\'inspiration.',
      'rating': 5,
      'time': 'Il y a 2h',
    },
    {
      'user': 'Emma',
      'avatarColor': Color(0xFF9DC4C3),
      'type': 'shelf',
      'book': 'Le Petit Prince',
      'shelf': 'En cours',
      'time': 'Il y a 3h',
    },
    {
      'user': 'Nathan',
      'avatarColor': Color(0xFFECC77D),
      'type': 'rating',
      'book': 'Orgueil et Préjugés',
      'rating': 4,
      'time': 'Il y a 5h',
    },
    {
      'user': 'Olivia',
      'avatarColor': Color(0xFFE8A38C),
      'type': 'shelf',
      'book': '1984',
      'shelf': 'Terminés',
      'time': 'Hier',
    },
    {
      'user': 'Emma',
      'avatarColor': Color(0xFF9DC4C3),
      'type': 'comment',
      'book': 'Les Misérables',
      'comment':
          'Victor Hugo à son meilleur. L\'histoire de Jean Valjean est bouleversante et tellement actuelle.',
      'rating': 5,
      'time': 'Hier',
    },
    {
      'user': 'Nathan',
      'avatarColor': Color(0xFFECC77D),
      'type': 'shelf',
      'book': 'Dune',
      'shelf': 'À lire',
      'time': 'Il y a 2 jours',
    },
    {
      'user': 'Olivia',
      'avatarColor': Color(0xFFE8A38C),
      'type': 'rating',
      'book': 'Harry Potter à l\'école des sorciers',
      'rating': 5,
      'time': 'Il y a 3 jours',
    },
    {
      'user': 'Emma',
      'avatarColor': Color(0xFF9DC4C3),
      'type': 'shelf',
      'book': 'Fahrenheit 451',
      'shelf': 'En cours',
      'time': 'Il y a 3 jours',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Text(
              'Communauté',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 24),
              itemCount: _activities.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _buildActivityCard(context, _activities[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(
      BuildContext context, Map<String, dynamic> activity) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFF5E9D3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User row + timestamp
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          UserProfilPage(userName: activity['user']),
                    ),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: activity['avatarColor'],
                      child: Text(
                        activity['user'][0],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      activity['user'],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE8A38C),
                        decoration: TextDecoration.underline,
                        decorationColor: Color(0xFFE8A38C),
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              Text(
                activity['time'],
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // Activity description
          _buildActivityContent(activity),
        ],
      ),
    );
  }

  Widget _buildActivityContent(Map<String, dynamic> activity) {
    switch (activity['type']) {
      case 'comment':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: 16, color: Colors.grey[600]),
                SizedBox(width: 6),
                Text(
                  'a commenté ',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
                Flexible(
                  child: Text(
                    activity['book'],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: List.generate(5, (i) {
                return Icon(
                  i < activity['rating'] ? Icons.star : Icons.star_border,
                  color: Color(0xFFE8A38C),
                  size: 14,
                );
              }),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '"${activity['comment']}"',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

      case 'shelf':
        final IconData shelfIcon;
        switch (activity['shelf']) {
          case 'En cours':
            shelfIcon = Icons.menu_book;
            break;
          case 'À lire':
            shelfIcon = Icons.auto_stories;
            break;
          case 'Terminés':
            shelfIcon = Icons.check_circle;
            break;
          default:
            shelfIcon = Icons.library_books;
        }
        return Row(
          children: [
            Icon(shelfIcon, size: 16, color: Colors.grey[600]),
            SizedBox(width: 6),
            Flexible(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  children: [
                    TextSpan(text: 'a ajouté '),
                    TextSpan(
                      text: activity['book'],
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    TextSpan(text: ' à son étagère '),
                    TextSpan(
                      text: activity['shelf'],
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE8A38C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case 'rating':
        return Row(
          children: [
            Icon(Icons.star_outline, size: 16, color: Colors.grey[600]),
            SizedBox(width: 6),
            Text(
              'a noté ',
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
            Flexible(
              child: Text(
                activity['book'],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8),
            ...List.generate(5, (i) {
              return Icon(
                i < activity['rating'] ? Icons.star : Icons.star_border,
                color: Color(0xFFE8A38C),
                size: 14,
              );
            }),
          ],
        );

      default:
        return SizedBox.shrink();
    }
  }
}
