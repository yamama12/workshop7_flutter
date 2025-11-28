import 'package:flutter/material.dart';
import 'package:tp7_front/models/note.dart';

class DashboardScreen extends StatelessWidget {
  final Map etudiant;
  final List<Note> notesEtudiant;
  final List matieres;
  final Map<int, Map<String, dynamic>> statistiquesParMatiere;
  final double moyenneGenerale;

  const DashboardScreen({
    super.key,
    required this.etudiant,
    required this.notesEtudiant,
    required this.matieres,
    required this.statistiquesParMatiere,
    required this.moyenneGenerale,
  });

  Color _getColorForNote(double note) {
    if (note >= 16) return Color(0xFF10B981); // Vert
    if (note >= 14) return Color(0xFF34D399); // Vert clair
    if (note >= 12) return Color(0xFFF59E0B); // Orange
    if (note >= 10) return Color(0xFFFBBF24); // Jaune
    return Color(0xFFEF4444); // Rouge
  }

  String _getMention(double moyenne) {
    if (moyenne >= 16) return "Très Bien 🎯";
    if (moyenne >= 14) return "Bien 👍";
    if (moyenne >= 12) return "Assez Bien 👌";
    if (moyenne >= 10) return "Passable ✅";
    return "Insuffisant ❌";
  }

  @override
  Widget build(BuildContext context) {
    final mention = _getMention(moyenneGenerale);
    final stats = statistiquesParMatiere;
    final hasNotes = notesEtudiant.isNotEmpty;

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Tableau de Bord',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: hasNotes
          ? _buildWithData(context, mention, stats)
          : _buildEmptyState(),
    );
  }

  Widget _buildWithData(BuildContext context, String mention,
      Map<int, Map<String, dynamic>> stats) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // En-tête étudiant
          _buildStudentHeader(),
          SizedBox(height: 24),

          // Section moyenne générale
          _buildMoyenneSection(mention),
          SizedBox(height: 24),

          // Statistiques rapides
          _buildStatsGrid(),
          SizedBox(height: 24),

          // Détails par matière
          _buildMatieresSection(context, stats),
        ],
      ),
    );
  }

  Widget _buildStudentHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 30,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${etudiant['prenom']} ${etudiant['nom']}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Classe: ${etudiant['classe']?['nomClass'] ?? 'N/A'}',
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'NCE: ${etudiant['id']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoyenneSection(String mention) {
    final color = _getColorForNote(moyenneGenerale);

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF3B82F6).withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Moyenne Générale',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 12),
          Text(
            moyenneGenerale.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              mention,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    final notes = notesEtudiant.map((n) => n.valeurNote).toList();
    final noteMin = notes.reduce((a, b) => a < b ? a : b);
    final noteMax = notes.reduce((a, b) => a > b ? a : b);
    final nombreMatieres = statistiquesParMatiere.length;

    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatItem(
          icon: Icons.trending_down,
          value: noteMin.toStringAsFixed(1),
          label: 'Min',
          color: Color(0xFFEF4444),
        ),
        _buildStatItem(
          icon: Icons.trending_up,
          value: noteMax.toStringAsFixed(1),
          label: 'Max',
          color: Color(0xFF10B981),
        ),
        _buildStatItem(
          icon: Icons.library_books,
          value: '$nombreMatieres',
          label: 'Matières',
          color: Color(0xFF8B5CF6),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatieresSection(
      BuildContext context, Map<int, Map<String, dynamic>> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance par matière',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        SizedBox(height: 16),
        ...stats.entries
            .map((entry) => _buildMatiereItem(context, entry))
            .toList(),
      ],
    );
  }

  Widget _buildMatiereItem(
      BuildContext context, MapEntry<int, Map<String, dynamic>> entry) {
    final stat = entry.value;
    final moyenne = stat['moyenne'] as double;
    final color = _getColorForNote(moyenne);
    final progress = moyenne / 20;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat['nomMatiere'],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${moyenne.toStringAsFixed(1)}/20',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          // Barre de progression
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                height: 8,
                width: MediaQuery.of(context).size.width * progress * 0.7,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat('Notes', '${stat['nombre']}'),
              _buildMiniStat('Min', stat['min'].toStringAsFixed(1)),
              _buildMiniStat('Max', stat['max'].toStringAsFixed(1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.assessment_outlined,
              size: 50,
              color: Color(0xFF9CA3AF),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Aucune note enregistrée',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Les notes apparaîtront ici',
            style: TextStyle(
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}
