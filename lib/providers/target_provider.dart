import 'package:flutter/material.dart';
import '../models/saving_target.dart';
import '../services/database_helper.dart';

class TargetProvider with ChangeNotifier {
  List<SavingTarget> _targets = [];
  bool _isLoading = false;

  List<SavingTarget> get targets => _targets;
  bool get isLoading => _isLoading;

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

  // Ambil semua data dari SQLite
  Future<void> fetchTargets() async {
    _isLoading = true;
    notifyListeners();

    try {
      _targets = await DatabaseHelper.instance.getAllTargets();
    } catch (e) {
      debugPrint('Error fetchTargets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tambah target tabungan baru
  Future<void> addTarget(SavingTarget target) async {
    await DatabaseHelper.instance.insertTarget(target);
    await fetchTargets();
  }

  // Update data target (termasuk saat setor tabungan)
  Future<void> updateTarget(SavingTarget target) async {
    await DatabaseHelper.instance.updateTarget(target);
    await fetchTargets();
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
    await DatabaseHelper.instance.deleteTarget(id);
    await fetchTargets();
  }
}