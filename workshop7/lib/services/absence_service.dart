import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tp7_front/models/absence.dart';

class AbsenceService {
  final String baseUrl = "http://localhost:8088/api/absences";

  // Récupérer toutes les absences
  Future<List<Absence>> getAll() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Absence.fromJson(json)).toList();
      } else {
        throw Exception('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Erreur getAll: $e');
      rethrow;
    }
  }

  // Récupérer les absences par NCE (étudiant)
  Future<List<Absence>> getAbsencesByNce(int nce) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/etudiant/$nce'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Absence.fromJson(json)).toList();
      } else {
        throw Exception('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Erreur getAbsencesByNce: $e');
      rethrow;
    }
  }

  // Insérer une nouvelle absence
  Future<Absence> insert(Absence absence) async {
    try {
      print('=== ENVOI ABSENCE ===');
      print('URL: $baseUrl/add');
      print('Données: ${json.encode(absence.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/add'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(absence.toJson()),
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return Absence.fromJson(json.decode(response.body));
      } else {
        throw Exception('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Erreur insert: $e');
      rethrow;
    }
  }

  // Supprimer une absence
  Future<void> delete(Absence absence) async {
    try {
      final absenceId = {
        'codMat': absence.codMat,
        'nce': absence.nce,
        'dateA': absence.dateA,
      };

      print('=== SUPPRESSION ABSENCE ===');
      print('Données: ${json.encode(absenceId)}');

      final response = await http.delete(
        Uri.parse('$baseUrl/delete'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(absenceId),
      );

      print('Status Code: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Erreur delete: $e');
      rethrow;
    }
  }
}
