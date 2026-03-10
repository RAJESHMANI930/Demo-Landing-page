import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

class ManualEntryScreen extends StatefulWidget {
  @override
  _ManualEntryScreenState createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String _priority = 'Medium';
  String _category = 'General';
  String _notes = '';

  final DatabaseHelper _dbHelper = DatabaseHelper();

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Task newTask = Task(
        title: _title,
        date: DateFormat('yyyy-MM-dd').format(_date),
        time: _time.format(context),
        priority: _priority,
        category: _category,
        notes: _notes,
      );
      await _dbHelper.insertTask(newTask);

      // Schedule reminder
      NotificationService.scheduleReminder(newTask);

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Task')),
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
            ListTile(
              title: Text("Date: ${DateFormat('yyyy-MM-dd').format(_date)}"),
              trailing: Icon(Icons.calendar_today),
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            ListTile(
              title: Text("Time: ${_time.format(context)}"),
              trailing: Icon(Icons.access_time),
              onTap: () async {
                TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: _time,
                );
                if (picked != null) setState(() => _time = picked);
              },
            ),
            DropdownButtonFormField<String>(
              value: _priority,
              decoration: InputDecoration(labelText: 'Priority'),
              items: ['High', 'Medium', 'Low'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _priority = val!);
              },
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Category'),
              initialValue: _category,
              onSaved: (val) => _category = val ?? 'General',
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Notes (optional)'),
              onSaved: (val) => _notes = val ?? '',
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveTask,
              child: Text('Save Task'),
            ),
          ],
        ),
      ),
    );
  }
}
