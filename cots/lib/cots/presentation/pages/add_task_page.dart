import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cots/cots/design_system/styles.dart';
import 'package:cots/cots/models/task_model.dart';
import 'package:cots/cots/services/task_service.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  
  String? _selectedCourse;
  DateTime? _selectedDate;
  final TaskService _service = TaskService();
  bool _isLoading = false;

  final List<String> _courses = ['Pemrograman Lanjut', 'Rekayasa Perangkat Lunak', 'Mobile Programming'];

  Future<void> _submitTask() async {
    if (_formKey.currentState!.validate() && _selectedCourse != null && _selectedDate != null) {
      setState(() => _isLoading = true);
      
      final newTask = Task(
        title: _titleController.text,
        course: _selectedCourse!,
        deadline: _selectedDate!,
        status: 'BERJALAN',
        note: _noteController.text,
        isDone: false,
      );

      final success = await _service.addTask(newTask);

      setState(() => _isLoading = false);
      if (success && mounted) {
        Navigator.pop(context); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mohon lengkapi data')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Tambah Tugas", style: AppTextStyles.title), 
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel("Judul Tugas"),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration("Masukkan judul tugas"), 
                validator: (value) => value!.isEmpty ? "Judul tugas wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              
              _buildLabel("Mata Kuliah"),
              DropdownButtonFormField<String>(
                value: _selectedCourse,
                decoration: _inputDecoration("Pilih mata kuliah"),
                items: _courses.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCourse = val),
              ),
              const SizedBox(height: 16),

              _buildLabel("Deadline"),
              TextFormField(
                readOnly: true,
                decoration: _inputDecoration("Pilih tanggal").copyWith(
                  suffixIcon: const Icon(Icons.calendar_today, size: 20),
                ),
                controller: TextEditingController(
                  text: _selectedDate == null ? '' : DateFormat('dd MMM yyyy').format(_selectedDate!)
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
              ),
              const SizedBox(height: 16),

              _buildLabel("Catatan"),
              TextFormField(
                controller: _noteController,
                maxLines: 4,
                decoration: _inputDecoration("Catatan tambahan (opsional)"), 
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  fixedSize: const Size.fromHeight(48),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal", style: TextStyle(color: AppColors.primary)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  fixedSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _submitTask,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text("Simpan", style: AppTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.section.copyWith(fontSize: 14)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.caption.copyWith(fontSize: 14),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), 
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
