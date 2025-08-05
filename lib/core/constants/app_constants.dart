import 'package:hive/hive.dart';

class AppConstants {
  static const String temperatureBox = 'temperature_records';
  static const String receptionBox = 'reception_records';
  static const String oilBox = 'oil_records';
  static const String userBox = 'user_data';

  static Future<void> registerHiveAdapters() async {
    // Register all Hive adapters here
    // Hive.registerAdapter(TemperatureRecordAdapter());
    // Hive.registerAdapter(ReceptionRecordAdapter());
    // etc...
    
    await Future.wait([
      Hive.openBox(temperatureBox),
      Hive.openBox(receptionBox),
      Hive.openBox(oilBox),
      Hive.openBox(userBox),
    ]);
  }
}