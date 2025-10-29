import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class CreateTask {
  CreateTask(this.repository);

  final TasksRepository repository;

  Future<Task> call(String title, String description) {
    return repository.createTask(Task(title: title, description: description));
  }
}
