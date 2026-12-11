import 'package:equatable/equatable.dart';

/// Workflow status for a task on the live team board.
enum TaskStatus {
  pending,
  inProgress,
  completed;

  String get labelAr => switch (this) {
    TaskStatus.pending => 'قيد الانتظار',
    TaskStatus.inProgress => 'جاري التنفيذ',
    TaskStatus.completed => 'مكتمل',
  };
}

/// Priority level for a task item.
enum TaskPriority {
  low,
  medium,
  high;

  String get labelAr => switch (this) {
    TaskPriority.low => 'منخفضة',
    TaskPriority.medium => 'متوسطة',
    TaskPriority.high => 'عالية',
  };
}

/// Pure Dart domain entity representing a real-time team task stored in
/// Cloud Firestore.
class TaskItem extends Equatable {
  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String assignee;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    assignee,
    status,
    priority,
    createdAt,
    updatedAt,
  ];
}
