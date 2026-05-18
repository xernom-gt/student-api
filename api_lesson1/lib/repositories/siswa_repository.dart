import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/siswa_model.dart';

class SiswaRepository {
  final String baseUrl = "http://localhost:3000/siswa";

  // GET: Ambil data siswa
  Future<List<Siswa>> fetchSiswa() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((item) => Siswa.fromJson(item)).toList();
    } else {
      throw Exception("Gagal mengambil data");
    }
  }

  // POST: Tambah data siswa
  Future<bool> addSiswa(Siswa siswa) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode(siswa.toJson()),
    );
    
    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    } else {
      try {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData.containsKey('message')) {
          throw Exception(responseData['message']);
        }
      } catch (_) {}
      throw Exception("Gagal menambah data siswa (Error ${response.statusCode})");
    }
  }

  // PUT: Update data siswa
  Future<bool> updateSiswa(Siswa siswa) async {
    if (siswa.id == null) return false;
    final response = await http.put(
      Uri.parse("$baseUrl/${siswa.id}"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(siswa.toJson()),
    );
    return response.statusCode == 200;
  }

  // DELETE: Hapus data siswa berdasarkan ID
  Future<bool> deleteSiswa(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    return response.statusCode == 200;
  }
}