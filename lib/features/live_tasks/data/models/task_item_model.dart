import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task_item.dart';

/// Firestore DTO model for [TaskItem].
class TaskItemModel extends TaskItem {
  const TaskItemModel({
    required super.id,
    required super.title,
    required super.description,
    required super.assignee,
    required super.status,
    required super.priority,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TaskItemModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final now = DateTime.now();

    return TaskItemModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      assignee: data['assignee'] as String? ?? '',
      status: statusFromString(data['status'] as String?),
      priority: priorityFromString(data['priority'] as String?),
      createdAt: _parseTimestamp(data['createdAt']) ?? now,
      updatedAt: _parseTimestamp(data['updatedAt']) ?? now,
    );
  }

  static Map<String, dynamic> toCreateMap({
    required String title,
    required String description,
    required String assignee,
    required TaskPriority priority,
  }) {
    return <String, dynamic>{
      'title': title,
      'description': description,
      'assignee': assignee,
      'status': statusToString(TaskStatus.pending),
      'priority': priorityToString(priority),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static String statusToString(TaskStatus status) => switch (status) {
    TaskStatus.pending => 'pending',
    TaskStatus.inProgress => 'in_progress',
    TaskStatus.completed => 'completed',
  };

  static TaskStatus statusFromString(String? value) => switch (value) {
    'in_progress' => TaskStatus.inProgress,
    'completed' => TaskStatus.completed,
    _ => TaskStatus.pending,
  };

  static String priorityToString(TaskPriority priority) => switch (priority) {
    TaskPriority.low => 'low',
    TaskPriority.medium => 'medium',
    TaskPriority.high => 'high',
  };

  static TaskPriority priorityFromString(String? value) => switch (value) {
    'low' => TaskPriority.low,
    'high' => TaskPriority.high,
    _ => TaskPriority.medium,
  };

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
