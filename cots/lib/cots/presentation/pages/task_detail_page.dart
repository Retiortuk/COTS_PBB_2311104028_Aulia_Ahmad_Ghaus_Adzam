import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cots/cots/design_system/styles.dart';
import 'package:cots/cots/models/task_model.dart';
import 'package:cots/cots/services/task_service.dart';

class TaskDetailPage extends StatefulWidget {
  final Task task;

  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late bool _isDone;
  late TextEditingController _noteController;
  final TaskService _service = TaskService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isDone = widget.task.isDone;
    _noteController = TextEditingController(text: widget.task.note);
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    
    final Map<String, dynamic> data = {
      'note': _noteController.text,
      'is_done': _isDone,
      'status': _isDone ? 'SELESAI' : 'BERJALAN',
    };

    if (widget.task.id != null) {
      final success = await _service.updateTask(widget.task.id!, data);
      
      if (success && mounted) {
        Navigator.pop(context, true); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal update')));
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Detail Tugas", style: AppTextStyles.title), 
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(onPressed: (){}, child: const Text("Edit", style: TextStyle(color: AppColors.primary))) 
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.task.title, style: AppTextStyles.title), 
                  const SizedBox(height: 8),
                  const Text("Mata Kuliah", style: AppTextStyles.caption),
                  Text(widget.task.course, style: AppTextStyles.body), 
                  const SizedBox(height: 8),
                  const Text("Deadline", style: AppTextStyles.caption),
                  Text(DateFormat('dd MMM yyyy').format(widget.task.deadline), style: AppTextStyles.body), 
                  const SizedBox(height: 8),
                  const Text("Status", style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isDone ? Colors.green.withOpacity(0.2) : AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isDone ? "SELESAI" : "BERJALAN",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isDone ? Colors.green : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            const Text("Penyelesaian", style: AppTextStyles.section),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: CheckboxListTile(
                title: const Text("Tugas sudah selesai", style: AppTextStyles.body),
                subtitle: const Text("Centang jika tugas sudah final.", style: AppTextStyles.caption),
                value: _isDone,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() => _isDone = val ?? false);
                },
              ),
            ),
            const SizedBox(height: 24),

            const Text("Catatan", style: AppTextStyles.section),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                hintText: "Pisahkan Controller, Service, dan Config...", 
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            fixedSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _isLoading ? null : _saveChanges,
          child: _isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("Simpan Perubahan", style: AppTextStyles.button), 
        ),
      ),
    );
  }
}