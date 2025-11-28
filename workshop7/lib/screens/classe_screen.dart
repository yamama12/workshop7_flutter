import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'etudiant_list_screen.dart';

class ClasseScreen extends StatefulWidget {
  const ClasseScreen({super.key});

  @override
  State<ClasseScreen> createState() => _ClasseScreenState();
}

class _ClasseScreenState extends State<ClasseScreen> {
  List classes = [];
  Future<void>? _classesFuture;

  final TextEditingController newClasseController = TextEditingController();
  final TextEditingController newClasseControllernb = TextEditingController();
  final GlobalKey<FormState> _classeFormKey = GlobalKey<FormState>();
  final String baseUrl = "http://localhost:8088";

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
          classes.sort(
              (a, b) => (a["nomClass"] ?? "").compareTo(b["nomClass"] ?? ""));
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

  Future<void> addClasse() async {
    if (newClasseController.text.isEmpty ||
        newClasseControllernb.text.isEmpty ||
        int.tryParse(newClasseControllernb.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir correctement les champs"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/api/classes/add"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "nomClass": newClasseController.text,
          "nbr_etud": int.parse(newClasseControllernb.text),
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        newClasseController.clear();
        newClasseControllernb.clear();
        await getClasses();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Classe ajoutée avec succès"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateClasse({
    required int id,
    required String nomClass,
    required int nbrEtud,
  }) async {
    try {
      final res = await http.put(
        Uri.parse("$baseUrl/api/classes/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "nomClass": nomClass,
          "nbr_etud": nbrEtud,
        }),
      );
      if (res.statusCode == 200) {
        await getClasses();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Classe modifiée avec succès"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deleteClasse(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text(
            "Êtes-vous sûr de vouloir supprimer cette classe et tous les étudiants associés ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await http.delete(Uri.parse("$baseUrl/api/classes/$id"));
        if (res.statusCode == 200) {
          await getClasses();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Classe supprimée avec succès"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void showEditClasseDialog(Map classe) {
    final nomController = TextEditingController(text: classe["nomClass"] ?? "");
    final nbrController =
        TextEditingController(text: (classe["nbr_etud"] ?? 0).toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier la classe"),
        content: Form(
          key: _classeFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(
                  labelText: "Nom de la classe",
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Champ obligatoire" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nbrController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Nombre d'étudiants",
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Champ obligatoire";
                  if (int.tryParse(val) == null) return "Doit être un nombre";
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_classeFormKey.currentState!.validate()) {
                updateClasse(
                  id: classe["id"],
                  nomClass: nomController.text,
                  nbrEtud: int.parse(nbrController.text),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }

  void _navigateToEtudiantList(Map classe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EtudiantListScreen(
          classeId: classe["id"],
          classeNom: classe["nomClass"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Classes"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Formulaire d'ajout
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Ajouter une classe",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: newClasseController,
                            decoration: const InputDecoration(
                              labelText: "Nom de la classe",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: newClasseControllernb,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Nombre d'étudiants",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: const Icon(Icons.add, color: Colors.blue),
                          onPressed: addClasse,
                          tooltip: "Ajouter la classe",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // En-tête liste
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Classes (${classes.length})",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    setState(() {
                      _classesFuture = getClasses();
                    });
                  },
                  tooltip: "Actualiser",
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Liste des classes
            Expanded(
              child: FutureBuilder(
                future: _classesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (classes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.school,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucune classe',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: classes.length,
                    itemBuilder: (context, index) {
                      final classe = classes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          onTap: () => _navigateToEtudiantList(classe),
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[50],
                            child: Icon(
                              Icons.school,
                              color: Colors.blue[800],
                            ),
                          ),
                          title: Text(
                            classe["nomClass"] ?? "Classe inconnue",
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle:
                              Text("${classe["nbr_etud"] ?? 0} étudiants"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon:
                                    const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => showEditClasseDialog(classe),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteClasse(classe["id"]),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
