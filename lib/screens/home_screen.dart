import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Task>> _tasksFuture;
  bool _reminderEnabled = false;

  @override
  void initState() {
    super.initState();
    _tasksFuture = _loadTasks();
    _loadReminder();
  }

  Future<List<Task>> _loadTasks() async {
    return DatabaseHelper.instance.getAllTasks();
  }

  Future<void> _loadReminder() async {
    final enabled = await NotificationService.instance.isEnabled();
    if (mounted) setState(() => _reminderEnabled = enabled);
  }

  void _refresh() {
    setState(() => _tasksFuture = _loadTasks());
  }

  Future<void> _openForm([Task? task]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (changed == true) _refresh();
  }

  Future<void> _toggleReminder(bool value) async {
    final succeeded = await NotificationService.instance.setEnabled(value);
    if (!mounted) return;
    setState(() => _reminderEnabled = succeeded ? value : false);
    if (!succeeded && value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification permission was denied')),
      );
    }
  }

  Future<void> _toggleCompleted(Task task, bool value) async {
    try {
      await DatabaseHelper.instance.updateTask(
        task.copyWith(isCompleted: value, updatedAt: DateTime.now()),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update task: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Goat'),
        actions: [
          Semantics(
            label: 'Daily reminder',
            child: Switch(value: _reminderEnabled, onChanged: _toggleReminder),
          ),
        ],
      ),
      body: FutureBuilder<List<Task>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load tasks',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _refresh,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final tasks = snapshot.data ?? [];
          if (tasks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No tasks yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text('Tap + to add your first task'),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 96),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  onChanged: (value) => _toggleCompleted(task, value),
                  onTap: () => _openForm(task),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('addTaskButton'),
        tooltip: 'Add task',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
