import 'package:flutter/material.dart';
import 'package:task_1/screens/recorder_screen.dart';
import 'package:task_1/screens/recordings_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Recorder')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.mic),
              label: const Text('Start Recording'),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecorderScreen()),
                  ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.library_music),
              label: const Text('My Recordings'),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecordingsListScreen(),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
