import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/task_item.dart';
import '../../domain/usecases/add_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/update_task_status_usecase.dart';
import '../../domain/usecases/watch_tasks_usecase.dart';
import 'live_tasks_event.dart';
import 'live_tasks_state.dart';

/// Manages the real-time Cloud Firestore task stream and task mutations
/// (create, status update, delete) using domain use cases.
class LiveTasksBloc extends Bloc<LiveTasksEvent, LiveTasksState> {
  LiveTasksBloc({
    required this._watchTasksUseCase,
    required this._addTaskUseCase,
    required this._updateTaskStatusUseCase,
    required this._deleteTaskUseCase,
  }) : super(const LiveTasksState()) {
    on<LiveTasksSubscriptionRequested>(_onSubscriptionRequested);
    on<LiveTaskAdded>(_onTaskAdded);
    on<LiveTaskStatusUpdated>(_onTaskStatusUpdated);
    on<LiveTaskDeleted>(_onTaskDeleted);
  }

  final WatchTasksUseCase _watchTasksUseCase;
  final AddTaskUseCase _addTaskUseCase;
  final UpdateTaskStatusUseCase _updateTaskStatusUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;

  Future<void> _onSubscriptionRequested(
    LiveTasksSubscriptionRequested event,
    Emitter<LiveTasksState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LiveTasksStatus.loading,
        clearErrorMessage: true,
        clearActionErrorMessage: true,
      ),
    );

    await emit.forEach<Either<Failure, List<TaskItem>>>(
      _watchTasksUseCase(const NoParams()),
      onData: (result) => result.fold(
        (failure) => state.copyWith(
          status: LiveTasksStatus.error,
          errorMessage: failure.message,
        ),
        (tasks) => state.copyWith(
          status: tasks.isEmpty
              ? LiveTasksStatus.empty
              : LiveTasksStatus.loaded,
          tasks: tasks,
          clearErrorMessage: true,
        ),
      ),
      onError: (_, _) => state.copyWith(
        status: LiveTasksStatus.error,
        errorMessage: 'انقطع الاتصال بالبث المباشر للمهام.',
      ),
    );
  }

  Future<void> _onTaskAdded(
    LiveTaskAdded event,
    Emitter<LiveTasksState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearActionErrorMessage: true));

    final result = await _addTaskUseCase(
      AddTaskParams(
        title: event.title,
        description: event.description,
        assignee: event.assignee,
        priority: event.priority,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          isSubmitting: false,
          actionErrorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(isSubmitting: false)),
    );
  }

  Future<void> _onTaskStatusUpdated(
    LiveTaskStatusUpdated event,
    Emitter<LiveTasksState> emit,
  ) async {
    if (state.actionErrorMessage != null) {
      emit(state.copyWith(clearActionErrorMessage: true));
    }

    final result = await _updateTaskStatusUseCase(
      UpdateTaskStatusParams(taskId: event.taskId, status: event.status),
    );

    result.fold(
      (failure) => emit(state.copyWith(actionErrorMessage: failure.message)),
      (_) {},
    );
  }

  Future<void> _onTaskDeleted(
    LiveTaskDeleted event,
    Emitter<LiveTasksState> emit,
  ) async {
    if (state.actionErrorMessage != null) {
      emit(state.copyWith(clearActionErrorMessage: true));
    }

    final result = await _deleteTaskUseCase(
      DeleteTaskParams(taskId: event.taskId),
    );

    result.fold(
      (failure) => emit(state.copyWith(actionErrorMessage: failure.message)),
      (_) {},
    );
  }
}
