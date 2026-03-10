import 'package:intl/intl.dart';
import '../models/task.dart';
import 'database_helper.dart';

class MockCalendarService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> syncGoogleCalendar() async {
    // In a real app, this would use the Google Calendar API
    // For version 1, we pull in some dummy events to demonstrate sync.

    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    List<Task> dummyEvents = [
      Task(
        title: 'Client meeting',
        date: today,
        time: '10:00 AM',
        priority: 'High',
        category: 'Meeting',
        notes: 'Imported from Google Calendar',
      ),
      Task(
        title: 'Workshop session',
        date: today,
        time: '02:00 PM',
        priority: 'Medium',
        category: 'Workshop',
        notes: 'Imported from Google Calendar',
      ),
      Task(
        title: 'Podcast recording',
        date: today,
        time: '07:00 PM',
        priority: 'Medium',
        category: 'Content',
        notes: 'Imported from Google Calendar',
      ),
    ];

    // Check if they already exist to avoid duplicates
    List<Task> existingTasks = await _dbHelper.getTasksByDate(today);

    for (var event in dummyEvents) {
      bool exists = existingTasks.any((t) => t.title == event.title && t.time == event.time);
      if (!exists) {
        await _dbHelper.insertTask(event);
      }
    }
  }
}
