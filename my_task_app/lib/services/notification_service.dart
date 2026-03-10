import '../models/task.dart';

class NotificationService {
  // A placeholder service for version 1
  // Local notifications would typically use flutter_local_notifications package

  static void scheduleReminder(Task task) {
    // Logic to calculate 30 minutes before task.time
    // schedule local notification

    print("Mock Notification Scheduled: '${task.title}' starts in 30 minutes.");
  }
}
