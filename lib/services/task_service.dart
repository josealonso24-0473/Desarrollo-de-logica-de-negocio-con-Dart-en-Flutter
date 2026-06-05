import '../models/task_model.dart';

/// Excepción personalizada para errores del servicio de tareas
class TaskException implements Exception {
  final String message;
  TaskException(this.message);

  @override
  String toString() => 'TaskException: $message';
}

/// Servicio con toda la lógica de negocio de las tareas
class TaskService {
  final List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  // ----- CREAR -----
  Task addTask({
    required String title,
    String description = '',
    Priority priority = Priority.media,
  }) {
    // Validación con excepción personalizada
    if (title.trim().isEmpty) {
      throw TaskException('El título no puede estar vacío.');
    }
    if (title.trim().length > 100) {
      throw TaskException('El título no puede superar 100 caracteres.');
    }

    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      createdAt: DateTime.now(),
    );
    _tasks.add(task);
    return task;
  }

  // ----- EDITAR -----
  void updateTask(String id, {required String title, String description = '', required Priority priority}) {
    if (title.trim().isEmpty) {
      throw TaskException('El título no puede estar vacío.');
    }
    final task = _findById(id);
    task.title = title.trim();
    task.description = description.trim();
    task.priority = priority;
  }

  // ----- COMPLETAR / REABRIR -----
  void toggleTask(String id) {
    final task = _findById(id);
    task.isCompleted ? task.reopen() : task.complete();
  }

  // ----- ELIMINAR -----
  void deleteTask(String id) {
    final task = _findById(id);
    _tasks.remove(task);
  }

  // ----- FILTROS (lógica de negocio) -----
  List<Task> getByPriority(Priority priority) =>
      _tasks.where((t) => t.priority == priority).toList();

  List<Task> get pendientes => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completadas => _tasks.where((t) => t.isCompleted).toList();

  // Estadísticas
  Map<String, int> get stats => {
    'total': _tasks.length,
    'pendientes': pendientes.length,
    'completadas': completadas.length,
  };

  // Helper privado: lanza excepción si no existe
  Task _findById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      throw TaskException('Tarea con id "$id" no encontrada.');
    }
  }
}