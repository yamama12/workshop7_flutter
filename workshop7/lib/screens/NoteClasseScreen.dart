import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteStudentScreen.dart';

class NoteClasseScreen extends StatefulWidget {
  final int depId;
  final String depNom;

  const NoteClasseScreen({
    super.key,
    required this.depId,
    required this.depNom,
  });

  @override
  State<NoteClasseScreen> createState() => _NoteClasseScreenState();
}

class _NoteClasseScreenState extends State<NoteClasseScreen> {
  final String baseUrl = "http://localhost:8088";
  List classes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchClasses();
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

  Future<void> _fetchClasses() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/classes"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          classes = data;
          classes.sort(
              (a, b) => (a["nomClass"] ?? "").compareTo(b["nomClass"] ?? ""));
        });
      }
    } catch (e) {
      _showSnack("Erreur de chargement des classes : $e", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigateToEtudiantList(Map classe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteStudentScreen(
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
        title: Text('Classes - ${widget.depNom}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Classes disponibles (${classes.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : classes.isEmpty
                    ? Center(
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
                              'Aucune classe disponible',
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
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Text(
                                  "${classe["nbr_etud"] ?? 0} étudiants",
                                  style: const TextStyle(fontSize: 12),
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
