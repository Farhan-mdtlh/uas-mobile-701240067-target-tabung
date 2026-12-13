import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/saving_target.dart';

class TargetCard extends StatelessWidget {
  final SavingTarget target;
  final VoidCallback onDepositTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const TargetCard({
    super.key,
    required this.target,
    required this.onDepositTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  // Pemetaan ikon & warna berdasarkan kategori
  Map<String, dynamic> _getCategoryStyle(String category) {
    switch (category.toLowerCase()) {
      case 'gadget':
        return {'icon': Icons.devices_rounded, 'color': const Color(0xFF2563EB)};
      case 'liburan':
        return {'icon': Icons.flight_takeoff_rounded, 'color': const Color(0xFFEA580C)};
      case 'dana darurat':
        return {'icon': Icons.shield_rounded, 'color': const Color(0xFFDC2626)};
      case 'kendaraan':
        return {'icon': Icons.two_wheeler_rounded, 'color': const Color(0xFF7C3AED)};
      case 'pendidikan':
        return {'icon': Icons.school_rounded, 'color': const Color(0xFF0891B2)};
      default:
        return {'icon': Icons.savings_rounded, 'color': const Color(0xFF0F766E)};
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final double rawProgress = target.targetAmount > 0
        ? (target.currentAmount / target.targetAmount)
        : 0.0;
    final double clampedProgress = rawProgress.clamp(0.0, 1.0);
    final int percent = (rawProgress * 100).round();
    final bool isCompleted = target.currentAmount >= target.targetAmount;

    final style = _getCategoryStyle(target.category);
    final Color catColor = style['color'] as Color;
    final IconData catIcon = style['icon'] as IconData;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted ? const Color(0xFF10B981) : Colors.grey.shade200,
          width: isCompleted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Ikon Kategori, Judul & Menu Opsi
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(catIcon, color: catColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            target.category,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: catColor,
                            ),
                          ),
                          const Text(' • ', style: TextStyle(color: Colors.grey)),
                          Text(
                            'Target: ${target.deadline}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade600),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEditTap();
                    if (value == 'delete') onDeleteTap();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Edit Target'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nominal Terkumpul & Persentase
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Terkumpul',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                    Text(
                      currencyFormat.format(target.currentAmount),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? const Color(0xFFD1FAE5)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isCompleted ? 'Tercapai ($percent%)' : '$percent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isCompleted
                          ? const Color(0xFF047857)
                          : const Color(0xFF334155),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Bilah Progres (Progress Bar)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: clampedProgress,
                minHeight: 9,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isCompleted ? const Color(0xFF10B981) : const Color(0xFF0F766E),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Baris Bawah: Target Dana & Tombol Cepat Setor
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dari ${currencyFormat.format(target.targetAmount)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: FilledButton.icon(
                    onPressed: onDepositTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: isCompleted
                          ? const Color(0xFF10B981)
                          : const Color(0xFF0F766E),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Setor',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}