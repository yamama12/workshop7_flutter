import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/screens/NoteClasseScreen.dart';

class NoteDepartementScreen extends StatefulWidget {
  const NoteDepartementScreen({super.key});

  @override
  State<NoteDepartementScreen> createState() => _NoteDepartementScreenState();
}

class _NoteDepartementScreenState extends State<NoteDepartementScreen> {
  final String baseUrl = "http://localhost:8088";
  List departements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDepartements();
  }

  Future<void> _fetchDepartements() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/departements"));
      if (res.statusCode == 200) {
        setState(() => departements = json.decode(res.body));
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Échec du chargement des départements"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur de connexion : $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _navigate(Map dep) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteClasseScreen(
          depId: dep["id"],
          depNom: dep["nomDept"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Départements"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : departements.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Aucun département',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Départements (${departements.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: departements.length,
                          itemBuilder: (context, index) {
                            final dep = departements[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                onTap: () => _navigate(dep),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue[50],
                                  child: Icon(
                                    Icons.business,
                                    color: Colors.blue[800],
                                  ),
                                ),
                                title: Text(
                                  dep["nomDept"] ?? "Département inconnu",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Text("ID: ${dep["id"] ?? 'N/A'}"),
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
