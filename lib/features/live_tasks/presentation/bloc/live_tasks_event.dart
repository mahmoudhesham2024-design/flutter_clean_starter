import 'package:equatable/equatable.dart';

import '../../domain/entities/task_item.dart';

/// Events dispatched to [LiveTasksBloc].
sealed class LiveTasksEvent extends Equatable {
  const LiveTasksEvent();

  @override
  List<Object?> get props => [];
}

/// Starts (or retries) the real-time Firestore tasks stream subscription.
final class LiveTasksSubscriptionRequested extends LiveTasksEvent {
  const LiveTasksSubscriptionRequested();
}

/// Creates a new task on the live team board.
final class LiveTaskAdded extends LiveTasksEvent {
  const LiveTaskAdded({
    required this.title,
    this.description = '',
    this.assignee = '',
    this.priority = TaskPriority.medium,
  });

  final String title;
  final String description;
  final String assignee;
  final TaskPriority priority;

  @override
  List<Object?> get props => [title, description, assignee, priority];
}

/// Updates the workflow status of an existing task.
final class LiveTaskStatusUpdated extends LiveTasksEvent {
  const LiveTaskStatusUpdated({required this.taskId, required this.status});

  final String taskId;
  final TaskStatus status;

  @override
  List<Object?> get props => [taskId, status];
}

/// Deletes an existing task from the live team board.
final class LiveTaskDeleted extends LiveTasksEvent {
  const LiveTaskDeleted(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}
