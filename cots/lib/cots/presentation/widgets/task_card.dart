import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cots/cots/design_system/styles.dart';
import 'package:cots/cots/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({
    super.key, 
    required this.onTap,
    required this.task, 
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16), 
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12), 
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(task.title, style: AppTextStyles.section, overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: task.status == 'SELESAI' ? Colors.green.withOpacity(0.2) : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    task.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: task.status == 'SELESAI' ? Colors.green : AppColors.primary,
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 4),
            Text(task.course, style: AppTextStyles.body),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Deadline: ${DateFormat('dd MMM yyyy').format(task.deadline)}', style: AppTextStyles.caption),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            )
          ],
        ),
      ),
    );
  }
}
