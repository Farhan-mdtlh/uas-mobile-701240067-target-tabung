import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/saving_target.dart';
import '../providers/target_provider.dart';
import '../widgets/add_target_sheet.dart';
import '../widgets/deposit_sheet.dart';
import '../widgets/target_card.dart';
import 'about_screen.dart';
import 'detail_target_screen.dart';
import 'edit_target_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddTargetSheet(),
    );
  }

  void _openEditScreen(BuildContext context, SavingTarget target) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditTargetScreen(target: target),
      ),
    );
  }

  void _openDetailScreen(BuildContext context, SavingTarget target) {
    if (target.id == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTargetScreen(targetId: target.id!),
      ),
    );
  }

  void _openDepositSheet(BuildContext context, SavingTarget target) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DepositSheet(target: target),
    );
  }

  void _confirmDelete(
      BuildContext context, TargetProvider provider, SavingTarget target) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Target?'),
        content: Text('Yakin ingin menghapus target "${target.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (target.id != null) {
                provider.deleteTarget(target.id!);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Target Tabung'),
            Text(
              'Wujudkan impianmu selangkah demi selangkah',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<TargetProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => provider.fetchTargets(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final totalSaved = provider.totalSavedAll;
          final totalGoal = provider.totalGoalAll;
          final remaining = (totalGoal - totalSaved).clamp(0.0, double.infinity);
          final overallPercent = totalGoal > 0
              ? ((totalSaved / totalGoal) * 100).clamp(0, 100).round()
              : 0;

          return RefreshIndicator(
            onRefresh: () => provider.fetchTargets(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              children: [
                // Hero Card Ringkasan + Grafik Donat fl_chart
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF115E59)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F766E).withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Saldo Terkumpul',
                              style: TextStyle(
                                color: Color(0xFFCCFBF1),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              currencyFormat.format(totalSaved),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${provider.completedCount} dari ${provider.targets.length} target tercapai',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 84,
                        height: 84,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 28,
                                startDegreeOffset: -90,
                                sections: totalGoal > 0
                                    ? [
                                        PieChartSectionData(
                                          value: totalSaved,
                                          color: const Color(0xFF34D399),
                                          radius: 11,
                                          showTitle: false,
                                        ),
                                        PieChartSectionData(
                                          value: remaining > 0 ? remaining : 0.01,
                                          color: Colors.white.withValues(alpha: 0.2),
                                          radius: 11,
                                          showTitle: false,
                                        ),
                                      ]
                                    : [
                                        PieChartSectionData(
                                          value: 1,
                                          color: Colors.white.withValues(alpha: 0.2),
                                          radius: 11,
                                          showTitle: false,
                                        ),
                                      ],
                              ),
                            ),
                            Text(
                              '$overallPercent%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Target Saya',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${provider.targets.length} item',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (provider.targets.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.savings_outlined,
                          size: 56,
                          color: Colors.teal.shade300,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Belum Ada Target Tabungan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tekan tombol "+ Target Baru" di bawah untuk mulai mencatat impianmu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...provider.targets.map(
                    (item) => GestureDetector(
                      onTap: () => _openDetailScreen(context, item),
                      child: TargetCard(
                        target: item,
                        onDepositTap: () => _openDepositSheet(context, item),
                        onEditTap: () => _openEditScreen(context, item),
                        onDeleteTap: () => _confirmDelete(context, provider, item),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Target Baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}