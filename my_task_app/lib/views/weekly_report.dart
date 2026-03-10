import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/task.dart';
import '../services/database_helper.dart';

class WeeklyReportScreen extends StatefulWidget {
  @override
  _WeeklyReportScreenState createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  int totalTasksCompleted = 0;
  int totalMissedTasks = 0;
  String mostProductiveDay = 'N/A';
  String mainActivity = 'N/A';

  List<BarChartGroupData> barGroups = [];

  @override
  void initState() {
    super.initState();
    _generateWeeklyReport();
  }

  Future<void> _generateWeeklyReport() async {
    List<Task> allTasks = await _dbHelper.getTasks();

    DateTime today = DateTime.now();
    DateTime startOfWeek = today.subtract(Duration(days: today.weekday - 1)); // Monday

    int completed = 0;
    int missed = 0;

    Map<String, int> completedByDay = {
      'Mon': 0, 'Tue': 0, 'Wed': 0, 'Thu': 0, 'Fri': 0, 'Sat': 0, 'Sun': 0
    };
    Map<String, int> categoryCounts = {};

    for (var task in allTasks) {
      DateTime taskDate = DateFormat('yyyy-MM-dd').parse(task.date);

      // Check if task is within this week (Mon-Sun)
      if (taskDate.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
          taskDate.isBefore(startOfWeek.add(Duration(days: 7)))) {

        if (task.isCompleted) {
          completed++;
          String dayName = DateFormat('E').format(taskDate); // Mon, Tue, etc.
          completedByDay[dayName] = (completedByDay[dayName] ?? 0) + 1;

          categoryCounts[task.category] = (categoryCounts[task.category] ?? 0) + 1;
        } else if (taskDate.isBefore(today) || taskDate.isAtSameMomentAs(today)) {
           // Past or today incomplete tasks are missed
           missed++;
        }
      }
    }

    String productiveDay = 'N/A';
    int maxCompleted = 0;
    completedByDay.forEach((day, count) {
      if (count > maxCompleted) {
        maxCompleted = count;
        productiveDay = day;
      }
    });

    String topCategory = 'N/A';
    int maxCategoryCount = 0;
    categoryCounts.forEach((cat, count) {
      if (count > maxCategoryCount) {
        maxCategoryCount = count;
        topCategory = cat;
      }
    });

    List<BarChartGroupData> newBarGroups = [];
    int index = 0;
    completedByDay.forEach((day, count) {
      newBarGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: count.toDouble(),
              color: Colors.blue,
              width: 15,
              borderRadius: BorderRadius.circular(4),
            )
          ],
        )
      );
      index++;
    });

    setState(() {
      totalTasksCompleted = completed;
      totalMissedTasks = missed;
      mostProductiveDay = productiveDay == 'N/A' ? 'None' : productiveDay;
      mainActivity = topCategory == 'N/A' ? 'None' : topCategory;
      barGroups = newBarGroups;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Weekly Productivity')),
      body: RefreshIndicator(
        onRefresh: _generateWeeklyReport,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            _buildStatCard('Tasks Completed', totalTasksCompleted.toString()),
            _buildStatCard('Missed Tasks', totalMissedTasks.toString(), textColor: Colors.red),
            _buildStatCard('Most Productive Day', mostProductiveDay),
            _buildStatCard('Main Activity', mainActivity),

            SizedBox(height: 30),
            Text('Tasks Completed This Week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Container(
              height: 200,
              padding: EdgeInsets.only(right: 16),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 10, // Default max, could be dynamic
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 12);
                          Widget text;
                          switch (value.toInt()) {
                            case 0: text = const Text('M', style: style); break;
                            case 1: text = const Text('T', style: style); break;
                            case 2: text = const Text('W', style: style); break;
                            case 3: text = const Text('T', style: style); break;
                            case 4: text = const Text('F', style: style); break;
                            case 5: text = const Text('S', style: style); break;
                            case 6: text = const Text('S', style: style); break;
                            default: text = const Text('', style: style); break;
                          }
                          return SideTitleWidget(axisSide: meta.axisSide, child: text);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups.isEmpty ? _emptyGroups() : barGroups,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _emptyGroups() {
    return List.generate(7, (index) => BarChartGroupData(x: index, barRods: [BarChartRodData(toY: 0, color: Colors.grey)]));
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
