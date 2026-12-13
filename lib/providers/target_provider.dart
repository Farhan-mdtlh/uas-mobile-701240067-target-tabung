import 'package:flutter/material.dart';
import '../models/saving_target.dart';
import '../services/database_helper.dart';

class TargetProvider with ChangeNotifier {
  List<SavingTarget> _targets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SavingTarget> get targets => _targets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Hitung total seluruh tabungan yang sudah terkumpul
  double get totalSavedAll {
    return _targets.fold(0.0, (sum, item) => sum + item.currentAmount);
  }

  // Hitung total keseluruhan target dana
  double get totalGoalAll {
    return _targets.fold(0.0, (sum, item) => sum + item.targetAmount);
  }

  // Hitung jumlah target yang sudah lunas/tercapai
  int get completedCount {
    return _targets.where((item) => item.currentAmount >= item.targetAmount).length;
  }

  // Ambil semua data dari SQLite dengan penanganan loading & error
  Future<void> fetchTargets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _targets = await DatabaseHelper.instance.getAllTargets();
    } catch (e) {
      _errorMessage = 'Gagal memuat data tabungan: $e';
      debugPrint('Error fetchTargets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tambah target tabungan baru
  Future<void> addTarget(SavingTarget target) async {
    try {
      _errorMessage = null;
      await DatabaseHelper.instance.insertTarget(target);
      await fetchTargets();
    } catch (e) {
      _errorMessage = 'Gagal menambah target: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Update data target (termasuk saat ubah detail atau setor tabungan)
  Future<void> updateTarget(SavingTarget target) async {
    try {
      _errorMessage = null;
      await DatabaseHelper.instance.updateTarget(target);
      await fetchTargets();
    } catch (e) {
      _errorMessage = 'Gagal memperbarui target: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Tambah nominal setoran ke target tertentu
  Future<void> addDeposit(SavingTarget target, double amount) async {
    final updatedTarget = SavingTarget(
      id: target.id,
      title: target.title,
      targetAmount: target.targetAmount,
      currentAmount: target.currentAmount + amount,
      deadline: target.deadline,
      category: target.category,
      createdAt: target.createdAt,
    );
    await updateTarget(updatedTarget);
  }

  // Hapus target tabungan
  Future<void> deleteTarget(int id) async {
    try {
      _errorMessage = null;
      await DatabaseHelper.instance.deleteTarget(id);
      await fetchTargets();
    } catch (e) {
      _errorMessage = 'Gagal menghapus target: $e';
      notifyListeners();
      rethrow;
    }
  }
}