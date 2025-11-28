import 'package:flutter/material.dart';
import 'package:tp7_front/components/drawer.dart';
import 'package:tp7_front/models/user.dart';
import 'package:tp7_front/screens/%E2%80%8ENoteDepartementScreen%E2%80%8E.dart';
import 'package:tp7_front/screens/classe_screen.dart';
import 'package:tp7_front/screens/departement_list_screen.dart';
import 'package:tp7_front/screens/etudiants_screen.dart';
import 'package:tp7_front/screens/formations_screen.dart';
import 'package:tp7_front/screens/matieres_screen.dart';

class Dashboard extends StatelessWidget {
  final User user;
  const Dashboard({required this.user, Key? key}) : super(key: key);

  Widget _buildDashboardCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Widget screen,
      required Color color}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Colors.blue;

    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Formations',
        'icon': Icons.school,
        'screen': const FormationScreen()
      },
      {'title': 'Classes', 'icon': Icons.group, 'screen': const ClasseScreen()},
      {
        'title': 'Étudiants',
        'icon': Icons.people,
        'screen': const EtudiantScreen()
      },
      {
        'title': 'Matières',
        'icon': Icons.book,
        'screen': const MatiereScreen()
      },
      {
        'title': 'Absences',
        'icon': Icons.calendar_today,
        'screen': DepartementListScreen()
      },
      {
        'title': 'Notes',
        'icon': Icons.grade,
        'screen': NoteDepartementScreen()
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de Bord"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(user: user),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête utilisateur
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: primaryColor.withOpacity(0.1),
                      child: Icon(Icons.person, color: primaryColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Bienvenue",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          Text(
                            user.email ?? 'Utilisateur',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Grille des fonctionnalités
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0,
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return _buildDashboardCard(
                    context,
                    title: item['title'],
                    icon: item['icon'],
                    screen: item['screen'],
                    color: primaryColor,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
