import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/saving_target.dart';
import '../providers/target_provider.dart';

class AddTargetSheet extends StatefulWidget {
  final SavingTarget? existingTarget;

  const AddTargetSheet({super.key, this.existingTarget});

  @override
  State<AddTargetSheet> createState() => _AddTargetSheetState();
}

class _AddTargetSheetState extends State<AddTargetSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _initialSavedController;

  String _selectedCategory = 'Gadget';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 90));

  final List<String> _categories = [
    'Gadget',
    'Liburan',
    'Dana Darurat',
    'Kendaraan',
    'Pendidikan',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    final t = widget.existingTarget;
    _titleController = TextEditingController(text: t?.title ?? '');
    _amountController = TextEditingController(
      text: t != null ? t.targetAmount.toInt().toString() : '',
    );
    _initialSavedController = TextEditingController(
      text: t != null ? t.currentAmount.toInt().toString() : '0',
    );
    if (t != null) {
      _selectedCategory = t.category;
      try {
        _selectedDate = DateFormat('dd MMM yyyy').parse(t.deadline);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _initialSavedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final targetAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    final currentAmount = double.tryParse(_initialSavedController.text.trim()) ?? 0;
    final deadlineStr = DateFormat('dd MMM yyyy').format(_selectedDate);

    final provider = Provider.of<TargetProvider>(context, listen: false);

    if (widget.existingTarget == null) {
      final newTarget = SavingTarget(
        title: title,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        deadline: deadlineStr,
        category: _selectedCategory,
        createdAt: DateTime.now().toIso8601String(),
      );
      provider.addTarget(newTarget);
    } else {
      final updated = SavingTarget(
        id: widget.existingTarget!.id,
        title: title,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        deadline: deadlineStr,
        category: _selectedCategory,
        createdAt: widget.existingTarget!.createdAt,
      );
      provider.updateTarget(updated);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingTarget != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              Text(
                isEdit ? 'Edit Target Tabungan' : 'Buat Target Baru',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Nama Impian / Target',
                  hintText: 'Misal: Laptop Baru, Liburan Bali',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Nama target wajib diisi' : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal Target (Rp)',
                  hintText: 'Contoh: 5000000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) {
                  final numVal = double.tryParse(val ?? '');
                  if (numVal == null || numVal <= 0) {
                    return 'Masukkan nominal target lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _initialSavedController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Dana Terkumpul Saat Ini (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _categories.map((cat) {
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: const Color(0xFF0F766E),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF334155),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tanggal Target Tercapai',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          Text(
                            DateFormat('dd MMM yyyy').format(_selectedDate),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.calendar_today_rounded,
                              size: 18, color: Color(0xFF0F766E)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveForm,
                  child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Target'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}