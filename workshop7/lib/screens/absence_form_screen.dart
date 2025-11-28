import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:tp7_front/models/absence.dart';
import 'package:tp7_front/services/absence_service.dart';

class AbsenceFormScreen extends StatefulWidget {
  final Map etudiant;
  final VoidCallback onAbsenceAdded;

  const AbsenceFormScreen({
    super.key,
    required this.etudiant,
    required this.onAbsenceAdded,
  });

  @override
  State<AbsenceFormScreen> createState() => _AbsenceFormScreenState();
}

class _AbsenceFormScreenState extends State<AbsenceFormScreen> {
  final AbsenceService service = AbsenceService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List matieres = [];
  Map<String, dynamic>? selectedMatiere;
  List<Absence> absencesEtudiant = [];
  bool isAbsencesLoading = true;
  Map<String, dynamic>? selectedFilterMatiere;

  final String baseUrl = "http://localhost:8088";
  final _dateController = TextEditingController();
  final _nhaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMatieres();
    _loadAbsencesEtudiant();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _nhaController.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
      }
    } catch (e) {
      _showSnack("Erreur chargement matières : $e");
    }
  }

  Future<void> _loadAbsencesEtudiant() async {
    setState(() => isAbsencesLoading = true);
    try {
      final nce = widget.etudiant["id"] as int;
      final list = await service.getAbsencesByNce(nce);
      setState(() {
        absencesEtudiant = list;
        absencesEtudiant.sort((a, b) => b.dateA.compareTo(a.dateA));
      });
    } catch (e) {
      _showSnack("Erreur de chargement des absences : $e");
    } finally {
      setState(() => isAbsencesLoading = false);
    }
  }

  List<Absence> get filteredAbsences {
    if (selectedFilterMatiere == null ||
        selectedFilterMatiere!['codMat'] == -1) {
      return absencesEtudiant;
    }
    final int filterCodMat = selectedFilterMatiere!["codMat"];
    return absencesEtudiant
        .where((absence) => absence.codMat == filterCodMat)
        .toList();
  }

  Future<void> _insertAbsence() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedMatiere == null) {
      _showSnack("Veuillez sélectionner une matière.");
      return;
    }

    try {
      final nce = widget.etudiant["id"];
      final codMat = selectedMatiere!["codMat"];
      final nha = int.tryParse(_nhaController.text);

      if (nha == null || nha <= 0) {
        _showSnack("Nombre d'heures invalide");
        return;
      }

      final abs = Absence(
        codMat: codMat is int ? codMat : int.parse(codMat.toString()),
        nce: nce is int ? nce : int.parse(nce.toString()),
        dateA: _dateController.text,
        nha: nha,
        etudiantId: 0,
      );

      await service.insert(abs);
      _clearFields();
      _loadAbsencesEtudiant();
      widget.onAbsenceAdded();
      _showSnack("Absence ajoutée avec succès !");
    } catch (e) {
      _showSnack("Erreur d'ajout : $e");
    }
  }

  Future<void> _deleteAbsence(Absence abs) async {
    try {
      await service.delete(abs);
      _loadAbsencesEtudiant();
      _showSnack("Absence supprimée");
    } catch (e) {
      _showSnack("Erreur de suppression : $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _clearFields() {
    setState(() {
      selectedMatiere = null;
    });
    _dateController.clear();
    _nhaController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final etudiant = widget.etudiant;
    return Scaffold(
      appBar: AppBar(
        title: Text('Absences - ${etudiant['nom']} ${etudiant['prenom']}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Formulaire d'ajout
            _buildAbsenceForm(),

            const SizedBox(height: 24),

            // Liste des absences
            _buildAbsencesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsenceForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Nouvelle absence",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 16),

              // Matière
              DropdownButtonFormField<Map<String, dynamic>>(
                decoration: const InputDecoration(
                  labelText: "Matière",
                  border: OutlineInputBorder(),
                ),
                value: selectedMatiere,
                items:
                    matieres.map<DropdownMenuItem<Map<String, dynamic>>>((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(m['intMat'] ?? 'Matière inconnue'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMatiere = value;
                  });
                },
                validator: (value) =>
                    value == null ? "Sélection obligatoire" : null,
              ),
              const SizedBox(height: 16),

              // Date
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _selectDate(context),
                validator: (value) =>
                    value!.isEmpty ? "Date obligatoire" : null,
              ),
              const SizedBox(height: 16),

              // Heures
              TextFormField(
                controller: _nhaController,
                decoration: const InputDecoration(
                  labelText: 'Nombre d\'heures',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Heures obligatoires';
                  if (int.tryParse(value) == null || int.parse(value)! <= 0)
                    return 'Nombre invalide';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Bouton
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _insertAbsence,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Ajouter l\'absence'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAbsencesList() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Absences (${filteredAbsences.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildMatiereFilter(),
            ],
          ),
          const SizedBox(height: 16),
          isAbsencesLoading
              ? const Center(child: CircularProgressIndicator())
              : filteredAbsences.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            selectedFilterMatiere == null
                                ? 'Aucune absence'
                                : 'Aucune absence pour cette matière',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Expanded(
                      child: ListView.builder(
                        itemCount: filteredAbsences.length,
                        itemBuilder: (context, index) {
                          final a = filteredAbsences[index];
                          final matiereNom = matieres.firstWhere(
                            (m) => m['codMat'] == a.codMat,
                            orElse: () => {'intMat': 'Matière ${a.codMat}'},
                          )['intMat'];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${a.nha}h',
                                    style: TextStyle(
                                      color: Colors.blue[800],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                matiereNom,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text('Le ${a.dateA}'),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteAbsence(a),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildMatiereFilter() {
    final List<Map<String, dynamic>?> filterOptions = [
      {'codMat': -1, 'intMat': 'Toutes'}
    ];
    filterOptions.addAll(matieres.cast<Map<String, dynamic>>());

    final currentValue = selectedFilterMatiere ??
        filterOptions.firstWhere(
          (m) => m!['codMat'] == -1,
          orElse: () => filterOptions.first,
        );

    return Container(
      width: 180,
      child: DropdownButtonFormField<Map<String, dynamic>?>(
        decoration: const InputDecoration(
          labelText: "Filtrer",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        value: selectedFilterMatiere ??
            filterOptions.firstWhere(
              (m) => m!['codMat'] == -1,
              orElse: () => filterOptions.first,
            ),
        items: filterOptions.map<DropdownMenuItem<Map<String, dynamic>?>>((m) {
          return DropdownMenuItem(
            value: m,
            child: Text(
              m!['intMat'] ?? 'Matière inconnue',
              style: const TextStyle(fontSize: 14),
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedFilterMatiere =
                (value != null && value['codMat'] == -1) ? null : value;
          });
        },
      ),
    );
  }
}
