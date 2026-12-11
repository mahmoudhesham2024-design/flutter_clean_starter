import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/entities/task_item.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/repositories/live_tasks_repository.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/add_task_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/delete_task_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/update_task_status_usecase.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/usecases/watch_tasks_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLiveTasksRepository extends Mock implements LiveTasksRepository {}

void main() {
  late MockLiveTasksRepository mockRepository;

  final sampleTask = TaskItem(
    id: 'task-1',
    title: 'إعداد قواعد Firestore',
    description: 'ضبط القواعد للتحديث الفوري',
    assignee: 'محمود',
    status: TaskStatus.pending,
    priority: TaskPriority.high,
    createdAt: DateTime(2026, 12, 11, 10),
    updatedAt: DateTime(2026, 12, 11, 10),
  );

  setUpAll(() {
    registerFallbackValue(TaskPriority.medium);
  });

  setUp(() {
    mockRepository = MockLiveTasksRepository();
  });

  group('WatchTasksUseCase', () {
    test('streams live task lists from repository', () {
      final expectedTasks = <TaskItem>[sampleTask];
      when(() => mockRepository.watchTasks()).thenAnswer(
        (_) => Stream.value(Right<Failure, List<TaskItem>>(expectedTasks)),
      );

      final useCase = WatchTasksUseCase(mockRepository);
      expect(
        useCase(const NoParams()),
        emits(Right<Failure, List<TaskItem>>(expectedTasks)),
      );
    });
  });

  group('AddTaskUseCase', () {
    test('rejects blank title without calling repository', () async {
      final useCase = AddTaskUseCase(mockRepository);
      final result = await useCase(const AddTaskParams(title: '   '));

      expect(result.isLeft(), isTrue);
      verifyNever(
        () => mockRepository.addTask(
          title: any(named: 'title'),
          description: any(named: 'description'),
          assignee: any(named: 'assignee'),
          priority: any(named: 'priority'),
        ),
      );
    });

    test('trims inputs and delegates to repository', () async {
      when(
        () => mockRepository.addTask(
          title: 'مهمة جديدة',
          description: 'وصف',
          assignee: 'أحمد',
          priority: TaskPriority.high,
        ),
      ).thenAnswer((_) async => const Right<Failure, Unit>(unit));

      final useCase = AddTaskUseCase(mockRepository);
      final result = await useCase(
        const AddTaskParams(
          title: '  مهمة جديدة  ',
          description: '  وصف  ',
          assignee: '  أحمد  ',
          priority: TaskPriority.high,
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
    });
  });

  group('UpdateTaskStatusUseCase', () {
    test('delegates status update to repository', () async {
      when(
        () => mockRepository.updateTaskStatus(
          taskId: 'task-1',
          status: TaskStatus.completed,
        ),
      ).thenAnswer((_) async => const Right<Failure, Unit>(unit));

      final useCase = UpdateTaskStatusUseCase(mockRepository);
      final result = await useCase(
        const UpdateTaskStatusParams(
          taskId: 'task-1',
          status: TaskStatus.completed,
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
    });
  });

  group('DeleteTaskUseCase', () {
    test('delegates deletion to repository', () async {
      when(() => mockRepository.deleteTask('task-1'))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      final useCase = DeleteTaskUseCase(mockRepository);
      final result = await useCase(const DeleteTaskParams(taskId: 'task-1'));

      expect(result, const Right<Failure, Unit>(unit));
    });
  });
}
