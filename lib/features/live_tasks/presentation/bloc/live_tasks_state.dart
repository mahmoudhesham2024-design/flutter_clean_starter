import 'package:equatable/equatable.dart';

import '../../domain/entities/task_item.dart';

/// Lifecycle states for the real-time team task board.
enum LiveTasksStatus { initial, loading, loaded, empty, error }

/// Immutable state for [LiveTasksBloc].
class LiveTasksState extends Equatable {
  const LiveTasksState({
    this.status = LiveTasksStatus.initial,
    this.tasks = const <TaskItem>[],
    this.isSubmitting = false,
    this.errorMessage,
    this.actionErrorMessage,
  });

  final LiveTasksStatus status;
  final List<TaskItem> tasks;
  final bool isSubmitting;
  final String? errorMessage;
  final String? actionErrorMessage;

  List<TaskItem> get pendingTasks =>
      tasks.where((t) => t.status == TaskStatus.pending).toList();

  List<TaskItem> get inProgressTasks =>
      tasks.where((t) => t.status == TaskStatus.inProgress).toList();

  List<TaskItem> get completedTasks =>
      tasks.where((t) => t.status == TaskStatus.completed).toList();

  LiveTasksState copyWith({
    LiveTasksStatus? status,
    List<TaskItem>? tasks,
    bool? isSubmitting,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionErrorMessage,
    bool clearActionErrorMessage = false,
  }) {
    return LiveTasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionErrorMessage: clearActionErrorMessage
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    tasks,
    isSubmitting,
    errorMessage,
    actionErrorMessage,
  ];
}
