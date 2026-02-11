import 'package:flutter/material.dart';

class AideSupportPage extends StatefulWidget {
  @override
  State<AideSupportPage> createState() => _AideSupportPageState();
}

class _AideSupportPageState extends State<AideSupportPage> {
  final List<Map<String, dynamic>> _faqItems = [
    {
      'question': 'Comment ajouter un livre à ma bibliothèque ?',
      'answer':
          'Rendez-vous sur la page "Parcourir", trouvez le livre souhaité et appuyez sur le bouton "Ajouter". Vous pouvez aussi le faire depuis la fiche détaillée du livre.',
      'isOpen': false,
    },
    {
      'question': 'Comment créer une étagère ?',
      'answer':
          'Allez dans "Ma bibliothèque" et appuyez sur le bouton "+" en haut à droite de la barre de recherche. Donnez un nom à votre étagère et validez.',
      'isOpen': false,
    },
    {
      'question': 'Comment modifier mon objectif de lecture ?',
      'answer':
          'Depuis votre profil, appuyez sur la carte "Objectif de lecture" puis ajustez le nombre de livres et la période (semaine, mois ou année).',
      'isOpen': false,
    },
    {
      'question': 'Comment suivre un autre utilisateur ?',
      'answer':
          'Visitez le profil d\'un utilisateur (via les commentaires d\'un livre par exemple) et appuyez sur le bouton "Suivre".',
      'isOpen': false,
    },
    {
      'question': 'Comment supprimer mon compte ?',
      'answer':
          'Allez dans Profil > Informations personnelles, puis faites défiler jusqu\'en bas et appuyez sur "Supprimer mon compte".',
      'isOpen': false,
    },
  ];

  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          "Aide & Support",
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
              SizedBox(height: 20),

              // Header card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9B8AC4), Color(0xFFB8A8E8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.support_agent,
                      size: 48,
                      color: Colors.white,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Comment pouvons-nous vous aider ?",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Consultez la FAQ ou contactez-nous",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // FAQ Section
              Text(
                "Questions fréquentes",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),

              ...List.generate(_faqItems.length, (index) {
                final item = _faqItems[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 10),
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
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _faqItems[index]['isOpen'] =
                                !_faqItems[index]['isOpen'];
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item['question'],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                item['isOpen']
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: Color(0xFFECC77D),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (item['isOpen'])
                        Padding(
                          padding:
                              EdgeInsets.only(left: 16, right: 16, bottom: 16),
                          child: Text(
                            item['answer'],
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 30),

              // Contact Section
              Text(
                "Nous contacter",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),

              // Subject
              Text(
                "Sujet",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 8),
              Container(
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
                child: TextField(
                  controller: _subjectController,
                  decoration: InputDecoration(
                    hintText: "Ex: Problème de connexion",
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    prefixIcon: Icon(Icons.subject, color: Color(0xFFECC77D), size: 22),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Message
              Text(
                "Message",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 8),
              Container(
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
                child: TextField(
                  controller: _messageController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Décrivez votre problème...",
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Send button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_subjectController.text.isNotEmpty &&
                        _messageController.text.isNotEmpty) {
                      _subjectController.clear();
                      _messageController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Message envoyé ! Nous vous répondrons rapidement."),
                          backgroundColor: Color(0xFF8DC9A3),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  icon: Icon(Icons.send, color: Colors.white, size: 20),
                  label: Text(
                    "Envoyer",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B8AC4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              SizedBox(height: 30),

              // Contact info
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
                    _buildContactRow(Icons.email_outlined, "support@myshelf.com"),
                    SizedBox(height: 16),
                    _buildContactRow(Icons.schedule, "Lun - Ven, 9h - 18h"),
                    SizedBox(height: 16),
                    _buildContactRow(Icons.info_outline, "Version 1.0.0"),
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

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(0xFFF5E9D3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Color(0xFFECC77D), size: 20),
        ),
        SizedBox(width: 14),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
