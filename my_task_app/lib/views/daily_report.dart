import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';
import '../services/database_helper.dart';

class DailyReportScreen extends StatefulWidget {
  @override
  _DailyReportScreenState createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  int tasksPlanned = 0;
  int tasksCompleted = 0;
  int missedTasks = 0;
  int extraTasksCompleted = 0;
  int priorityTasksPending = 0;
  int tomorrowTasks = 0;

  List<Task> completedList = [];
  List<Task> missedList = [];
  List<Task> extraList = [];
  List<Task> tomorrowList = [];

  String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String displayDate = DateFormat('MMMM d').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  Future<void> _generateReport() async {
    List<Task> allTasks = await _dbHelper.getTasks();
    String tomorrowDate = DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 1)));

    int planned = 0;
    int completed = 0;
    int missed = 0;
    int extra = 0;
    int priorityPending = 0;
    int tomorrow = 0;

    List<Task> compList = [];
    List<Task> missList = [];
    List<Task> extList = [];
    List<Task> tomList = [];

    for (var task in allTasks) {
      if (task.date == todayDate) {
        if (!task.isExtra) planned++;

        if (task.isCompleted) {
          if (task.isExtra) {
            extra++;
            extList.add(task);
          } else {
            completed++;
            compList.add(task);
          }
        } else {
          missed++;
          missList.add(task);
          if (task.priority == 'High') priorityPending++;
        }
      } else if (task.date == tomorrowDate) {
        tomorrow++;
        tomList.add(task);
      } else if (task.date.compareTo(todayDate) < 0 && !task.isCompleted) {
         // Also count past incomplete tasks as missed if needed, but per spec "Missed Tasks" in daily report usually refers to today's missed.
         // Let's stick to today's missed.
      }
    }

    setState(() {
      tasksPlanned = planned;
      tasksCompleted = completed;
      missedTasks = missed;
      extraTasksCompleted = extra;
      priorityTasksPending = priorityPending;
      tomorrowTasks = tomorrow;

      completedList = compList;
      missedList = missList;
      extraList = extList;
      tomorrowList = tomList;
    });
  }

  Future<void> _shareToWhatsApp() async {
    String message = "Daily Productivity Report - $displayDate\n\n";

    if (completedList.isNotEmpty) {
      message += "Completed\n";
      for (var t in completedList) {
        message += "• ${t.title}\n";
      }
      message += "\n";
    }

    if (missedList.isNotEmpty) {
      message += "Missed\n";
      for (var t in missedList) {
        message += "• ${t.title}\n";
      }
      message += "\n";
    }

    if (extraList.isNotEmpty) {
      message += "Extra Completed\n";
      for (var t in extraList) {
        message += "• ${t.title}\n";
      }
      message += "\n";
    }

    if (tomorrowList.isNotEmpty) {
      message += "Tomorrow\n";
      for (var t in tomorrowList) {
        message += "• ${t.title}\n";
      }
    } else {
      message += "Tomorrow\n• No tasks planned yet.\n";
    }

    final encodedMessage = Uri.encodeComponent(message);
    final url = Uri.parse("whatsapp://send?text=$encodedMessage");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      // Fallback or show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("WhatsApp not installed or couldn't launch."))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daily Report - $displayDate')),
      body: RefreshIndicator(
        onRefresh: _generateReport,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            _buildStatCard('Tasks Planned', tasksPlanned.toString()),
            _buildStatCard('Tasks Completed', tasksCompleted.toString()),
            _buildStatCard('Missed Tasks', missedTasks.toString(), textColor: Colors.red),
            _buildStatCard('Extra Tasks Completed', extraTasksCompleted.toString(), textColor: Colors.green),
            _buildStatCard('Priority Tasks Pending', priorityTasksPending.toString(), textColor: Colors.orange),
            _buildStatCard('Tomorrow Schedule', '$tomorrowTasks tasks planned'),

            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.share),
              label: Text('Send 10 PM WhatsApp Report'),
              onPressed: _shareToWhatsApp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // WhatsApp color approximation
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, {Color? textColor}) {
    return Card(
      child: ListTile(
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textColor ?? Colors.black87,
          ),
        ),
      ),
    );
  }
}
