import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../core/storage/preferences_service.dart';

//import 'lukeo_app.dart';

class AppBootstrap {
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    WidgetsFlutterBinding.ensureInitialized();

    final supabaseUrl = SupabaseConfig.url;
    final supabaseKey = SupabaseConfig.key;

    if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
      throw Exception(
          'Faltan las variables SUPABASE_URL o SUPABASE_PUBLISHABLE_KEY.');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
      debug: true,
    );

    await PreferencesService.init();
  }
}