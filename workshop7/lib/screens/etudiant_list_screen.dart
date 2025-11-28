import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EtudiantListScreen extends StatefulWidget {
  final int classeId;
  final String classeNom;

  const EtudiantListScreen({
    super.key,
    required this.classeId,
    required this.classeNom,
  });

  @override
  State<EtudiantListScreen> createState() => _EtudiantListScreenState();
}

class _EtudiantListScreenState extends State<EtudiantListScreen> {
  final Color primaryColor = Colors.blue;
  final Color backgroundColor = const Color(0xFFf8f9fa);

  List etudiants = [];
  bool isLoading = true;
  bool hasError = false;
  final GlobalKey<FormState> _etudiantFormKey = GlobalKey<FormState>();
  final String baseUrl = "http://localhost:8088";

  @override
  void initState() {
    super.initState();
    getEtudiantsByClasse();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> getEtudiantsByClasse() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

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
        _showSnack("${etudiants.length} étudiant(s) chargé(s)");
      } else {
        setState(() {
          hasError = true;
        });
        _showSnack("Erreur serveur: ${res.statusCode}", isError: true);
      }
    } catch (e) {
      setState(() {
        hasError = true;
      });
      _showSnack("Erreur de connexion: $e", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> addOrUpdateEtudiant({
    int? id,
    required String prenom,
    required String nom,
    required String dateNais,
    required String lieuNais,
  }) async {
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
        "classe": {"id": widget.classeId},
      });

      final res = await (method == "POST"
          ? http.post(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData)
          : http.put(Uri.parse(url),
              headers: {"Content-Type": "application/json"}, body: bodyData));

      if (res.statusCode == 200 || res.statusCode == 201) {
        getEtudiantsByClasse();
        _showSnack(id == null
            ? "Étudiant ajouté avec succès"
            : "Étudiant modifié avec succès");
      } else {
        _showSnack("Erreur lors de l'opération: ${res.statusCode}",
            isError: true);
      }
    } catch (e) {
      _showSnack("Erreur: $e", isError: true);
    }
  }

  Future<void> deleteEtudiant(int id) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/api/etudiants/$id"));
      if (res.statusCode == 200) {
        getEtudiantsByClasse();
        _showSnack("Étudiant supprimé avec succès");
      } else {
        _showSnack("Erreur de suppression: ${res.statusCode}", isError: true);
      }
    } catch (e) {
      _showSnack("Erreur: $e", isError: true);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(isEditing ? Icons.edit : Icons.person_add,
                color: primaryColor),
            const SizedBox(width: 8),
            Text(
              isEditing ? "Modifier l'étudiant" : "Ajouter un étudiant",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _etudiantFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Classe: ${widget.classeNom}",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: prenomController,
                  decoration: InputDecoration(
                    labelText: "Prénom *",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: "Nom *",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.badge_outlined, color: primaryColor),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lieuController,
                  decoration: InputDecoration(
                    labelText: "Lieu de naissance *",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.place_outlined, color: primaryColor),
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Champ obligatoire" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Date de naissance *",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.calendar_today_outlined,
                        color: primaryColor),
                    suffixIcon:
                        Icon(Icons.arrow_drop_down, color: primaryColor),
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
              backgroundColor: primaryColor,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange),
            SizedBox(width: 8),
            Text("Confirmer la suppression"),
          ],
        ),
        content: Text("Voulez-vous vraiment supprimer $nom ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              deleteEtudiant(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Étudiants - ${widget.classeNom}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: getEtudiantsByClasse,
            tooltip: "Actualiser",
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête
            _buildHeader(),
            const SizedBox(height: 20),

            // Indicateur de chargement/erreur
            if (isLoading) _buildLoadingState(),
            if (hasError && !isLoading) _buildErrorState(),

            // Contenu principal
            if (!isLoading && !hasError)
              Expanded(
                child: etudiants.isEmpty
                    ? _buildEmptyState()
                    : _buildEtudiantsList(),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showEtudiantDialog(),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildHeader() {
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
              Icons.school,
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
                  "Classe: ${widget.classeNom}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${etudiants.length} étudiant(s) inscrit(s)",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Gérez les étudiants de cette classe",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 16),
            const Text(
              "Chargement des étudiants...",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Expanded(
      child: Center(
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
              "Impossible de charger les étudiants",
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: getEtudiantsByClasse,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text("Réessayer"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              "Aucun étudiant dans cette classe",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              "Commencez par ajouter un étudiant",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEtudiantsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Liste des étudiants',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${etudiants.length}',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: etudiants.length,
            itemBuilder: (context, index) {
              final e = etudiants[index];
              return _buildEtudiantCard(e, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEtudiantCard(Map etudiant, int index) {
    final nomComplet = "${etudiant['prenom']} ${etudiant['nom']}";
    final dateNaissance = etudiant['dateNais'] ?? 'Non renseignée';
    final lieuNaissance = etudiant['lieuNais'] ?? 'Non renseigné';
    final nce = etudiant['id'] ?? 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              // Avatar avec numéro
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primaryColor.withOpacity(0.8),
                      primaryColor.withOpacity(0.6),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Informations étudiant
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nomComplet,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.badge, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text(
                          "NCE: $nce",
                          style:
                              TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.cake, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Né le $dateNaissance à $lieuNaissance",
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: primaryColor),
                    onPressed: () => showEtudiantDialog(etudiant: etudiant),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      if (etudiant["id"] != null) {
                        _showDeleteConfirmation(
                          etudiant["id"],
                          nomComplet,
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
