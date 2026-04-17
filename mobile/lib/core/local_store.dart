import "dart:convert";

import "package:hive_flutter/hive_flutter.dart";

class LocalStore {
  static const _boxName = "guvenli_cache";

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_boxName);
  }

  Box<String> get _box => Hive.box<String>(_boxName);

  Map<String, dynamic>? readJson(String key) {
    final raw = _box.get(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<void> writeJson(String key, Map<String, dynamic> value) {
    return _box.put(key, jsonEncode(value));
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
