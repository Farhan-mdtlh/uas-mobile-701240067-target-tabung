import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/saving_target.dart';
import '../providers/target_provider.dart';

class DepositSheet extends StatefulWidget {
  final SavingTarget target;

  const DepositSheet({super.key, required this.target});

  @override
  State<DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends State<DepositSheet> {
  final _amountController = TextEditingController();
  final List<int> _quickAmounts = [50000, 100000, 250000, 500000];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submitDeposit() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) return;

    Provider.of<TargetProvider>(context, listen: false)
        .addDeposit(widget.target, amount);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Berhasil setor ke "${widget.target.title}"!'),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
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
    final remaining = (widget.target.targetAmount - widget.target.currentAmount)
        .clamp(0.0, double.infinity);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Setor Tabungan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.target.title} • Sisa target: ${currencyFormat.format(remaining)}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickAmounts.map((val) {
              return ActionChip(
                label: Text('+ ${currencyFormat.format(val)}'),
                backgroundColor: const Color(0xFFF0FDFA),
                side: const BorderSide(color: Color(0xFF99F6E4)),
                labelStyle: const TextStyle(
                  color: Color(0xFF0F766E),
                  fontWeight: FontWeight.w700,
                ),
                onPressed: () {
                  setState(() {
                    _amountController.text = val.toString();
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nominal Setoran (Rp)',
              prefixText: 'Rp ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitDeposit,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Konfirmasi Setoran'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}