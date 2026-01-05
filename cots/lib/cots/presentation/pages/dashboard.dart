import 'package:flutter/material.dart';
import 'package:cots/cots/models/task_model.dart';
import 'package:cots/cots/design_system/styles.dart';
import 'package:cots/cots/services/task_service.dart';
import 'package:cots/cots/presentation/widgets/task_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TaskService _service = TaskService();
  late Future<List<Task>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _refreshTasks();
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = _service.getTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Tugas Besar', style: AppTextStyles.title), // [cite: 11]
        actions: [
          IconButton(icon: Icon(Icons.person, color: AppColors.text), onPressed: (){})
        ],
      ),
      body: FutureBuilder<List<Task>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final tasks = snapshot.data ?? [];
          final ongoingCount = tasks.where((t) => !t.isDone).length; // Total Tugas [cite: 13]
          final doneCount = tasks.where((t) => t.isDone).length; // Selesai [cite: 14]

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(child: _buildSummaryCard('Total Tugas', '$ongoingCount')),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSummaryCard('Selesai', '$doneCount')),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Tugas Terdekat", style: AppTextStyles.section), // [cite: 27]
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      return TaskCard(task: tasks[index]);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            fixedSize: const Size(double.infinity, 48), // [cite: 6] Button height 48
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskPage()));
            _refreshTasks();
          },
          child: const Text("Tambah Tugas", style: AppTextStyles.button), // [cite: 66]
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.body),
          const SizedBox(height: 8),
          Text(count, style: AppTextStyles.title.copyWith(fontSize: 24)),
        ],
      ),
    );
  }
}