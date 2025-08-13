import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/calendar_widget.dart';
import '../widgets/schedule_block_widget.dart';
import '../widgets/task_input_widget.dart';
import '../widgets/theme_toggle_widget.dart';
import '../utils/constants.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();
  final Map<String, List<Task>> _tasksByProject = {};

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _onAddTask(String text, String projectId) async {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.authStateChanges.first == null) return;

    final newTask = Task(
      id: '',
      text: text,
      date: _selectedDate,
      completed: false,
      projectId: projectId,
      userId: authService.authStateChanges.first.toString(),
    );
    await firestoreService.addTask(newTask);
  }

  void _toggleTaskCompletion(String taskId, bool isCompleted) async {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    final taskToUpdate = _tasksByProject.values.expand((tasks) => tasks).firstWhere((task) => task.id == taskId);
    await firestoreService.updateTask(taskToUpdate.copyWith(completed: !isCompleted));
  }

  void _deleteTask(String taskId) async {
    final firestoreService = Provider.of<FirestoreService>(context, listen: false);
    await firestoreService.deleteTask(taskId);
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой Гибкий Планировщик'),
        actions: [
          const ThemeToggleWidget(),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthService>(context, listen: false).signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalendarWidget(
                selectedDate: _selectedDate,
                onDateSelected: _onDateSelected,
              ),
              const SizedBox(height: 24),
              TaskInputWidget(
                projects: defaultProjects,
                onAddTask: _onAddTask,
              ),
              const SizedBox(height: 24),
              StreamBuilder<List<Task>>(
                stream: firestoreService.getTasksStream(_selectedDate),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Ошибка: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Нет задач на выбранную дату.'));
                  }

                  final tasks = snapshot.data!;
                  _tasksByProject.clear();
                  for (final task in tasks) {
                    _tasksByProject.putIfAbsent(task.projectId, () => []).add(task);
                  }

                  return Column(
                    children: defaultProjects.map((projectId) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: ScheduleBlockWidget(
                          projectId: projectId,
                          tasks: _tasksByProject[projectId] ?? [],
                          toggleTaskCompletion: _toggleTaskCompletion,
                          deleteTask: _deleteTask,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
