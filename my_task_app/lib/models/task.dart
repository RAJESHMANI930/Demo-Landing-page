class Task {
  final int? id;
  final String title;
  final String date;
  final String time;
  final String priority;
  final String category;
  final String? notes;
  final bool isCompleted;
  final bool isExtra;
  final String? timeSpent; // For extra tasks

  Task({
    this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.priority,
    required this.category,
    this.notes,
    this.isCompleted = false,
    this.isExtra = false,
    this.timeSpent,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'time': time,
      'priority': priority,
      'category': category,
      'notes': notes,
      'isCompleted': isCompleted ? 1 : 0,
      'isExtra': isExtra ? 1 : 0,
      'timeSpent': timeSpent,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      date: map['date'],
      time: map['time'],
      priority: map['priority'],
      category: map['category'],
      notes: map['notes'],
      isCompleted: map['isCompleted'] == 1,
      isExtra: map['isExtra'] == 1,
      timeSpent: map['timeSpent'],
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? date,
    String? time,
    String? priority,
    String? category,
    String? notes,
    bool? isCompleted,
    bool? isExtra,
    String? timeSpent,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isExtra: isExtra ?? this.isExtra,
      timeSpent: timeSpent ?? this.timeSpent,
    );
  }
}
