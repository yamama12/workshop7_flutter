import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/models/note.dart';
import 'package:tp7_front/screens/DashboardScreen.dart';
import 'package:tp7_front/services/note_api_service.dart';

class NoteFormScreen extends StatefulWidget {
  final Map etudiant;
  final VoidCallback onNoteAdded;

  const NoteFormScreen({
    super.key,
    required this.etudiant,
    required this.onNoteAdded,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final NoteApiService service = NoteApiService();
  final Color primaryColor = Colors.blue; // Couleur bleue cohérente
  final Color backgroundColor = const Color(0xFFf8f9fa);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List matieres = [];
  Map<String, dynamic>? selectedMatiere;
  List<Note> notesEtudiant = [];
  bool isNotesLoading = true;
  bool hasError = false;
  Map<String, dynamic>? selectedFilterMatiere;
  final String baseUrl = "http://localhost:8088";
  double? valeurNote;

  @override
  void initState() {
    super.initState();
    _fetchMatieres();
    _loadNotesEtudiant();
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _fetchMatieres() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/matieres"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          matieres = data;
        });
      } else {
        _showSnack("Erreur chargement matières: ${res.statusCode}",
            isError: true);
      }
    } catch (e) {
      _showSnack("Erreur chargement matières : $e", isError: true);
    }
  }

  Future<void> _loadNotesEtudiant() async {
    setState(() {
      isNotesLoading = true;
      hasError = false;
    });

    try {
      final nce = widget.etudiant["id"] as int;
      final list = await service.getNotesByNce(nce);
      setState(() {
        notesEtudiant = list;
      });
    } catch (e) {
      setState(() {
        hasError = true;
      });
      _showSnack("Erreur de chargement des notes : $e", isError: true);
    } finally {
      setState(() => isNotesLoading = false);
    }
  }

  List<Note> get filteredNotes {
    if (selectedFilterMatiere == null ||
        selectedFilterMatiere!['codMat'] == -1) {
      return notesEtudiant;
    }
    final int filterCodMat = selectedFilterMatiere!["codMat"];
    return notesEtudiant.where((note) => note.codMat == filterCodMat).toList();
  }

  double get moyenneGenerale {
    if (notesEtudiant.isEmpty) return 0.0;
    double total = notesEtudiant.fold(0, (sum, n) => sum + n.valeurNote);
    return total / notesEtudiant.length;
  }

  Map<int, Map<String, dynamic>> get statistiquesParMatiere {
    Map<int, Map<String, dynamic>> stats = {};
    for (var matiere in matieres) {
      int codMat = matiere['codMat'];
      final notesMatiere =
          notesEtudiant.where((n) => n.codMat == codMat).toList();
      if (notesMatiere.isNotEmpty) {
        double total = notesMatiere.fold(0, (sum, n) => sum + n.valeurNote);
        double moyenne = total / notesMatiere.length;
        double min = notesMatiere
            .map((n) => n.valeurNote)
            .reduce((a, b) => a < b ? a : b);
        double max = notesMatiere
            .map((n) => n.valeurNote)
            .reduce((a, b) => a > b ? a : b);
        stats[codMat] = {
          'nomMatiere': matiere['intMat'],
          'nombre': notesMatiere.length,
          'moyenne': moyenne,
          'total': total,
          'min': min,
          'max': max,
        };
      }
    }
    return stats;
  }

  Future<void> _insertNote() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedMatiere == null) {
      _showSnack("Veuillez sélectionner une matière.", isError: true);
      return;
    }

    try {
      final nce = widget.etudiant["id"];
      final codMat = selectedMatiere!["codMat"];

      if (nce == null || codMat == null || valeurNote == null) {
        _showSnack("Erreur: Données manquantes", isError: true);
        return;
      }

      final note = Note(nce: nce, codMat: codMat, valeurNote: valeurNote!);
      await service.insert(note);
      await _loadNotesEtudiant();
      widget.onNoteAdded();
      _showSnack("Note ajoutée pour ${widget.etudiant['nom']} !");

      setState(() {
        valeurNote = null;
        selectedMatiere = null;
      });
      _formKey.currentState!.reset();
    } catch (e) {
      _showSnack("Erreur d'ajout : $e", isError: true);
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      await service.delete(note);
      await _loadNotesEtudiant();
      _showSnack("Note supprimée");
    } catch (e) {
      _showSnack("Erreur de suppression : $e", isError: true);
    }
  }

  Future<void> _editNoteDialog(Note note) async {
    double? newValue = note.valeurNote;
    final TextEditingController controller =
        TextEditingController(text: newValue.toString());
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.edit_note, color: primaryColor),
            const SizedBox(width: 10),
            const Text("Modifier la Note"),
          ],
        ),
        content: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Modifier la note de ${_getMatiereName(note.codMat)}",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Nouvelle valeur",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  prefixIcon: Icon(Icons.score, color: primaryColor),
                ),
                onChanged: (v) => newValue = double.tryParse(v),
                validator: (value) =>
                    value == null || double.tryParse(value) == null
                        ? "Entrez un nombre valide"
                        : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (dialogFormKey.currentState!.validate() && newValue != null) {
                try {
                  await service.update(Note(
                    nce: note.nce,
                    codMat: note.codMat,
                    valeurNote: newValue!,
                  ));
                  Navigator.pop(ctx);
                  await _loadNotesEtudiant();
                  _showSnack("Note modifiée avec succès");
                } catch (e) {
                  _showSnack("Erreur lors de la modification: $e",
                      isError: true);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  String _getMatiereName(int codMat) {
    try {
      return matieres.firstWhere((m) => m['codMat'] == codMat)['intMat'] ??
          'Matière inconnue';
    } catch (e) {
      return 'Matière inconnue';
    }
  }

  Color _getColorForNote(double note) {
    if (note >= 16) return Colors.green;
    if (note >= 14) return Colors.lightGreen;
    if (note >= 12) return Colors.orange;
    if (note >= 10) return Colors.amber;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final etudiant = widget.etudiant;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Notes - ${etudiant['nom']}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Voir le Dashboard',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    etudiant: widget.etudiant,
                    notesEtudiant: notesEtudiant,
                    matieres: matieres,
                    statistiquesParMatiere: statistiquesParMatiere,
                    moyenneGenerale: moyenneGenerale,
                    // Le paramètre primaryColor a été supprimé car il n'est plus nécessaire
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotesEtudiant,
            tooltip: "Actualiser",
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête étudiant
            _buildStudentHeader(etudiant),
            const SizedBox(height: 20),

            // Formulaire d'ajout de note
            _buildNoteForm(),
            const SizedBox(height: 24),

            // Liste des notes
            Expanded(child: _buildNotesContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentHeader(Map etudiant) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor.withOpacity(0.8),
            primaryColor.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${etudiant['prenom']} ${etudiant['nom']}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "NCE: ${etudiant['id']}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Classe: ${etudiant['classe']?['nomClass'] ?? 'N/A'}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Moy: ${moyenneGenerale.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Ajouter une note",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Sélection de matière
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: InputDecoration(
                  labelText: "Matière *",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  prefixIcon: Icon(Icons.menu_book, color: primaryColor),
                ),
                value: selectedMatiere,
                items:
                    matieres.map<DropdownMenuItem<Map<String, dynamic>>>((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(m['intMat'] ?? 'Matière inconnue'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => selectedMatiere = value),
                validator: (value) =>
                    value == null ? "Sélection obligatoire" : null,
              ),
              const SizedBox(height: 16),

              // Saisie de la note
              TextFormField(
                key: ValueKey(valeurNote),
                initialValue: valeurNote?.toString(),
                decoration: InputDecoration(
                  labelText: 'Note * (0.0 - 20.0)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  prefixIcon: Icon(Icons.score, color: primaryColor),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) => valeurNote = double.tryParse(v),
                validator: (value) {
                  if (value == null || double.tryParse(value) == null) {
                    return "Entrez un nombre valide";
                  }
                  final note = double.parse(value);
                  if (note < 0 || note > 20) {
                    return "La note doit être entre 0 et 20";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Bouton d'enregistrement
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _insertNote,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Enregistrer la note',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesContent() {
    if (isNotesLoading) {
      return _buildLoadingState();
    }

    if (hasError) {
      return _buildErrorState();
    }

    if (notesEtudiant.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Expanded(child: _buildNotesList()),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: primaryColor),
          const SizedBox(height: 16),
          const Text(
            "Chargement des notes...",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            "Erreur de chargement",
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const SizedBox(height: 8),
          const Text(
            "Impossible de charger les notes",
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadNotesEtudiant,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text("Réessayer"),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "Aucune note enregistrée",
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            "Commencez par ajouter une note",
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList() {
    return Column(
      children: [
        _buildMatiereFilter(),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: filteredNotes.length,
            itemBuilder: (context, index) {
              final note = filteredNotes[index];
              final matiereNom = _getMatiereName(note.codMat);
              final noteColor = _getColorForNote(note.valeurNote);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: noteColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: noteColor, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          note.valeurNote.toStringAsFixed(1),
                          style: TextStyle(
                            color: noteColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      matiereNom,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "Code: ${note.codMat}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: primaryColor),
                          onPressed: () => _editNoteDialog(note),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteNote(note),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMatiereFilter() {
    final List<Map<String, dynamic>?> filterOptions = [
      {'codMat': -1, 'intMat': 'Toutes les matières'}
    ];
    filterOptions.addAll(matieres.cast<Map<String, dynamic>>());

    final currentValue = selectedFilterMatiere ?? filterOptions.first;

    return DropdownButtonFormField<Map<String, dynamic>?>(
      decoration: InputDecoration(
        labelText: "Filtrer par matière",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        prefixIcon: Icon(Icons.filter_list, color: primaryColor),
      ),
      value: currentValue,
      items: filterOptions.map<DropdownMenuItem<Map<String, dynamic>?>>((m) {
        return DropdownMenuItem(
          value: m,
          child: Text(m!['intMat']),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedFilterMatiere =
              (value != null && value['codMat'] == -1) ? null : value;
        });
      },
    );
  }
}
