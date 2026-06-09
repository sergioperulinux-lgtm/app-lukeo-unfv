import 'package:shared_preferences/shared_preferences.dart';

class SettingsLocalDatasource {
  final SharedPreferences preferences;
  SettingsLocalDatasource({required this.preferences});
}
