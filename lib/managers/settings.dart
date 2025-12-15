import 'package:hive_flutter/hive_flutter.dart';

import '../models/difficulty.dart';

class SettingsService {
  static const _boxName = 'settingsBox';

  static Future<Box> _box() async => await Hive.openBox(_boxName);

  static Future<Difficulty> getDifficulty() async {
    final box = await _box();
    final s = box.get('difficulty', defaultValue: 'normal') as String;
    return parseDifficulty(s);
  }

  static Future<void> setDifficulty(Difficulty d) async {
    final box = await _box();
    await box.put('difficulty', d.name);
  }

  static Future<bool> getMascotEnabled() async {
    final box = await _box();
    return box.get('mascot', defaultValue: true) as bool;
  }

  static Future<void> setMascotEnabled(bool v) async {
    final box = await _box();
    await box.put('mascot', v);
  }

  static Future<bool> getSoundEnabled() async {
    final box = await _box();
    return box.get('sound', defaultValue: true) as bool;
  }

  static Future<void> setSoundEnabled(bool v) async {
    final box = await _box();
    await box.put('sound', v);
  }
}
