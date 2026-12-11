import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_item.dart';
import '../repositories/live_tasks_repository.dart';

/// Input parameters for [UpdateTaskStatusUseCase].
class UpdateTaskStatusParams extends Equatable {
  const UpdateTaskStatusParams({required this.taskId, required this.status});

  final String taskId;
  final TaskStatus status;

  @override
  List<Object?> get props => [taskId, status];
}

/// Updates a task's status (pending / inProgress / completed).
class UpdateTaskStatusUseCase implements UseCase<Unit, UpdateTaskStatusParams> {
  const UpdateTaskStatusUseCase(this._repository);

  final LiveTasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateTaskStatusParams params) {
    return _repository.updateTaskStatus(
      taskId: params.taskId,
      status: params.status,
    );
  }
}
