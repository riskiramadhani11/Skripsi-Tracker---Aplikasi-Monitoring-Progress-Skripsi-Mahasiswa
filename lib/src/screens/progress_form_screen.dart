import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/progress_database.dart';
import '../data/progress_item.dart';

class ProgressFormScreen extends StatefulWidget {
  final ProgressItem? item;

  const ProgressFormScreen({super.key, this.item});

  bool get isEdit => item != null;

  @override
  State<ProgressFormScreen> createState() => _ProgressFormScreenState();
}

class _ProgressFormScreenState extends State<ProgressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _catatanController = TextEditingController();
  final _dateFormat = DateFormat('yyyy-MM-dd');
  final _displayFormat = DateFormat('dd/MM/yyyy');

  String _selectedBab = 'I';
  String _selectedStatus = 'Belum Selesai';
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  static const _babOptions = ['I', 'II', 'III', 'IV', 'V'];
  static const _statusOptions = ['Belum Selesai', 'Selesai'];

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _judulController.text = item.judul;
      _catatanController.text = item.catatan;
      _selectedBab = item.bab;
      _selectedStatus = item.status;
      _selectedDate = DateTime.tryParse(item.tanggal) ?? DateTime.now();
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveProgress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final item = ProgressItem(
      id: widget.item?.id,
      judul: _judulController.text.trim(),
      bab: _selectedBab,
      tanggal: _dateFormat.format(_selectedDate),
      status: _selectedStatus,
      catatan: _catatanController.text.trim(),
    );

    try {
      if (widget.isEdit) {
        await ProgressDatabase.instance.updateProgress(item);
      } else {
        await ProgressDatabase.instance.insertProgress(item);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit ? 'Edit Progress' : 'Tambah Progress';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF5F8FF), Color(0xFFEAF2FF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeaderCard(
                    title: title,
                    subtitle:
                        'Catat perkembangan skripsi secara rapi, cepat, dan mudah dilacak.',
                    icon: widget.isEdit
                        ? Icons.edit_note_rounded
                        : Icons.add_task_rounded,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _judulController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Judul Progress',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Judul progress tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedBab,
                    items: _babOptions
                        .map(
                          (bab) => DropdownMenuItem(
                            value: bab,
                            child: Text('BAB $bab'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedBab = value);
                    },
                    decoration: const InputDecoration(
                      labelText: 'BAB',
                      prefixIcon: Icon(Icons.menu_book_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal',
                        prefixIcon: Icon(Icons.calendar_month_rounded),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_displayFormat.format(_selectedDate)),
                          const Icon(Icons.arrow_drop_down_rounded),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(Icons.fact_check_rounded),
                    ),
                    child: Column(
                      children: _statusOptions
                          .map(
                            (status) => RadioListTile<String>(
                              value: status,
                              groupValue: _selectedStatus,
                              contentPadding: EdgeInsets.zero,
                              title: Text(status),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() => _selectedStatus = value);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _catatanController,
                    minLines: 4,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Catatan',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 56),
                        child: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveProgress,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            widget.isEdit
                                ? Icons.save_rounded
                                : Icons.add_circle_rounded,
                          ),
                    label: Text(
                      _isSaving
                          ? 'Menyimpan...'
                          : (widget.isEdit ? 'Simpan Perubahan' : 'Simpan Progress'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.92),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
