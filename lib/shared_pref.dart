import 'package:firebaseapp/log.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesClass {
  static SharedPreferences? preferences;

  // Initializing shared preferences
  static Future<void> init() async {
    preferences = await SharedPreferences.getInstance();
  }

  // This method saves a string value to shared preferences with a specific key.
  static Future<void> setString(String key, String value) async {
    await preferences?.setString(key, value);
    if (kDebugMode) {
      debugPrint("Saved string for key : $key and value : $value");
    }
  }

  // This method retrieves a string value from shared preferences using a specific key; if no value is found, an empty string is returned.
  static String getString(String key) {
    if (kDebugMode) {
      debugPrint("Returning string for key : $key");
    }
    return preferences?.getString(key) ?? "";
  }

  static Future<void> setStringList(String key, String value) async {
    List<String> notificationList = preferences?.getStringList(key) ?? [];
    notificationList.add(value);
    logger.d(
      "SET VALUE\n"
      "KEY - $key\n"
      "VALUE - $notificationList",
    );
    await preferences?.setStringList(key, notificationList);
    if (kDebugMode) {
      debugPrint("Saved string for key : $key and value : $value");
    }
  }


  static List<String>? getStringList(String key) {
    List<String>? data = preferences?.getStringList(key);
    logger.i("GET VALUE\n"
        "KEY - $key\n"
        "VALUE - $data");
    if (kDebugMode) {
      debugPrint("Returning string for key : $key");
    }
    return data;
  }
}
