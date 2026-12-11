import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_item.dart';
import '../repositories/live_tasks_repository.dart';

/// Streams live team tasks in real time from [LiveTasksRepository].
class WatchTasksUseCase implements StreamUseCase<List<TaskItem>, NoParams> {
  const WatchTasksUseCase(this._repository);

  final LiveTasksRepository _repository;

  @override
  Stream<Either<Failure, List<TaskItem>>> call(NoParams params) {
    return _repository.watchTasks();
  }
}
