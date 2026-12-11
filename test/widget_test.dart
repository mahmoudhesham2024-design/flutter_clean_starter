import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/di/injection_container.dart' as di;
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/entities/task_item.dart';
import 'package:flutter_clean_starter/features/live_tasks/domain/repositories/live_tasks_repository.dart';
import 'package:flutter_clean_starter/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLiveTasksRepository extends Mock implements LiveTasksRepository {}

void main() {
  late _MockLiveTasksRepository mockRepository;

  final sampleTask = TaskItem(
    id: 'task-1',
    title: 'ربط التطبيق بـ Cloud Firestore',
    description: 'اختبار البث المباشر بين الأجهزة',
    assignee: 'محمود',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
    createdAt: DateTime(2026, 12, 11, 10),
    updatedAt: DateTime(2026, 12, 11, 10),
  );

  setUp(() async {
    await di.sl.reset();
    mockRepository = _MockLiveTasksRepository();

    when(() => mockRepository.watchTasks()).thenAnswer(
      (_) => Stream.value(Right<Failure, List<TaskItem>>([sampleTask])),
    );

    di.sl.registerLazySingleton<LiveTasksRepository>(() => mockRepository);
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  testWidgets('StarterApp renders LiveTasksPage with streamed tasks', (
    tester,
  ) async {
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    expect(find.text('لوحة مهام الفريق الحية'), findsOneWidget);
    expect(find.text('ربط التطبيق بـ Cloud Firestore'), findsOneWidget);
  });
}
