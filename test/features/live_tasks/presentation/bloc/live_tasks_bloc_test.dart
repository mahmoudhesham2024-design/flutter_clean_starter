import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/entities/task_item.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/add_task_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/delete_task_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/update_task_status_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/presentation/bloc/live_tasks_bloc.dart';
import 'package:flutter_clean_starter/features/live_tasks/presentation/bloc/live_tasks_event.dart';
import 'package:flutter_clean_starter/features/live_tasks/presentation/bloc/live_tasks_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchTasksUseCase extends Mock implements WatchTasksUseCase {}

class MockAddTaskUseCase extends Mock implements AddTaskUseCase {}

class MockUpdateTaskStatusUseCase extends Mock
    implements UpdateTaskStatusUseCase {}

class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

void main() {
  late MockWatchTasksUseCase mockWatchTasksUseCase;
  late MockAddTaskUseCase mockAddTaskUseCase;
  late MockUpdateTaskStatusUseCase mockUpdateTaskStatusUseCase;
  late MockDeleteTaskUseCase mockDeleteTaskUseCase;

  final sampleTask = TaskItem(
    id: 'task-1',
    title: 'تصميم شاشة المهام الحية',
    description: 'ربطها بـ Cloud Firestore',
    assignee: 'محمود',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
    createdAt: DateTime(2026, 12, 11, 10),
    updatedAt: DateTime(2026, 12, 11, 10),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const AddTaskParams(title: 'fallback'));
    registerFallbackValue(
      const UpdateTaskStatusParams(taskId: 'id', status: TaskStatus.pending),
    );
    registerFallbackValue(const DeleteTaskParams(taskId: 'id'));
  });

  setUp(() {
    mockWatchTasksUseCase = MockWatchTasksUseCase();
    mockAddTaskUseCase = MockAddTaskUseCase();
    mockUpdateTaskStatusUseCase = MockUpdateTaskStatusUseCase();
    mockDeleteTaskUseCase = MockDeleteTaskUseCase();
  });

  LiveTasksBloc buildBloc() {
    return LiveTasksBloc(
      watchTasksUseCase: mockWatchTasksUseCase,
      addTaskUseCase: mockAddTaskUseCase,
      updateTaskStatusUseCase: mockUpdateTaskStatusUseCase,
      deleteTaskUseCase: mockDeleteTaskUseCase,
    );
  }

  group('LiveTasksBloc', () {
    test('initial state is LiveTasksStatus.initial', () {
      final bloc = buildBloc();
      expect(bloc.state, const LiveTasksState());
      bloc.close();
    });

    blocTest<LiveTasksBloc, LiveTasksState>(
      'emits [loading, loaded] when WatchTasksUseCase streams tasks',
      build: () {
        when(() => mockWatchTasksUseCase(const NoParams())).thenAnswer(
          (_) => Stream.value(Right<Failure, List<TaskItem>>([sampleTask])),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LiveTasksSubscriptionRequested()),
      expect: () => [
        const LiveTasksState(status: LiveTasksStatus.loading),
        LiveTasksState(status: LiveTasksStatus.loaded, tasks: [sampleTask]),
      ],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'emits [loading, empty] when WatchTasksUseCase streams an empty list',
      build: () {
        when(() => mockWatchTasksUseCase(const NoParams())).thenAnswer(
          (_) => Stream.value(const Right<Failure, List<TaskItem>>([])),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LiveTasksSubscriptionRequested()),
      expect: () => [
        const LiveTasksState(status: LiveTasksStatus.loading),
        const LiveTasksState(status: LiveTasksStatus.empty, tasks: []),
      ],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'emits [loading, error] when WatchTasksUseCase emits a Failure',
      build: () {
        when(() => mockWatchTasksUseCase(const NoParams())).thenAnswer(
          (_) => Stream.value(
            const Left<Failure, List<TaskItem>>(
              ServerFailure('Firestore error'),
            ),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LiveTasksSubscriptionRequested()),
      expect: () => [
        const LiveTasksState(status: LiveTasksStatus.loading),
        const LiveTasksState(
          status: LiveTasksStatus.error,
          errorMessage: 'Firestore error',
        ),
      ],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'emits submitting states when LiveTaskAdded succeeds',
      build: () {
        when(() => mockAddTaskUseCase(any()))
            .thenAnswer((_) async => const Right<Failure, Unit>(unit));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const LiveTaskAdded(
          title: 'مهمة اختبار',
          priority: TaskPriority.medium,
        ),
      ),
      expect: () => [
        const LiveTasksState(isSubmitting: true),
        const LiveTasksState(isSubmitting: false),
      ],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'emits actionErrorMessage when LiveTaskAdded fails',
      build: () {
        when(() => mockAddTaskUseCase(any())).thenAnswer(
          (_) async =>
              const Left<Failure, Unit>(ServerFailure('تعذر حفظ المهمة')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LiveTaskAdded(title: 'مهمة')),
      expect: () => [
        const LiveTasksState(isSubmitting: true),
        const LiveTasksState(
          isSubmitting: false,
          actionErrorMessage: 'تعذر حفظ المهمة',
        ),
      ],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'calls UpdateTaskStatusUseCase and emits actionErrorMessage on failure',
      build: () {
        when(() => mockUpdateTaskStatusUseCase(any())).thenAnswer(
          (_) async => const Left<Failure, Unit>(NetworkFailure('Offline')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const LiveTaskStatusUpdated(
          taskId: 'task-1',
          status: TaskStatus.completed,
        ),
      ),
      expect: () => [const LiveTasksState(actionErrorMessage: 'Offline')],
    );

    blocTest<LiveTasksBloc, LiveTasksState>(
      'calls DeleteTaskUseCase and emits actionErrorMessage on failure',
      build: () {
        when(() => mockDeleteTaskUseCase(any())).thenAnswer(
          (_) async =>
              const Left<Failure, Unit>(ServerFailure('Delete failed')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const LiveTaskDeleted('task-1')),
      expect: () => [const LiveTasksState(actionErrorMessage: 'Delete failed')],
    );
  });
}
