import 'package:flutter/material.dart';

import 'app/app_controller.dart';
import 'app/kids_app.dart';
import 'data/app_database.dart';
import 'services/speech_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(db: AppDatabase(), speech: SpeechService());
  runApp(KidsApp(controller: controller));
  controller.boot();
}
