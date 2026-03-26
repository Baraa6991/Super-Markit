// ignore_for_file: file_names

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supermarkit/Core/constant/app_strings.dart';

import 'SharedPreferencesProvider.dart';

class AppSharedPreferences {
  static SharedPreferencesProvider? sharedPreferencesProvider;
  static late SharedPreferences preferences;
  static Future<void> init() async {
    sharedPreferencesProvider = await SharedPreferencesProvider.getInstance();
    preferences = await SharedPreferences.getInstance();
  }

  //token
  static String get getToken =>
      sharedPreferencesProvider!.read(AppStrings.token) ?? '';
  static dynamic saveToken(String value) =>
      sharedPreferencesProvider!.save(AppStrings.token, value);
  static bool get hasToken =>
      sharedPreferencesProvider!.contains(AppStrings.token);
  static dynamic removeToken() => sharedPreferencesProvider!.remove(AppStrings.token);

  static String get getFcmToken =>
      sharedPreferencesProvider!.read(AppStrings.fcmToken) ?? '';

  static dynamic saveFcmToken(String value) =>
      sharedPreferencesProvider!.save(AppStrings.fcmToken, value);

  static bool get hasFcmToken =>
      sharedPreferencesProvider!.contains(AppStrings.fcmToken);

  static dynamic removeFcmToken() =>
      sharedPreferencesProvider!.remove(AppStrings.fcmToken);

  //lang
  static String get getArLang =>
      sharedPreferencesProvider!.read(AppStrings.language) ?? "en";
  static dynamic saveArLang(String value) =>
      sharedPreferencesProvider!.save(AppStrings.language, value);
  static bool get hasArLang =>
      sharedPreferencesProvider!.contains(AppStrings.language);
  static dynamic removeArLang() =>
      sharedPreferencesProvider!.remove(AppStrings.language);

  // userId
  static int? get getUserId =>
      sharedPreferencesProvider!.read(AppStrings.userId) ?? 0;

  static dynamic saveUserId(int value) =>
      sharedPreferencesProvider!.save(AppStrings.userId, value);

  static bool get hasUserId =>
      sharedPreferencesProvider!.contains(AppStrings.userId);

  static dynamic removeUserId() => sharedPreferencesProvider!.remove(AppStrings.userId);

  // role
  static String get getRole =>
      sharedPreferencesProvider!.read(AppStrings.role) ?? '';

  static dynamic saveRole(String value) =>
      sharedPreferencesProvider!.save(AppStrings.role, value);

  static bool get hasRole =>
      sharedPreferencesProvider!.contains(AppStrings.role);

  static dynamic removeRole() => sharedPreferencesProvider!.remove(AppStrings.role);
}
