enum Priority { alta, media, baja }

class Task {
  final String id;
  String title;
  String description;
  bool isCompleted;
  Priority priority;
  final DateTime createdAt;
  DateTime? completedAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.priority = Priority.media,
    required this.createdAt,
    this.completedAt,
  });

  // Lógica de negocio: completar tarea
  void complete() {
    isCompleted = true;
    completedAt = DateTime.now();
  }

  // Lógica de negocio: reabrir tarea
  void reopen() {
    isCompleted = false;
    completedAt = null;
  }

  // Representación para depuración
  @override
  String toString() =>
      'Task(id: $id, title: $title, priority: $priority, completed: $isCompleted)';
}