import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/saving_target.dart';
import '../providers/target_provider.dart';
import '../widgets/deposit_sheet.dart';
import 'edit_target_screen.dart';

class DetailTargetScreen extends StatelessWidget {
  final int targetId;

  const DetailTargetScreen({super.key, required this.targetId});

  String _formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  Future<void> _confirmDelete(BuildContext context, SavingTarget target) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Target Tabungan?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus target "${target.title}"? Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await Provider.of<TargetProvider>(context, listen: false)
          .deleteTarget(target.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Target "${target.title}" berhasil dihapus'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TargetProvider>(
      builder: (context, provider, child) {
        final index = provider.targets.indexWhere((t) => t.id == targetId);
        if (index == -1) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Target')),
            body: const Center(child: Text('Data target tidak ditemukan.')),
          );
        }

        final target = provider.targets[index];
        final progress = target.progress;
        final percentage = (progress * 100).toStringAsFixed(1);
        final remaining = (target.targetAmount - target.currentAmount)
            .clamp(0.0, double.infinity);
        final isCompleted = target.currentAmount >= target.targetAmount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Target Tabungan'),
            backgroundColor: const Color(0xFF0F766E),
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Ubah Target',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditTargetScreen(target: target),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Hapus Target',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, target),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(
                              label: Text(target.category),
                              backgroundColor: const Color(0xFFCCFBF1),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? Colors.green.shade100
                                    : Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isCompleted ? 'Tercapai' : 'Sedang Berjalan',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCompleted
                                      ? Colors.green.shade800
                                      : Colors.amber.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          target.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Progres Tabungan'),
                            Text(
                              '$percentage%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF0F766E),
                            ),
                          ),
                        ),
                        const Divider(height: 32),
                        _buildInfoRow(
                          'Dana Terkumpul',
                          _formatRupiah(target.currentAmount),
                          valueColor: const Color(0xFF0F766E),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Nominal Target',
                          _formatRupiah(target.targetAmount),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Sisa Kekurangan',
                          _formatRupiah(remaining),
                          valueColor: Colors.deepOrange,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow('Tenggat Waktu', target.deadline),
                        const SizedBox(height: 12),
                        _buildInfoRow('Tanggal Dibuat', target.createdAt),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) => DepositSheet(target: target),
                    );
                  },
                  icon: const Icon(Icons.add_card),
                  label: const Text('Tambah Setoran Tabungan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditTargetScreen(target: target),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Ubah Rincian Target'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F766E),
                    side: const BorderSide(color: Color(0xFF0F766E)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}