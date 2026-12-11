import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_item.dart';
import '../repositories/live_tasks_repository.dart';

/// Input parameters for [AddTaskUseCase].
class AddTaskParams extends Equatable {
  const AddTaskParams({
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

/// Validates and creates a new task on the live team board.
class AddTaskUseCase implements UseCase<Unit, AddTaskParams> {
  const AddTaskUseCase(this._repository);

  final LiveTasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddTaskParams params) async {
    final trimmedTitle = params.title.trim();
    if (trimmedTitle.isEmpty) {
      return const Left(
        ServerFailure('عنوان المهمة مطلوب ولا يمكن أن يكون فارغاً.'),
      );
    }

    return _repository.addTask(
      title: trimmedTitle,
      description: params.description.trim(),
      assignee: params.assignee.trim(),
      priority: params.priority,
    );
  }
}
