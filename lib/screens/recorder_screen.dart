import 'dart:async';
import 'package:flutter/material.dart';
import 'package:task_1/services/recorder_service.dart';
import 'package:task_1/services/storage_service.dart';

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  bool recording = false;
  bool paused = false;
  Duration elapsed = Duration.zero;
  Timer? timer;

  void _start() async {
    final rec = await RecorderService.start();
    if (rec == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Permission denied')));
      return;
    }
    setState(() => recording = true);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => elapsed += const Duration(seconds: 1));
    });
  }

  void _pause() async {
    await RecorderService.pause();
    setState(() => paused = true);
    timer?.cancel();
  }

  void _resume() async {
    await RecorderService.resume();
    setState(() => paused = false);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => elapsed += const Duration(seconds: 1));
    });
  }

  void _stop() async {
    timer?.cancel();
    final rec = await RecorderService.stopAndSave();
    setState(() {
      recording = false;
      paused = false;
      elapsed = Duration.zero;
    });
    if (rec != null) {
      final newName = await showDialog<String>(
        context: context,
        builder: (c) {
          final ctrl = TextEditingController(text: rec.name);
          return AlertDialog(
            title: const Text('Save Recording'),
            content: TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, ctrl.text.trim()),
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
      if (newName != null && newName.isNotEmpty) {
        await StorageService.renameRecording(rec.id, newName);
      }
    }
  }

  String _formatTime() {
    final mm = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recorder')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_formatTime(), style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 20),
            if (!recording)
              ElevatedButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.fiber_manual_record),
                label: const Text('Start'),
              )
            else ...[
              if (!paused)
                ElevatedButton.icon(
                  onPressed: _pause,
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                )
              else
                ElevatedButton.icon(
                  onPressed: _resume,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Resume'),
                ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: const Text('Stop'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
