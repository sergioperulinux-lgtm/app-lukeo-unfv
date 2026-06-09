import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app_bootstrap.dart';
import 'app/lukeo_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppBootstrap.init();

  runApp(
    const ProviderScope(
      child: LukeoApp(),
    ),
  );
}