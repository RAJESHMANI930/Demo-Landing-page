import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/database_helper.dart';

class AddCompletedTaskScreen extends StatefulWidget {
  @override
  _AddCompletedTaskScreenState createState() => _AddCompletedTaskScreenState();
}

class _AddCompletedTaskScreenState extends State<AddCompletedTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _category = 'General';
  String _timeSpent = '';
  String _notes = '';

  final DatabaseHelper _dbHelper = DatabaseHelper();

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      String nowTime = TimeOfDay.now().format(context);

      Task newTask = Task(
        title: _title,
        date: today,
        time: nowTime,
        priority: 'Medium', // Default for completed
        category: _category,
        notes: _notes,
        isCompleted: true,
        isExtra: true,
        timeSpent: _timeSpent,
      );
      await _dbHelper.insertTask(newTask);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Completed Task')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            TextFormField(
              decoration: InputDecoration(labelText: 'Task Title'),
              validator: (val) => val == null || val.isEmpty ? 'Please enter a title' : null,
              onSaved: (val) => _title = val!,
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Category'),
              initialValue: _category,
              onSaved: (val) => _category = val ?? 'General',
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Time Spent (e.g. 1 hour)'),
              onSaved: (val) => _timeSpent = val ?? '',
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Notes (optional)'),
              onSaved: (val) => _notes = val ?? '',
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveTask,
              child: Text('Add to Accomplishments'),
            ),
          ],
        ),
      ),
    );
  }
}
