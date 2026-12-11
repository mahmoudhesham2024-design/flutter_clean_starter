import 'package:material_ui/material_ui.dart';

import '../../domain/entities/task_item.dart';

/// Result returned when the user submits [AddTaskDialog].
class AddTaskFormResult {
  const AddTaskFormResult({
    required this.title,
    required this.description,
    required this.assignee,
    required this.priority,
  });

  final String title;
  final String description;
  final String assignee;
  final TaskPriority priority;
}

/// Modal dialog for creating a new task on the live Firestore board.
class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assigneeController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assigneeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      AddTaskFormResult(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        assignee: _assigneeController.text.trim(),
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('إضافة مهمة جديدة'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'عنوان المهمة *',
                    hintText: 'مثال: مراجعة واجهة تسجيل الدخول',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال عنوان المهمة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'الوصف (اختياري)',
                    hintText: 'تفاصيل مختصرة عن المطلوب',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _assigneeController,
                  decoration: const InputDecoration(
                    labelText: 'المسؤول (اختياري)',
                    hintText: 'اسم عضو الفريق',
                  ),
                ),
                const SizedBox(height: 14),
                Text('الأولوية', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final priority in TaskPriority.values)
                      ChoiceChip(
                        label: Text(priority.labelAr),
                        selected: _priority == priority,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _priority = priority);
                          }
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(onPressed: _submit, child: const Text('إضافة')),
        ],
      ),
    );
  }
}
