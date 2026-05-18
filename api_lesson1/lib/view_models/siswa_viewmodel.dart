import 'package:flutter/material.dart';
import '../models/siswa_model.dart';
import '../repositories/siswa_repository.dart';

class SiswaViewModel extends ChangeNotifier {
  final SiswaRepository _repo = SiswaRepository();
  List<Siswa> _listSiswa = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Siswa> get listSiswa {
    if (_searchQuery.isEmpty) return _listSiswa;
    return _listSiswa.where((siswa) {
      return siswa.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             siswa.kelas.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             siswa.nis.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }
  
  bool get isLoading => _isLoading;

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> getAllSiswa() async {
    _isLoading = true;
    notifyListeners();
    try {
      _listSiswa = await _repo.fetchSiswa();
    } catch (e) {
      debugPrint(e.toString());
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> createSiswa(String nama, String kelas, String nis) async {
    try {
      final success = await _repo.addSiswa(Siswa(nama: nama, kelas: kelas, nis: nis));
      if (success) {
        getAllSiswa();
        return null;
      }
      return "Gagal menambah data.";
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> updateSiswa(int id, String nama, String kelas, String nis) async {
    try {
      final success = await _repo.updateSiswa(Siswa(id: id, nama: nama, kelas: kelas, nis: nis));
      if (success) {
        getAllSiswa();
        return null;
      }
      return "Gagal mengubah data.";
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> removeSiswa(int id) async {
    final success = await _repo.deleteSiswa(id);
    if (success) getAllSiswa();
  }
}