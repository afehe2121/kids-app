import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import '../data/web_io.dart';
import '../services/speech_service.dart';

enum AppScreen { boot, welcome, setup, picker, home }

/// Progress for a profile that is still being created is kept under this id,
/// so a half-finished setup survives a closed tab.
const String kDraftProgressId = '__draft__';

class AppController extends ChangeNotifier {
  AppController({required this.db, required this.speech});

  final AppDatabase db;
  final SpeechService speech;

  AppScreen screen = AppScreen.boot;
  bool isArabic = true;
  bool soundOn = true;
  List<Child> children = const [];
  Child? activeChild;
  ChildProgress? progress;

  int setupStep = 0;
  String draftName = '';
  int? draftAge;
  String draftAvatarKind = 'picture';
  String draftAvatarValue = 'cat';

  bool justSaved = false;
  String? toast;

  Timer? _nameTimer;
  Timer? _savedTimer;

  L10n get l10n => L10n(isArabic);

  Child? childById(String id) {
    for (final c in children) {
      if (c.id == id) return c;
    }
    return null;
  }

  // --- lifecycle ----------------------------------------------------------
  Future<void> boot() async {
    await db.open();
    final settings = await db.loadSettings();
    isArabic = settings.isArabic;
    soundOn = settings.soundOn;
    children = await db.loadChildren();
    final activeId = settings.activeChildId;
    activeChild = activeId == null ? null : childById(activeId);
    await _restoreLocation();
    notifyListeners();
  }

  Future<void> _restoreLocation() async {
    final draft = await db.loadProgress(kDraftProgressId);
    if (draft != null && draft.lastScreen == 'setup') {
      setupStep = draft.setupStep.clamp(0, 2);
      draftName = draft.draftName;
      draftAge = draft.draftAge;
      draftAvatarKind = draft.draftAvatarKind;
      draftAvatarValue = draft.draftAvatarValue;
      screen = AppScreen.setup;
      return;
    }
    if (activeChild != null) {
      progress = await db.loadProgress(activeChild!.id);
      screen = AppScreen.home;
      return;
    }
    screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
  }

  // --- child setup --------------------------------------------------------
  void startNewChild() {
    draftName = '';
    draftAge = null;
    draftAvatarKind = 'picture';
    draftAvatarValue = Child.pictureValues.first;
    setupStep = 0;
    screen = AppScreen.setup;
    notifyListeners();
    _persistDraft();
    _speakForStep();
  }

  void setName(String value) {
    draftName = value;
    notifyListeners();
    _nameTimer?.cancel();
    _nameTimer = Timer(const Duration(milliseconds: 350), _persistDraft);
  }

  void setAge(int ageYears) {
    draftAge = ageYears;
    final kind = Child.defaultKindFor(ageYears);
    draftAvatarKind = kind;
    draftAvatarValue = kind == 'picture' ? Child.pictureValues.first : '1';
    notifyListeners();
    _persistDraft();
  }

  void setAvatarKind(String kind) {
    if (draftAvatarKind == kind) return;
    draftAvatarKind = kind;
    draftAvatarValue = kind == 'picture' ? Child.pictureValues.first : '1';
    notifyListeners();
    _persistDraft();
  }

  void setAvatarValue(String value) {
    draftAvatarValue = value;
    notifyListeners();
    _persistDraft();
  }

  void setStep(int step) {
    setupStep = step.clamp(0, 2);
    notifyListeners();
    _persistDraft();
    _speakForStep();
  }

  bool get canAdvance {
    if (setupStep == 0) return draftName.trim().isNotEmpty;
    if (setupStep == 1) return draftAge != null;
    return true;
  }

  Future<void> nextStep() async {
    if (setupStep < 2) {
      setStep(setupStep + 1);
    } else {
      await finishSetup();
    }
  }

  Future<void> finishSetup() async {
    final trimmed = draftName.trim();
    final name = trimmed.isEmpty ? (isArabic ? 'بطل' : 'Champion') : trimmed;
    final child = Child(
      id: newId(),
      name: name,
      ageYears: draftAge ?? 7,
      avatarKind: draftAvatarKind,
      avatarValue: draftAvatarValue,
      colorIndex: children.length % AppColors.avatarPalette.length,
      createdAt: DateTime.now(),
    );
    await db.saveChild(child);
    children = await db.loadChildren();
    activeChild = child;
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: child.id),
    );
    progress = ChildProgress(childId: child.id, lastScreen: 'home', updatedAt: DateTime.now());
    await db.saveProgress(progress!);
    await db.deleteProgress(kDraftProgressId);
    setupStep = 0;
    draftName = '';
    draftAge = null;
    screen = AppScreen.home;
    notifyListeners();
  }

  Future<void> _persistDraft() async {
    await db.saveProgress(ChildProgress(
      childId: kDraftProgressId,
      lastScreen: 'setup',
      setupStep: setupStep,
      draftName: draftName,
      draftAge: draftAge,
      draftAvatarKind: draftAvatarKind,
      draftAvatarValue: draftAvatarValue,
      updatedAt: DateTime.now(),
    ));
    justSaved = true;
    notifyListeners();
    _savedTimer?.cancel();
    _savedTimer = Timer(const Duration(milliseconds: 1400), () {
      justSaved = false;
      notifyListeners();
    });
  }

  Future<void> cancelSetup() async {
    await db.deleteProgress(kDraftProgressId);
    draftName = '';
    draftAge = null;
    setupStep = 0;
    screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
    notifyListeners();
  }

  // --- children -----------------------------------------------------------
  Future<void> openChild(Child child) async {
    activeChild = child;
    progress = await db.loadProgress(child.id);
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: child.id),
    );
    screen = AppScreen.home;
    notifyListeners();
  }

  void switchChild() {
    screen = AppScreen.picker;
    notifyListeners();
  }

  Future<void> deleteChild(String id) async {
    await db.deleteChild(id);
    children = await db.loadChildren();
    if (activeChild?.id == id) {
      activeChild = null;
      progress = null;
      await db.saveSettings(AppSettings(isArabic: isArabic, soundOn: soundOn));
      screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
    }
    notifyListeners();
  }

  Future<void> tapStation(String id) async {
    final child = activeChild;
    if (child == null) return;
    final p = (progress ?? ChildProgress(childId: child.id, lastScreen: 'home'))
        .copyWith(lastStation: id, updatedAt: DateTime.now());
    progress = p;
    await db.saveProgress(p);
    notifyListeners();
  }

  // --- settings -----------------------------------------------------------
  Future<void> setLanguage(bool arabic) async {
    if (isArabic == arabic) return;
    isArabic = arabic;
    notifyListeners();
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: activeChild?.id),
    );
  }

  Future<void> toggleSound() async {
    soundOn = !soundOn;
    if (!soundOn) await speech.stop();
    notifyListeners();
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: activeChild?.id),
    );
  }

  // --- backup -------------------------------------------------------------
  Future<String> exportProgress() async {
    final data = await db.exportAll();
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final name = 'rihla-progress-$stamp.json';
    downloadTextFile(name, const JsonEncoder.withIndent('  ').convert(data), 'application/json');
    return name;
  }

  Future<bool> importProgress() async {
    final text = await pickTextFile();
    if (text == null) return false;
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) return false;
      final map = Map<String, Object?>.from(decoded);
      if (map['app'] != 'rihla') return false;
      await db.importAll(map);
      final settings = await db.loadSettings();
      isArabic = settings.isArabic;
      soundOn = settings.soundOn;
      children = await db.loadChildren();
      final activeId = settings.activeChildId;
      activeChild = activeId == null ? null : childById(activeId);
      progress = activeChild == null ? null : await db.loadProgress(activeChild!.id);
      screen = activeChild != null
          ? AppScreen.home
          : (children.isEmpty ? AppScreen.welcome : AppScreen.picker);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // --- speech -------------------------------------------------------------
  void speakKey(String key) {
    if (!soundOn) return;
    speech.speak(l10n.t(key), arabic: isArabic);
  }

  void _speakForStep() {
    if (setupStep == 0) {
      speakKey('speakName');
    } else if (setupStep == 1) {
      speakKey('speakAge');
    } else {
      speakKey('speakAvatar');
    }
  }

  @override
  void dispose() {
    _nameTimer?.cancel();
    _savedTimer?.cancel();
    super.dispose();
  }
}
