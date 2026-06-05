import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TaskService _service = TaskService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Colores por prioridad ──────────────────────────────────────────────────
  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.alta:   return const Color(0xFFE53935);
      case Priority.media:  return const Color(0xFFFB8C00);
      case Priority.baja:   return const Color(0xFF43A047);
    }
  }

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.alta:  return 'Alta';
      case Priority.media: return 'Media';
      case Priority.baja:  return 'Baja';
    }
  }

  // ── Diálogo crear / editar ────────────────────────────────────────────────
  void _showTaskDialog({Task? task}) {
    final titleCtrl = TextEditingController(text: task?.title ?? '');
    final descCtrl  = TextEditingController(text: task?.description ?? '');
    Priority selectedPriority = task?.priority ?? Priority.media;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(task == null ? 'Nueva tarea' : 'Editar tarea'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Campo título con validación
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    border: OutlineInputBorder(),
                  ),
                  maxLength: 100,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'El título es obligatorio' : null,
                ),
                const SizedBox(height: 12),
                // Campo descripción
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                // Selector de prioridad
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Prioridad',
                    border: OutlineInputBorder(),
                  ),
                  items: Priority.values.map((p) => DropdownMenuItem(
                    value: p,
                    child: Row(children: [
                      Icon(Icons.circle, color: _priorityColor(p), size: 14),
                      const SizedBox(width: 8),
                      Text(_priorityLabel(p)),
                    ]),
                  )).toList(),
                  onChanged: (v) => setLocal(() => selectedPriority = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                // Manejo de errores con try/catch
                try {
                  if (task == null) {
                    _service.addTask(
                      title: titleCtrl.text,
                      description: descCtrl.text,
                      priority: selectedPriority,
                    );
                  } else {
                    _service.updateTask(
                      task.id,
                      title: titleCtrl.text,
                      description: descCtrl.text,
                      priority: selectedPriority,
                    );
                  }
                  setState(() {});
                  Navigator.pop(ctx);
                } on TaskException catch (e) {
                  // Error de lógica de negocio
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.message), backgroundColor: Colors.red),
                  );
                } catch (e) {
                  // Error inesperado
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ocurrió un error inesperado.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(task == null ? 'Crear' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Confirmar eliminación ─────────────────────────────────────────────────
  void _confirmDelete(Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Deseas eliminar "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              try {
                _service.deleteTask(task.id);
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tarea eliminada.')),
                );
              } on TaskException catch (e) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.message), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Widget de tarjeta de tarea ────────────────────────────────────────────
  Widget _buildTaskCard(Task task) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) {
            try {
              _service.toggleTask(task.id);
              setState(() {});
            } on TaskException catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message), backgroundColor: Colors.red),
              );
            }
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            const SizedBox(height: 6),
            Chip(
              label: Text(
                _priorityLabel(task.priority),
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
              backgroundColor: _priorityColor(task.priority),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showTaskDialog(task: task),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(task),
            ),
          ],
        ),
      ),
    );
  }

  // ── Lista vacía ───────────────────────────────────────────────────────────
  Widget _emptyState(String mensaje) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.checklist_rounded, size: 72, color: Colors.black26),
        const SizedBox(height: 16),
        Text(mensaje, style: const TextStyle(color: Colors.black45, fontSize: 16)),
      ],
    ),
  );

  // ── UI principal ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final stats = _service.stats;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mis Tareas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'Pendientes (${stats['pendientes']})'),
            Tab(text: 'Completadas (${stats['completadas']})'),
          ],
        ),
      ),
      // Banner de estadísticas
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1565C0),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statChip('Total', stats['total']!, Icons.list_alt),
                _statChip('Pendientes', stats['pendientes']!, Icons.pending_actions),
                _statChip('Completadas', stats['completadas']!, Icons.task_alt),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab pendientes
                _service.pendientes.isEmpty
                    ? _emptyState('No tienes tareas pendientes 🎉')
                    : ListView(children: _service.pendientes.map(_buildTaskCard).toList()),
                // Tab completadas
                _service.completadas.isEmpty
                    ? _emptyState('Aún no has completado tareas')
                    : ListView(children: _service.completadas.map(_buildTaskCard).toList()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
        onPressed: () => _showTaskDialog(),
      ),
    );
  }

  Widget _statChip(String label, int value, IconData icon) => Column(
    children: [
      Icon(icon, color: Colors.white70, size: 20),
      const SizedBox(height: 2),
      Text('$value', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );
}