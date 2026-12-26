import 'package:flutter/material.dart';
import 'app/app.dart';
import 'providers/app_state.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final appState = AppState(storage);
  runApp(CarCareDiyApp(appState: appState));
}
