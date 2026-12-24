import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/curriculum.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/app_database.dart';
import '../data/models.dart';
import '../data/web_io.dart';
import '../services/guardian_auth.dart';
import '../services/speech_service.dart';

enum AppScreen { boot, role, guardianSignIn, users, welcome, setup, picker, home, section, station }

/// Progress for a profile that is still being created is kept under this id,
/// so a half-finished setup survives a closed tab.
const String kDraftProgressId = '__draft__';

class AppController extends ChangeNotifier {
  AppController({required this.db, required this.speech, required this.auth});

  final AppDatabase db;
  final SpeechService speech;

  /// The seam to whoever proves who the guardian is. Today a local stub.
  final GuardianAuth auth;

  AppScreen screen = AppScreen.boot;
  bool isArabic = true;
  bool soundOn = true;
  List<Child> children = const [];
  Child? activeChild;
  GuardianAccount? guardian;
  List<GuardianAccount> guardianAccounts = const [];
  String? authError;
  bool authBusy = false;
  bool signUpMode = false;
  bool _setupReturnsToUsers = false;

  /// The guardian area is unlocked only for this visit. Leaving it or signing
  /// out locks it again, so the password is asked every time a child hands the
  /// tablet over.
  bool guardianUnlocked = false;
  ChildProgress? progress;
  SectionDef? currentSection;
  String? currentStationId;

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
    guardianAccounts = await auth.knownAccounts();
    guardian = await auth.current();
    final activeId = settings.activeChildId;
    activeChild = activeId == null ? null : childById(activeId);
    await _restoreLocation();
    notifyListeners();
  }

  /// A shared tablet asks who is holding it; a tablet with one child and no
  /// guardian account opens straight into that child's place.
  bool get needsRoleChoice => guardianAccounts.isNotEmpty || children.length > 1;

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
    if (needsRoleChoice) {
      screen = AppScreen.role;
      return;
    }
    await _resumeChild();
  }

  /// Put the child back exactly where they stopped: mid-section if they were
  /// mid-section, otherwise the sections home.
  Future<void> _resumeChild() async {
    final child = activeChild;
    if (child == null) {
      screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
      return;
    }
    progress = await db.loadProgress(child.id);
    final section = sectionById(progress?.lastSection);
    if (progress?.lastScreen == 'section' && section != null) {
      currentSection = section;
      screen = AppScreen.section;
      return;
    }
    screen = AppScreen.home;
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
    screen = _setupReturnsToUsers ? AppScreen.users : AppScreen.home;
    _setupReturnsToUsers = false;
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
    screen = _setupReturnsToUsers
        ? AppScreen.users
        : (children.isEmpty ? AppScreen.welcome : AppScreen.picker);
    _setupReturnsToUsers = false;
    notifyListeners();
  }


  // --- sections and stations ---------------------------------------------
  StationRecord recordFor(String stationId) =>
      progress?.stations[stationId] ?? const StationRecord(completed: false);

  bool isCompleted(String stationId) => recordFor(stationId).completed;

  bool isUnlocked(SectionDef section, int index) =>
      index == 0 || isCompleted(section.stations[index - 1].id);

  int completedCount(SectionDef section) =>
      section.stations.where((s) => isCompleted(s.id)).length;

  int totalStars(SectionDef section) =>
      section.stations.fold(0, (sum, s) => sum + recordFor(s.id).stars);

  Future<void> openSection(SectionDef section) async {
    currentSection = section;
    currentStationId = null;
    screen = AppScreen.section;
    notifyListeners();
    await _saveLocation('section', sectionId: section.id);
  }

  Future<void> openStation(StationDef station) async {
    currentStationId = station.id;
    screen = AppScreen.station;
    notifyListeners();
    await _saveLocation('station', sectionId: currentSection?.id, stationId: station.id);
    speakKey('speakStation');
  }

  Future<void> backToSection() async {
    currentStationId = null;
    screen = currentSection == null ? AppScreen.home : AppScreen.section;
    notifyListeners();
    await _saveLocation(currentSection == null ? 'home' : 'section', sectionId: currentSection?.id);
  }

  Future<void> backToHome() async {
    currentSection = null;
    currentStationId = null;
    screen = AppScreen.home;
    notifyListeners();
    await _saveLocation('home');
  }

  Future<void> _saveLocation(String where, {String? sectionId, String? stationId}) async {
    final child = activeChild;
    if (child == null) return;
    final base = progress ?? ChildProgress(childId: child.id, lastScreen: 'home');
    progress = base.copyWith(
      lastScreen: where,
      lastSection: sectionId,
      lastStation: stationId ?? base.lastStation,
      updatedAt: DateTime.now(),
    );
    await db.saveProgress(progress!);
  }

  Future<void> recordAttempt(StationDef station) async {
    final child = activeChild;
    if (child == null) return;
    final base = progress ?? ChildProgress(childId: child.id, lastScreen: 'home');
    final rec = recordFor(station.id);
    final updated = Map<String, StationRecord>.from(base.stations)
      ..[station.id] = rec.copyWith(attempts: rec.attempts + 1);
    progress = base.copyWith(stations: updated, updatedAt: DateTime.now());
    await db.saveProgress(progress!);
    notifyListeners();
  }

  Future<void> completeStation(StationDef station, {required int stars}) async {
    final child = activeChild;
    if (child == null) return;
    final base = progress ?? ChildProgress(childId: child.id, lastScreen: 'home');
    final rec = recordFor(station.id);
    final updated = Map<String, StationRecord>.from(base.stations)
      ..[station.id] = rec.copyWith(
        completed: true,
        stars: stars > rec.stars ? stars : rec.stars,
        attempts: rec.attempts + 1,
        completedAt: DateTime.now(),
      );
    progress = base.copyWith(stations: updated, updatedAt: DateTime.now());
    await db.saveProgress(progress!);
    notifyListeners();
  }

  StationDef? nextStationAfter(SectionDef section, StationDef station) {
    final index = section.stations.indexWhere((s) => s.id == station.id);
    if (index < 0 || index + 1 >= section.stations.length) return null;
    return section.stations[index + 1];
  }

  // --- children -----------------------------------------------------------
  Future<void> openChild(Child child) async {
    activeChild = child;
    progress = await db.loadProgress(child.id);
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: child.id),
    );
    await _resumeChild();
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
      if (screen != AppScreen.users) {
        screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
      }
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

  // --- who is using it ----------------------------------------------------
  void chooseChild() {
    screen = AppScreen.picker;
    notifyListeners();
    speakKey('speakWho');
  }

  void chooseGuardian() {
    if (guardian != null && guardianUnlocked) {
      screen = AppScreen.users;
    } else {
      authError = null;
      authBusy = false;
      signUpMode = false;
      screen = AppScreen.guardianSignIn;
    }
    notifyListeners();
  }

  void openUsers() {
    if (guardian != null && guardianUnlocked) {
      screen = AppScreen.users;
    } else {
      authError = null;
      authBusy = false;
      signUpMode = false;
      screen = AppScreen.guardianSignIn;
    }
    notifyListeners();
  }

  void backFromUsers() {
    guardianUnlocked = false;
    if (activeChild != null) {
      screen = AppScreen.home;
    } else {
      screen = children.isEmpty ? AppScreen.welcome : AppScreen.picker;
    }
    notifyListeners();
  }

  void backFromSignIn() {
    screen = guardian == null && !needsRoleChoice ? AppScreen.home : AppScreen.role;
    notifyListeners();
  }

  void setAuthError(String? code) {
    authError = code;
    notifyListeners();
  }

  void toggleSignUpMode() {
    signUpMode = !signUpMode;
    authError = null;
    notifyListeners();
  }

  Future<bool> signInGuardian(String email, String password) async {
    authBusy = true;
    authError = null;
    notifyListeners();
    try {
      guardian = await auth.signIn(email: email, password: password);
      guardianAccounts = await auth.knownAccounts();
      authBusy = false;
      guardianUnlocked = true;
      screen = AppScreen.users;
      notifyListeners();
      return true;
    } on AuthFailure catch (f) {
      authBusy = false;
      authError = f.code;
      notifyListeners();
      return false;
    } catch (_) {
      authBusy = false;
      authError = 'networkError';
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpGuardian(String email, String password) async {
    authBusy = true;
    authError = null;
    notifyListeners();
    try {
      guardian = await auth.signUp(email: email, password: password);
      guardianAccounts = await auth.knownAccounts();
      authBusy = false;
      signUpMode = false;
      guardianUnlocked = true;
      screen = AppScreen.users;
      notifyListeners();
      return true;
    } on AuthFailure catch (f) {
      authBusy = false;
      authError = f.code;
      notifyListeners();
      return false;
    } catch (_) {
      authBusy = false;
      authError = 'networkError';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOutGuardian() async {
    await auth.signOut();
    guardian = null;
    guardianUnlocked = false;
    screen = AppScreen.role;
    notifyListeners();
  }

  // --- users --------------------------------------------------------------
  Future<void> updateChild(Child updated) async {
    await db.saveChild(updated);
    children = await db.loadChildren();
    if (activeChild?.id == updated.id) activeChild = childById(updated.id);
    notifyListeners();
  }

  void startNewChildForGuardian() {
    _setupReturnsToUsers = true;
    startNewChild();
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
