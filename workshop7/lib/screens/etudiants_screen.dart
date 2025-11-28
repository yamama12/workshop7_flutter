import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EtudiantScreen extends StatefulWidget {
  const EtudiantScreen({super.key});

  @override
  State<EtudiantScreen> createState() => _EtudiantScreenState();
}

class _EtudiantScreenState extends State<EtudiantScreen> {
  List classes = [];
  List etudiants = [];
  int? selectedClasse;
  Future<void>? _classesFuture;

  final TextEditingController newClasseController = TextEditingController();
  final TextEditingController newClasseControllernb = TextEditingController();

  final String baseUrl = "http://localhost:8088";
  final GlobalKey<FormState> _etudiantFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _classesFuture = getClasses();
  }

  @override
  void dispose() {
    newClasseController.dispose();
    newClasseControllernb.dispose();
    super.dispose();
  }

  Future<void> getClasses() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        setState(() {
          classes = json.decode(res.body);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de chargement des classes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> getEtudiantsByClasse() async {
    if (selectedClasse == null) return;
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/etudiants/classe/$selectedClasse"),
      );
      if (res.statusCode == 200) {
        setState(() {
          etudiants = json.decode(res.body);
          etudiants.sort((a, b) => (a["nom"] ?? "").compareTo(b["nom"] ?? ""));
        });
      } else {
        etudiants.clear();
      }
    } catch (e) {
      debugPrint("Exception getEtudiantsByClasse: $e");
    }
  }

  Future<void> addOrUpdateEtudiant({
    int? id,
    required String prenom,
    required String nom,
    required String dateNais,
    required String lieuNais,
  }) async {
    if (selectedClasse == null) return;
    final url = id == null
        ? "$baseUrl/api/etudiants/add"
        : "$baseUrl/api/etudiants/$id";
    final method = id == null ? "POST" : "PUT";

    try {
      final bodyData = json.encode({
        "prenom": prenom,
        "nom": nom,
        "dateNais": dateNais,
        "lieuNais": lieuNais,
        "classe": {"id": selectedClasse},
      });

      final res = await (method == "POST"
          ? http.post(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData)
          : http.put(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData));

      if (res.statusCode == 200 || res.statusCode == 201) {
        getEtudiantsByClasse();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(id == null
                  ? "Étudiant ajouté avec succès"
                  : "Étudiant modifié avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception addOrUpdateEtudiant: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> deleteEtudiant(int id) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/api/etudiants/$id"));
      if (res.statusCode == 200) {
        getEtudiantsByClasse();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Étudiant supprimé avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Exception deleteEtudiant: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void showEtudiantDialog({Map? etudiant}) {
    final prenomController = TextEditingController(text: etudiant?["prenom"]);
    final nomController = TextEditingController(text: etudiant?["nom"]);
    final dateController = TextEditingController(text: etudiant?["dateNais"]);
    final lieuController = TextEditingController(text: etudiant?["lieuNais"]);
    final bool isEditing = etudiant != null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          isEditing ? "Modifier étudiant" : "Ajouter un étudiant",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _etudiantFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: prenomController,
                  decoration: const InputDecoration(
                    labelText: "Prénom",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: "Nom",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lieuController,
                  decoration: const InputDecoration(
                    labelText: "Lieu de naissance",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Date de naissance",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1970),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      dateController.text =
                          picked.toIso8601String().split('T')[0];
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_etudiantFormKey.currentState!.validate()) {
                addOrUpdateEtudiant(
                  id: etudiant?["id"],
                  prenom: prenomController.text,
                  nom: nomController.text,
                  dateNais: dateController.text,
                  lieuNais: lieuController.text,
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text(isEditing ? "Modifier" : "Ajouter"),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(int id, String nom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text("Voulez-vous vraiment supprimer $nom ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              deleteEtudiant(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Étudiants"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Sélection de classe
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Sélection de la classe",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder(
                      future: _classesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        return DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            labelText: "Choisir une classe",
                            border: OutlineInputBorder(),
                          ),
                          value: selectedClasse,
                          items: classes.map<DropdownMenuItem<int>>((c) {
                            return DropdownMenuItem<int>(
                              value: c["id"],
                              child: Text(
                                  '${c["nomClass"] ?? "Classe inconnue"} (${c["nbr_etud"] ?? 0} étudiants)'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedClasse = value;
                              etudiants.clear();
                              getEtudiantsByClasse();
                            });
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // En-tête étudiants
            if (selectedClasse != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Étudiants (${etudiants.length})",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => showEtudiantDialog(),
                    icon: const Icon(Icons.person_add, size: 20),
                    label: const Text("Ajouter"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Liste des étudiants
            Expanded(
              child: selectedClasse == null
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.school,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            "Sélectionnez une classe",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : etudiants.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "Aucun étudiant dans cette classe",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: etudiants.length,
                          itemBuilder: (context, index) {
                            final e = etudiants[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue[50],
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.blue[800],
                                  ),
                                ),
                                title: Text(
                                  "${e["prenom"] ?? ""} ${e["nom"] ?? ""}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("NCE: ${e["id"] ?? "?"}"),
                                    Text(
                                      "Né le ${e["dateNais"] ?? "?"} à ${e["lieuNais"] ?? "?"}",
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () =>
                                          showEtudiantDialog(etudiant: e),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        if (e["id"] != null) {
                                          _showDeleteConfirmation(
                                            e["id"],
                                            "${e["prenom"]} ${e["nom"]}",
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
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
