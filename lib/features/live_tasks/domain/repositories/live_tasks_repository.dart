import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/task_item.dart';

/// Abstract domain repository contract for the real-time Firestore task board.
abstract class LiveTasksRepository {
  /// Subscribes to live updates of all tasks ordered from newest to oldest.
  Stream<Either<Failure, List<TaskItem>>> watchTasks();

  /// Creates a new task document in the live board.
  Future<Either<Failure, Unit>> addTask({
    required String title,
    required String description,
    required String assignee,
    required TaskPriority priority,
  });

  /// Updates the workflow [status] of an existing task by [taskId].
  Future<Either<Failure, Unit>> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  /// Deletes a task from the live board by [taskId].
  Future<Either<Failure, Unit>> deleteTask(String taskId);
}
