import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tp7_front/models/matiere.dart';

class MatiereScreen extends StatefulWidget {
  const MatiereScreen({super.key});

  @override
  State<MatiereScreen> createState() => _MatiereScreenState();
}

class _MatiereScreenState extends State<MatiereScreen> {
  late Future<List<Matiere>> futureMatieres;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    futureMatieres = fetchMatieres();
  }

  Future<List<Matiere>> fetchMatieres() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8088/api/matieres'),
      );

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((m) => Matiere.fromJson(m)).toList();
      } else {
        throw Exception('Impossible de charger les matières');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<void> addMatiere(String intMat, String description) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8088/api/matieres/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'intMat': intMat, 'description': description}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          futureMatieres = fetchMatieres();
        });
        _showSnackBar('Matière ajoutée avec succès', Colors.green);
      } else {
        throw Exception("Erreur lors de l'ajout");
      }
    } catch (e) {
      _showSnackBar('Erreur: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> updateMatiere(int id, String intMat, String description) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.put(
        Uri.parse('http://localhost:8088/api/matieres/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'intMat': intMat, 'description': description}),
      );

      if (response.statusCode == 200) {
        setState(() {
          futureMatieres = fetchMatieres();
        });
        _showSnackBar('Matière modifiée avec succès', Colors.green);
      } else {
        throw Exception('Erreur lors de la modification');
      }
    } catch (e) {
      _showSnackBar('Erreur: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> deleteMatiere(int id) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:8088/api/matieres/$id'),
      );

      if (response.statusCode == 200) {
        setState(() {
          futureMatieres = fetchMatieres();
        });
        _showSnackBar('Matière supprimée avec succès', Colors.green);
      } else {
        throw Exception('Erreur lors de la suppression');
      }
    } catch (e) {
      _showSnackBar('Erreur: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  void _showMatiereDialog({Matiere? matiere}) {
    final intMatController = TextEditingController(
      text: matiere?.intMat ?? '',
    );
    final descController = TextEditingController(
      text: matiere?.description ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          matiere == null ? 'Ajouter une matière' : 'Modifier la matière',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: intMatController,
              decoration: const InputDecoration(
                labelText: 'Intitulé',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final intMat = intMatController.text.trim();
              final desc = descController.text.trim();
              if (intMat.isNotEmpty && desc.isNotEmpty) {
                if (matiere == null) {
                  addMatiere(intMat, desc);
                } else {
                  updateMatiere(matiere.codMat!, intMat, desc);
                }
                Navigator.pop(context);
              } else {
                _showSnackBar(
                    'Veuillez remplir tous les champs', Colors.orange);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text(matiere == null ? 'Ajouter' : 'Modifier'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Matiere matiere) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer "${matiere.intMat}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              deleteMatiere(matiere.codMat!);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matières'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Matiere>>(
              future: futureMatieres,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Erreur: ${snapshot.error}',
                          style: const TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              futureMatieres = fetchMatieres();
                            });
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.book_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucune matière',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ajoutez votre première matière',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                } else {
                  final matieres = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: matieres.length,
                    itemBuilder: (context, index) {
                      final matiere = matieres[index];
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
                              Icons.book,
                              color: Colors.blue[800],
                            ),
                          ),
                          title: Text(
                            matiere.intMat,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(matiere.description),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () =>
                                    _showMatiereDialog(matiere: matiere),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _confirmDelete(matiere),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMatiereDialog(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
