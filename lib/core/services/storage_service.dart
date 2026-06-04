import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static Future<void> init() async {
    await Hive.initFlutter();
  }

  static Future<Box<String>> openBox(String name) async {
    return Hive.openBox<String>(name);
  }

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
