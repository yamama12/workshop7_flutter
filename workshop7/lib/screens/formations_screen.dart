import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FormationScreen extends StatefulWidget {
  const FormationScreen({super.key});

  @override
  State<FormationScreen> createState() => _FormationScreenState();
}

class _FormationScreenState extends State<FormationScreen> {
  final String apiUrl = "http://localhost:8088/formations";
  final Color primaryColor = Colors.blue; // Couleur bleue cohérente
  List formations = [];
  bool isLoading = true;
  final TextEditingController _titreController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getFormations();
  }

  @override
  void dispose() {
    _titreController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );
    }
  }

  Future<void> getFormations() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        setState(() {
          formations = json.decode(res.body);
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> addFormation() async {
    if (_titreController.text.isEmpty) {
      _showSnack("Veuillez saisir un titre", isError: true);
      return;
    }

    try {
      final res = await http.post(
        Uri.parse('$apiUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'titre': _titreController.text}),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        Navigator.pop(context);
        _titreController.clear();
        await getFormations();
        _showSnack("Formation ajoutée avec succès");
      } else {
        _showSnack("Échec de l'ajout", isError: true);
      }
    } catch (e) {
      _showSnack("Erreur réseau", isError: true);
    }
  }

  void _showAddFormationDialog() {
    _titreController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nouvelle Formation"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titreController,
              decoration: const InputDecoration(
                labelText: "Titre de la formation",
                hintText: "Ex: Licence en Informatique",
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: addFormation,
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: const Text("Ajouter", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Formations"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: getFormations,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.school, color: primaryColor, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Formations Académiques",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "${formations.length} formation(s)",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Contenu principal
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : formations.isEmpty
                      ? _buildEmptyState()
                      : _buildFormationsList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddFormationDialog,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "Aucune formation",
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text("Ajoutez votre première formation"),
        ],
      ),
    );
  }

  Widget _buildFormationsList() {
    return Column(
      children: [
        Row(
          children: [
            const Text('Liste des formations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            Chip(
              label: Text('${formations.length}'),
              backgroundColor: primaryColor.withOpacity(0.1),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: formations.length,
            itemBuilder: (context, index) {
              final formation = formations[index];
              return _buildFormationCard(formation, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFormationCard(Map formation, int index) {
    final titre = formation["titre"] ?? "Titre inconnu";

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: primaryColor,
          child: Text(
            '${index + 1}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          titre,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text("ID: ${formation["id"] ?? ""}"),
        trailing: Icon(Icons.arrow_forward, color: primaryColor),
      ),
    );
  }
}
