import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:task_1/models/recording.dart';
import 'package:task_1/services/storage_service.dart';

class RecordingsListScreen extends StatefulWidget {
  const RecordingsListScreen({super.key});
  @override
  State<RecordingsListScreen> createState() => _RecordingsListScreenState();
}

class _RecordingsListScreenState extends State<RecordingsListScreen> {
  List<Recording> list = [];

  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  String? playingId;

  @override
  void initState() {
    super.initState();
    _load();
    _player.openPlayer();
  }

  @override
  void dispose() {
    _player.closePlayer();
    super.dispose();
  }

  void _load() => setState(() => list = StorageService.recordings);

  Future<void> _rename(Recording r) async {
    final ctrl = TextEditingController(text: r.name);
    final newName = await showDialog<String>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Rename'),
            content: TextField(controller: ctrl),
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
          ),
    );
    if (newName != null && newName.isNotEmpty) {
      await StorageService.renameRecording(r.id, newName);
      _load();
    }
  }

  Future<void> _delete(Recording r) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Delete'),
            content: const Text(
              'Are you sure you want to delete this recording?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      await StorageService.deleteRecording(r.id);
      _load();
    }
  }

  Future<void> _share(Recording r) async {
    final f = File(r.path);
    if (await f.exists()) {
      await Share.shareXFiles([XFile(r.path)], text: r.name);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('File not found')));
    }
  }

  Future<void> _play(Recording r) async {
    if (playingId == r.id) {
      await _player.stopPlayer();
      setState(() => playingId = null);
      return;
    }
    await _player.startPlayer(
      fromURI: r.path,
      codec: Codec.aacADTS,
      whenFinished: () {
        setState(() => playingId = null);
      },
    );
    setState(() => playingId = r.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Recordings')),
      body: RefreshIndicator(
        onRefresh: () async => _load(),
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final r = list[i];
            return ListTile(
              leading: IconButton(
                icon: Icon(
                  playingId == r.id ? Icons.stop : Icons.play_arrow,
                  size: 30,
                  color: Colors.blue,
                ),
                onPressed: () => _play(r),
              ),
              title: Text(r.name),
              subtitle: Text(r.createdAt.toLocal().toString()),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'share') await _share(r);
                  if (v == 'rename') await _rename(r);
                  if (v == 'delete') await _delete(r);
                },
                itemBuilder:
                    (_) => const [
                      PopupMenuItem(value: 'share', child: Text('Share')),
                      PopupMenuItem(value: 'rename', child: Text('Rename')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
              ),
            );
          },
        ),
      ),
    );
  }
}
