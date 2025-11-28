import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/note_form_screen.dart';

class NoteStudentScreen extends StatefulWidget {
  final int classeId;
  final String classeNom;

  const NoteStudentScreen({
    super.key,
    required this.classeId,
    required this.classeNom,
  });

  @override
  State<NoteStudentScreen> createState() => _NoteStudentScreenState();
}

class _NoteStudentScreenState extends State<NoteStudentScreen> {
  final String baseUrl = "http://localhost:8088";
  List etudiants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEtudiantsByClasse();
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

  Future<void> _fetchEtudiantsByClasse() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/etudiants/classe/${widget.classeId}"),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          etudiants = data;
          etudiants.sort((a, b) => (a["nom"] ?? "").compareTo(b["nom"] ?? ""));
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des étudiants : $e", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToNoteForm(Map etudiant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormScreen(
          etudiant: etudiant,
          onNoteAdded: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Étudiants - ${widget.classeNom}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sélectionnez un étudiant (${etudiants.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            isLoading
                ? const Center(child: CircularProgressIndicator())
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
                              'Aucun étudiant dans cette classe',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: etudiants.length,
                          itemBuilder: (context, index) {
                            final etudiant = etudiants[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                onTap: () => _navigateToNoteForm(etudiant),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue[50],
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.blue[800],
                                  ),
                                ),
                                title: Text(
                                  "${etudiant['prenom']} ${etudiant['nom']}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("NCE: ${etudiant['id']}"),
                                    Text(
                                      "Né le ${etudiant['dateNais'] ?? '?'} à ${etudiant['lieuNais'] ?? '?'}",
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey,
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
