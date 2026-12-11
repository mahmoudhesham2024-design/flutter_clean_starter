import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/task_item.dart';
import '../models/task_item_model.dart';

/// Remote data source contract backed by Cloud Firestore real-time snapshots.
abstract class LiveTasksRemoteDataSource {
  Stream<List<TaskItemModel>> watchTasks();

  Future<void> addTask({
    required String title,
    required String description,
    required String assignee,
    required TaskPriority priority,
  });

  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<void> deleteTask(String taskId);
}

class LiveTasksRemoteDataSourceImpl implements LiveTasksRemoteDataSource {
  const LiveTasksRemoteDataSourceImpl({required this._firestore});

  static const String _collectionName = 'live_tasks';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _firestore.collection(_collectionName);

  @override
  Stream<List<TaskItemModel>> watchTasks() {
    return _tasksRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(TaskItemModel.fromFirestore)
              .toList(growable: false),
        )
        .transform(
          StreamTransformer<
            List<TaskItemModel>,
            List<TaskItemModel>
          >.fromHandlers(
            handleError: (error, stackTrace, sink) {
              if (error is FirebaseException) {
                sink.addError(
                  RealtimeException(message: _firebaseErrorMessage(error)),
                );
                return;
              }
              sink.addError(
                const RealtimeException(
                  message: 'تعذر الاتصال بالبث المباشر من Firestore.',
                ),
              );
            },
          ),
        );
  }

  @override
  Future<void> addTask({
    required String title,
    required String description,
    required String assignee,
    required TaskPriority priority,
  }) async {
    try {
      await _tasksRef.add(
        TaskItemModel.toCreateMap(
          title: title,
          description: description,
          assignee: assignee,
          priority: priority,
        ),
      );
    } on FirebaseException catch (e) {
      throw ServerException(message: _firebaseErrorMessage(e));
    }
  }

  @override
  Future<void> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      await _tasksRef.doc(taskId).update(<String, dynamic>{
        'status': TaskItemModel.statusToString(status),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException(message: _firebaseErrorMessage(e));
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _tasksRef.doc(taskId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: _firebaseErrorMessage(e));
    }
  }

  String _firebaseErrorMessage(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' =>
        'تم رفض الصلاحية من Firestore. تحقق من قواعد الأمان (Security Rules).',
      'unavailable' =>
        'تعذر الاتصال بـ Firestore. تحقق من الإنترنت وحاول مجدداً.',
      'not-found' => 'المهمة المطلوبة غير موجودة أو تم حذفها.',
      _ => error.message ?? 'حدث خطأ أثناء الاتصال بقاعدة بيانات Firestore.',
    };
  }
}
