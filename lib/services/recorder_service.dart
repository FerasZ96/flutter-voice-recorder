import 'dart:async';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:task_1/models/recording.dart';
import 'package:task_1/services/storage_service.dart';

class RecorderService {
  static final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  static bool _initialized = false;
  static String? _path;
  static String? _id;

  static Future<void> init() async {
    if (_initialized) return;
    await _recorder.openRecorder();
    _initialized = true;
    await StorageService.init();
  }

  static Future<bool> _requestPermissions() async {
    var mic = await Permission.microphone.request();
    var storage = await Permission.storage.request();
    return mic.isGranted && storage.isGranted;
  }

  static Future<Recording?> start() async {
    if (!await _requestPermissions()) return null;

    final dir = await getApplicationDocumentsDirectory();
    final id = const Uuid().v4();
    final filePath = '${dir.path}/recording_$id.aac';
    _id = id;
    _path = filePath;

    await _recorder.startRecorder(toFile: filePath, codec: Codec.aacADTS);
    return Recording(
      id: id,
      name: 'Recording ${DateTime.now().toString().substring(0, 16)}',
      path: filePath,
      createdAt: DateTime.now(),
      durationMillis: -1,
    );
  }

  static Future<void> pause() async => _recorder.pauseRecorder();
  static Future<void> resume() async => _recorder.resumeRecorder();

  static Future<Recording?> stopAndSave({String? name}) async {
    await _recorder.stopRecorder();
    if (_path == null || _id == null) return null;

    final rec = Recording(
      id: _id!,
      name: name ?? 'Recording ${DateTime.now().toString().substring(0, 16)}',
      path: _path!,
      createdAt: DateTime.now(),
      durationMillis: -1,
    );

    await StorageService.addRecording(rec);
    _path = null;
    _id = null;

    return rec;
  }
}
