import 'dart:convert';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  static const String boxName = 'yalla_da7_storage';
  static late Box _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(boxName);
  }

  static dynamic read(String key) => _box.get(key);

  static Future<void> write(String key, dynamic value) async {
    await _box.put(key, value);
  }

  static Future<void> clearAll() async {
    await _box.clear();
  }

  /// Export entire local database to a JSON backup file
  static Future<File> exportBackupJson(Map<String, dynamic> payload) async {
    final dir = await getApplicationDocumentsDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/yalla_da7_backup_$ts.json');
    await file.writeAsString(jsonEncode(payload));
    return file;
  }

  /// Parse JSON backup string safely
  static Map<String, dynamic>? parseBackup(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }
}
