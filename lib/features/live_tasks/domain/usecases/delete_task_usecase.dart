import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/live_tasks_repository.dart';

/// Input parameters for [DeleteTaskUseCase].
class DeleteTaskParams extends Equatable {
  const DeleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

/// Deletes a task from the live team board.
class DeleteTaskUseCase implements UseCase<Unit, DeleteTaskParams> {
  const DeleteTaskUseCase(this._repository);

  final LiveTasksRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DeleteTaskParams params) {
    return _repository.deleteTask(params.taskId);
  }
}
