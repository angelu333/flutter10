import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/repositories/tasks_repository.dart';

class EditTask {
  EditTask(this.repository);

  final TasksRepository repository;

  Future<Task> call(Task task) {
    return repository.editTask(task);
  }
}
