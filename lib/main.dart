import 'package:flutter/material.dart';

import 'app/app_controller.dart';
import 'app/kids_app.dart';
import 'data/app_database.dart';
import 'services/guardian_auth.dart';
import 'services/speech_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Swap StubGuardianAuth for the real accounts service here; no screen changes.
  final db = AppDatabase();
  final controller = AppController(
    db: db,
    speech: SpeechService(),
    auth: StubGuardianAuth(db: db),
  );
  runApp(KidsApp(controller: controller));
  controller.boot();
}
