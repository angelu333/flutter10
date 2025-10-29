import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class GetAllTasks {
  GetAllTasks(this.repository);

  final TasksRepository repository;

  Future<List<Task>> call() {
    return repository.getAllTasks();
  }
}
