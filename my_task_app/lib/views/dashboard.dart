import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/database_helper.dart';
import 'manual_entry.dart';
import 'add_completed_task.dart';

class Dashboard extends StatefulWidget {
  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Task> todayTasks = [];
  List<Task> pendingTasks = [];
  List<Task> completedTasks = [];
  String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    List<Task> allTasks = await _dbHelper.getTasks();
    List<Task> today = [];
    List<Task> pending = [];
    List<Task> completed = [];

    for (var task in allTasks) {
      if (task.isCompleted) {
        if (task.date == todayDate) completed.add(task);
      } else {
        if (task.date == todayDate) {
          today.add(task);
        } else if (task.date.compareTo(todayDate) < 0) {
          pending.add(task);
        } else {
           // Future tasks could go into a different list if needed, but per spec, 'Pending' usually means incomplete past tasks, but we can also put today's incomplete in 'Today' and past in 'Pending'
        }
      }
    }

    // Sort today's tasks by time (simple sort for now)
    today.sort((a, b) => a.time.compareTo(b.time));

    setState(() {
      todayTasks = today;
      pendingTasks = pending;
      completedTasks = completed;
    });
  }

  void _toggleTaskCompletion(Task task) async {
    Task updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await _dbHelper.updateTask(updatedTask);
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader('Today'),
            ...todayTasks.map((t) => _buildTaskItem(t)).toList(),
            if (todayTasks.isEmpty) Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('No tasks for today.'),
            ),

            SizedBox(height: 20),
            _buildSectionHeader('Pending Tasks'),
            ...pendingTasks.map((t) => _buildTaskItem(t)).toList(),
            if (pendingTasks.isEmpty) Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('No pending tasks.'),
            ),

            SizedBox(height: 20),
            _buildSectionHeader('Completed Tasks'),
            ...completedTasks.map((t) => _buildTaskItem(t)).toList(),
            if (completedTasks.isEmpty) Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('No tasks completed today.'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTaskOptions(context);
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTaskItem(Task task) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (bool? value) {
            _toggleTaskCompletion(task);
          },
        ),
        title: Text(task.title, style: TextStyle(
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        )),
        subtitle: Text(
          task.isExtra ? 'Category: ${task.category} | Time Spent: ${task.timeSpent}' : '${task.time} - ${task.category}',
        ),
        trailing: task.isExtra ? Icon(Icons.star, color: Colors.amber, size: 16) : null,
      ),
    );
  }

  void _showAddTaskOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.add_task),
                title: Text('Add New Task'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(context, MaterialPageRoute(builder: (context) => ManualEntryScreen()));
                  _loadTasks();
                },
              ),
              ListTile(
                leading: Icon(Icons.playlist_add_check),
                title: Text('Add Completed Task'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.push(context, MaterialPageRoute(builder: (context) => AddCompletedTaskScreen()));
                  _loadTasks();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
