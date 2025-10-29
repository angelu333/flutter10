import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_local_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/create_task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/edit_task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/get_all_tasks.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/get_task_details.dart';

final Provider<TasksLocalDataSource> tasksLocalDataSourceProvider = Provider(
  (ref) => TasksLocalDataSource(),
);

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepositoryImpl(ref.watch(tasksLocalDataSourceProvider)),
);

final Provider<CreateTask> createTaskUseCaseProvider = Provider(
  (ref) => CreateTask(ref.watch(tasksRepositoryProvider)),
);

final Provider<GetTaskDetails> getTaskDetailsUseCaseProvider = Provider(
  (ref) => GetTaskDetails(ref.watch(tasksRepositoryProvider)),
);

final Provider<GetAllTasks> getAllTasksUseCaseProvider = Provider(
  (ref) => GetAllTasks(ref.watch(tasksRepositoryProvider)),
);

final Provider<DeleteTask> deleteTaskUseCaseProvider = Provider(
  (ref) => DeleteTask(ref.watch(tasksRepositoryProvider)),
);

final Provider<EditTask> editTaskUseCaseProvider = Provider(
  (ref) => EditTask(ref.watch(tasksRepositoryProvider)),
);

final tasksProvider =
    StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
      return TasksNotifier(
        ref.watch(createTaskUseCaseProvider),
        ref.watch(getAllTasksUseCaseProvider),
        ref.watch(deleteTaskUseCaseProvider),
        ref.watch(editTaskUseCaseProvider),
      );
    });

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TasksNotifier(
    this._createTask,
    this._getAllTasks,
    this._deleteTask,
    this._editTask,
  ) : super(const AsyncValue.loading()) {
    _initializeTasks();
  }

  final CreateTask _createTask;
  final GetAllTasks _getAllTasks;
  final DeleteTask _deleteTask;
  final EditTask _editTask;

  void _initializeTasks() {
    getAllTasks();
  }

  Future<void> getAllTasks() async {
    state = const AsyncValue.loading();
    try {
      final tasks = await _getAllTasks();
      state = AsyncValue.data(tasks);
    } on Exception catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> createTask(String title, String description) async {
    try {
      final newTask = await _createTask(title, description);
      if (state.hasValue && state.value != null) {
        state = AsyncValue.data([newTask, ...state.value!]);
      } else {
        await getAllTasks();
      }
    } on Exception catch (e, s) {
      state = AsyncValue.error(e, s);
      rethrow;
    }
  }

  Future<void> deleteTask(int taskId) async {
    if (!state.hasValue) return;
    try {
      await _deleteTask(taskId);
      state = AsyncValue.data(
        state.value!.where((task) => task.id != taskId).toList(),
      );
    } on Exception catch (e, s) {
      state = AsyncValue.error(e, s);
      rethrow;
    }
  }

  Future<void> editTask(Task updatedTask) async {
    if (!state.hasValue) return;
    try {
      final editedTask = await _editTask(updatedTask);
      state = AsyncValue.data(
        state.value!
            .map((task) => task.id == editedTask.id ? editedTask : task)
            .toList(),
      );
    } on Exception catch (e, s) {
      state = AsyncValue.error(e, s);
      rethrow;
    }
  }
}