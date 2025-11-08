import 'package:flutter/material.dart';
import 'package:task_1/screens/home_screen.dart';
import 'package:task_1/services/recorder_service.dart';

//create new branch and create PR
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RecorderService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Voice Recorder',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}
