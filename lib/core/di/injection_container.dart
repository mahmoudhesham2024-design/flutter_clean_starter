import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import '../../features/live_tasks/data/datasources/live_tasks_remote_datasource.dart';
import '../../features/live_tasks/data/repositories/live_tasks_repository_impl.dart';
import '../../features/live_tasks/domain/repositories/live_tasks_repository.dart';
import '../../features/live_tasks/domain/usecases/add_task_usecase.dart';
import '../../features/live_tasks/domain/usecases/delete_task_usecase.dart';
import '../../features/live_tasks/domain/usecases/update_task_status_usecase.dart';
import '../../features/live_tasks/domain/usecases/watch_tasks_usecase.dart';
import '../../features/live_tasks/presentation/bloc/live_tasks_bloc.dart';
import '../network/dio_client.dart';

/// Global Service Locator instance shared across the application.
final GetIt sl = GetIt.instance;

/// Initializes all core services and feature dependency graphs.
///
/// Must be awaited in `main()` before `runApp(...)`.
Future<void> init({String baseUrl = ''}) async {
  // ===========================================================================
  // Features
  // ===========================================================================
  // Feature: Live Tasks (Cloud Firestore Real-Time Board)
  if (!sl.isRegistered<LiveTasksBloc>()) {
    sl.registerFactory<LiveTasksBloc>(
      () => LiveTasksBloc(
        watchTasksUseCase: sl(),
        addTaskUseCase: sl(),
        updateTaskStatusUseCase: sl(),
        deleteTaskUseCase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<WatchTasksUseCase>()) {
    sl.registerLazySingleton<WatchTasksUseCase>(() => WatchTasksUseCase(sl()));
  }
  if (!sl.isRegistered<AddTaskUseCase>()) {
    sl.registerLazySingleton<AddTaskUseCase>(() => AddTaskUseCase(sl()));
  }
  if (!sl.isRegistered<UpdateTaskStatusUseCase>()) {
    sl.registerLazySingleton<UpdateTaskStatusUseCase>(
      () => UpdateTaskStatusUseCase(sl()),
    );
  }
  if (!sl.isRegistered<DeleteTaskUseCase>()) {
    sl.registerLazySingleton<DeleteTaskUseCase>(() => DeleteTaskUseCase(sl()));
  }

  if (!sl.isRegistered<LiveTasksRepository>()) {
    sl.registerLazySingleton<LiveTasksRepository>(
      () => LiveTasksRepositoryImpl(remoteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<LiveTasksRemoteDataSource>()) {
    sl.registerLazySingleton<LiveTasksRemoteDataSource>(
      () => LiveTasksRemoteDataSourceImpl(firestore: sl()),
    );
  }

  // ===========================================================================
  // Core
  // ===========================================================================
  if (!sl.isRegistered<DioClient>()) {
    sl.registerLazySingleton<DioClient>(() => DioClient(baseUrl: baseUrl));
  }

  // ===========================================================================
  // External
  // ===========================================================================
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }
}
