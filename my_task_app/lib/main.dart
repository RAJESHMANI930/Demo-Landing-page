import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'views/home_page.dart';
import 'services/database_helper.dart';
import 'services/mock_calendar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the database and ensure table is created
  await DatabaseHelper().database;

  // Sync mock Google Calendar events
  await MockCalendarService().syncGoogleCalendar();

  runApp(MyTaskApp());
}

class MyTaskApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Task App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
