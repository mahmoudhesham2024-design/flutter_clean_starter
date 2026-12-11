import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/repositories/live_tasks_repository.dart';
import '../datasources/live_tasks_remote_datasource.dart';

/// Concrete [LiveTasksRepository] translating Firestore exceptions into domain
/// [Failure] objects wrapped in [Either].
class LiveTasksRepositoryImpl implements LiveTasksRepository {
  const LiveTasksRepositoryImpl({required this._remoteDataSource});

  final LiveTasksRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<Failure, List<TaskItem>>> watchTasks() async* {
    try {
      await for (final tasks in _remoteDataSource.watchTasks()) {
        yield Right<Failure, List<TaskItem>>(tasks);
      }
    } on RealtimeException catch (e) {
      yield Left<Failure, List<TaskItem>>(ServerFailure(e.message));
    } on ServerException catch (e) {
      yield Left<Failure, List<TaskItem>>(
        ServerFailure(e.message, statusCode: e.statusCode),
      );
    } catch (_) {
      yield const Left<Failure, List<TaskItem>>(
        NetworkFailure(
          'تعذر استقبال التحديثات الحية. تحقق من الاتصال وإعداد Firebase.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> addTask({
    required String title,
    required String description,
    required String assignee,
    required TaskPriority priority,
  }) {
    return _guard(
      () => _remoteDataSource.addTask(
        title: title,
        description: description,
        assignee: assignee,
        priority: priority,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) {
    return _guard(
      () => _remoteDataSource.updateTaskStatus(taskId: taskId, status: status),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteTask(String taskId) {
    return _guard(() => _remoteDataSource.deleteTask(taskId));
  }

  Future<Either<Failure, Unit>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Right<Failure, Unit>(unit);
    } on ServerException catch (e) {
      return Left<Failure, Unit>(
        ServerFailure(e.message, statusCode: e.statusCode),
      );
    } on RealtimeException catch (e) {
      return Left<Failure, Unit>(ServerFailure(e.message));
    } catch (_) {
      return const Left<Failure, Unit>(
        NetworkFailure('تعذر تنفيذ العملية. تحقق من الاتصال بالإنترنت.'),
      );
    }
  }
}
