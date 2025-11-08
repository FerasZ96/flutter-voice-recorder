import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:task_1/models/recording.dart';

class StorageService {
  static late File _file;
  static List<Recording> _records = [];

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/recordings.json');

    if (!await _file.exists()) {
      await _file.create();
      await _file.writeAsString(jsonEncode([]));
    }

    final content = await _file.readAsString();
    if (content.isNotEmpty) {
      try {
        final list = jsonDecode(content) as List;
        _records = list.map((e) => Recording.fromMap(e)).toList();
      } catch (_) {
        _records = [];
      }
    }
  }

  static List<Recording> get recordings {
    final sorted = List<Recording>.from(_records);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  static Future<void> _save() async {
    await _file.writeAsString(
      jsonEncode(_records.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> addRecording(Recording r) async {
    _records.add(r);
    await _save();
  }

  static Future<void> renameRecording(String id, String newName) async {
    final i = _records.indexWhere((r) => r.id == id);
    if (i == -1) return;
    _records[i].name = newName;
    await _save();
  }

  static Future<void> deleteRecording(String id) async {
    final i = _records.indexWhere((r) => r.id == id);
    if (i == -1) return;
    final rec = _records[i];
    final f = File(rec.path);
    if (await f.exists()) await f.delete();
    _records.removeAt(i);
    await _save();
  }
}
