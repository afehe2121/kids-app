import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/charts.dart';
import '../content/curriculum.dart';
import '../content/quran.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/app_database.dart';
import '../data/chart_models.dart';
import '../data/models.dart';
import '../data/web_io.dart';
import '../services/guardian_auth.dart';
import '../services/quran_player.dart';
import '../services/speech_service.dart';

enum AppScreen {
  boot,
  role,
  guardianSignIn,
  users,
  welcome,
  setup,
  picker,
  home,
  section,
  station,
  charts,
  chart,
  chartEditor,
  quranSurahs,
  quranPlayer,
}

/// Progress for a profile that is still being created is kept under this id,
/// so a half-finished setup survives a closed tab.
const String kDraftProgressId = '__draft__';

class AppController extends ChangeNotifier {
  AppController({required this.db, required this.speech, required this.auth});

  final AppDatabase db;
  final SpeechService speech;

  /// The seam to whoever proves who the guardian is. Today a local stub.
  final GuardianAuth auth;

  /// Listening state for the Quran section. Its changes flow through this
  /// controller, so one notify repaints whatever is on screen.
  late final QuranPlayer quran = QuranPlayer(onReciterChanged: _persistSettings)
    ..addListener(notifyListeners);

  String get reciterId => quran.reciter.id;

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

  // --- back button --------------------------------------------------------
  /// True when there is a screen behind this one. The home screen and the very
  /// first screens are the bottom of the stack, so back stays put there.
  bool get canGoBack => switch (screen) {
        AppScreen.boot ||
        AppScreen.welcome ||
        AppScreen.role ||
        AppScreen.home =>
          false,
        _ => true,
      };

  Future<void> goBack() async {
    switch (screen) {
      case AppScreen.guardianSignIn:
        backFromSignIn();
      case AppScreen.users:
        backFromUsers();
      case AppScreen.setup:
        await cancelSetup();
      case AppScreen.picker:
        screen = activeChild == null ? AppScreen.role : AppScreen.home;
        notifyListeners();
      case AppScreen.section:
        await backToHome();
      case AppScreen.station:
        await backToSection();
      case AppScreen.charts:
        await backToHome();
      case AppScreen.chart:
        backFromChart();
      case AppScreen.chartEditor:
        backFromEditor();
      case AppScreen.quranSurahs:
        backFromQuran();
      case AppScreen.quranPlayer:
        backFromQuranPlayer();
      case AppScreen.boot:
      case AppScreen.welcome:
      case AppScreen.role:
      case AppScreen.home:
        break;
    }
  }

  // --- Quran section ------------------------------------------------------
  Future<void> openQuran() async {
    screen = AppScreen.quranSurahs;
    notifyListeners();
    await quran.refreshDownloads();
  }

  Future<void> openSurah(Surah surah) async {
    screen = AppScreen.quranPlayer;
    notifyListeners();
    await quran.openSurah(surah);
  }

  void backFromQuranPlayer() {
    quran.stop();
    screen = AppScreen.quranSurahs;
    notifyListeners();
  }

  void backFromQuran() {
    quran.stop();
    screen = AppScreen.home;
    notifyListeners();
  }

  Future<void> setReciter(String id) async {
    await quran.setReciter(id);
    notifyListeners();
  }

  Future<void> _persistSettings() => db.saveSettings(AppSettings(
        isArabic: isArabic,
        soundOn: soundOn,
        activeChildId: activeChild?.id,
        reciterId: reciterId,
      ));

  // --- charts state ---
  List<ChartTemplate> chartTemplates = const [];
  ChildCharts? charts;
  ChildCharts? editorCharts;
  DateTime chartWeek = weekStartOf(DateTime.now());
  DateTime chartDay = DateTime.now();
  String? currentChartId;
  String? editorChildId;
  String? _pendingDestination;
  Timer? _itemTimer;
  ChildProgress? progress;
  SectionDef? currentSection;
  LevelDef? currentLevel;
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
    await _loadChartTemplates();
    await quran.load(settings.reciterId);
    final activeId = settings.activeChildId;
    activeChild = activeId == null ? null : childById(activeId);
    await _restoreLocation();
    notifyListeners();
  }

  Future<void> _loadChartTemplates() async {
    final stored = await db.loadChartTemplates();
    if (stored != null) {
      chartTemplates = stored;
      return;
    }
    chartTemplates = [
      for (final seed in kChartSeeds)
        ChartTemplate(
          id: seed.id,
          title: seed.title,
          kind: seed.kind,
          items: [
            for (var i = 0; i < seed.items.length; i++)
              ChartItem(id: '${seed.id}_$i', text: seed.items[i]),
          ],
        ),
    ];
    await db.saveChartTemplates(chartTemplates);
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
    charts = await db.loadChildCharts(child.id) ??
        ChildCharts.empty(child.id, kDefaultAssignedCharts);
    final section = sectionById(progress?.lastSection);
    if (progress?.lastScreen == 'section' && section != null) {
      currentSection = section;
      screen = AppScreen.section;
      return;
    }
    if (progress?.lastScreen == 'charts') {
      screen = AppScreen.charts;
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
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: child.id, reciterId: reciterId),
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

  /// Inside a level the stages are sequential, exactly as a section's stations
  /// used to be.
  bool isStageUnlocked(LevelDef level, int index) =>
      index == 0 || isCompleted(level.stations[index - 1].id);

  int levelDoneCount(LevelDef level) =>
      level.stations.where((s) => isCompleted(s.id)).length;

  double levelRatio(LevelDef level) =>
      level.stations.isEmpty ? 1 : levelDoneCount(level) / level.stations.length;

  /// A level opens at 80% of the one before it. The first level is always open.
  bool isLevelUnlocked(SectionDef section, LevelDef level) {
    final i = section.levels.indexOf(level);
    if (i <= 0) return true;
    return levelRatio(section.levels[i - 1]) >= kLevelGate - 0.0001;
  }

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
    final section = currentSection;
    currentLevel = section == null ? null : levelOfStation(section, station.id);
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

  StationDef? nextStageInLevel(LevelDef level, StationDef station) {
    final index = level.stations.indexWhere((s) => s.id == station.id);
    if (index < 0 || index + 1 >= level.stations.length) return null;
    return level.stations[index + 1];
  }

  /// The level after this one, when finishing this stage has just opened it.
  LevelDef? nextLevelAfter(SectionDef section, LevelDef level) {
    final i = section.levels.indexOf(level);
    if (i < 0 || i + 1 >= section.levels.length) return null;
    final next = section.levels[i + 1];
    return isLevelUnlocked(section, next) ? next : null;
  }

  // --- children -----------------------------------------------------------
  Future<void> openChild(Child child) async {
    activeChild = child;
    progress = await db.loadProgress(child.id);
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: child.id, reciterId: reciterId),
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
      await db.saveSettings(AppSettings(isArabic: isArabic, soundOn: soundOn, reciterId: reciterId));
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
      _enterAfterAuth();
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
      _enterAfterAuth();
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

  void _enterAfterAuth() {
    final destination = _pendingDestination;
    _pendingDestination = null;
    if (destination == 'editor') {
      editorChildId ??= activeChild?.id;
      _loadEditorCharts();
      screen = AppScreen.chartEditor;
    } else {
      screen = AppScreen.users;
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

  // --- charts -------------------------------------------------------------
  ChartTemplate? chartById(String? id) {
    for (final t in chartTemplates) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<ChartTemplate> get assignedCharts {
    final ids = charts?.assigned ?? kDefaultAssignedCharts;
    return [
      for (final t in chartTemplates)
        if (ids.contains(t.id)) t,
    ];
  }

  int ticksForDay(ChartTemplate template, DateTime day) =>
      charts?.countForDay(template, day) ?? 0;

  int weekTicksFor(ChartTemplate template) {
    var n = 0;
    for (final day in daysOfWeek(chartWeek)) {
      n += ticksForDay(template, day);
    }
    return n;
  }

  int get weekTicksTotal => assignedCharts.fold(0, (sum, t) => sum + weekTicksFor(t));

  int get weekMaxTotal => assignedCharts.fold(0, (sum, t) => sum + t.items.length * 7);

  int get todayTicked => assignedCharts.fold(0, (sum, t) => sum + ticksForDay(t, DateTime.now()));

  int get todayMax => assignedCharts.fold(0, (sum, t) => sum + t.items.length);

  int get chartsCompleteToday => assignedCharts
      .where((t) => t.items.isNotEmpty && ticksForDay(t, DateTime.now()) == t.items.length)
      .length;

  bool _tickedOn(DateTime day) => assignedCharts.any((t) => ticksForDay(t, day) > 0);

  /// Consecutive days with at least one tick, ending today (or yesterday while
  /// today is still empty, so a streak is not lost before the day starts).
  int get streakDays {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!_tickedOn(day)) day = day.subtract(const Duration(days: 1));
    var count = 0;
    while (count < 400 && _tickedOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  Future<void> openCharts() async {
    screen = AppScreen.charts;
    chartWeek = weekStartOf(DateTime.now());
    chartDay = DateTime.now();
    notifyListeners();
    await _saveLocation('charts');
  }

  Future<void> openChart(String templateId) async {
    currentChartId = templateId;
    chartWeek = weekStartOf(DateTime.now());
    chartDay = DateTime.now();
    screen = AppScreen.chart;
    notifyListeners();
    await _saveLocation('charts');
  }

  void backFromChart() {
    currentChartId = null;
    screen = AppScreen.charts;
    notifyListeners();
  }

  void shiftWeek(int weeks) {
    chartWeek = chartWeek.add(Duration(days: 7 * weeks));
    notifyListeners();
  }

  void setChartDay(DateTime day) {
    chartDay = day;
    notifyListeners();
  }

  Future<void> toggleTick(String templateId, String itemId, DateTime day) async {
    final child = activeChild;
    if (child == null) return;
    final base = charts ?? ChildCharts.empty(child.id, kDefaultAssignedCharts);
    final next = base.withTick(templateId, itemId, day, !base.isTicked(templateId, itemId, day));
    charts = next;
    notifyListeners();
    await db.saveChildCharts(next);
  }

  // --- chart editing (guardian only) --------------------------------------
  void openChartEditor() {
    if (guardian != null && guardianUnlocked) {
      editorChildId ??= activeChild?.id;
      _loadEditorCharts();
      screen = AppScreen.chartEditor;
      notifyListeners();
      return;
    }
    _pendingDestination = 'editor';
    authError = null;
    authBusy = false;
    signUpMode = false;
    screen = AppScreen.guardianSignIn;
    notifyListeners();
  }

  void backFromEditor() {
    editorChildId = null;
    editorCharts = null;
    screen = AppScreen.charts;
    notifyListeners();
  }

  void setEditorChild(String? childId) {
    editorChildId = childId;
    _loadEditorCharts();
    notifyListeners();
  }

  Future<void> _loadEditorCharts() async {
    final id = editorChildId;
    if (id == null) {
      editorCharts = null;
      return;
    }
    if (activeChild?.id == id && charts != null) {
      editorCharts = charts;
      return;
    }
    editorCharts = await db.loadChildCharts(id) ?? ChildCharts.empty(id, kDefaultAssignedCharts);
  }

  Future<void> _saveTemplates() => db.saveChartTemplates(chartTemplates);

  Future<void> renameTemplate(String templateId, String title) async {
    chartTemplates = [
      for (final t in chartTemplates) t.id == templateId ? t.copyWith(title: title) : t,
    ];
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> addChartItem(String templateId) async {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    chartTemplates = [
      for (final t in chartTemplates)
        t.id == templateId
            ? t.copyWith(items: [...t.items, ChartItem(id: '${templateId}_$stamp', text: '')])
            : t,
    ];
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> setChartItemText(String templateId, String itemId, String text) async {
    chartTemplates = [
      for (final t in chartTemplates)
        t.id == templateId
            ? t.copyWith(items: [
                for (final i in t.items) i.id == itemId ? i.copyWith(text: text) : i,
              ])
            : t,
    ];
    notifyListeners();
    _itemTimer?.cancel();
    _itemTimer = Timer(const Duration(milliseconds: 400), _saveTemplates);
  }

  Future<void> removeChartItem(String templateId, String itemId) async {
    chartTemplates = [
      for (final t in chartTemplates)
        t.id == templateId
            ? t.copyWith(items: [for (final i in t.items) if (i.id != itemId) i])
            : t,
    ];
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> moveChartItem(String templateId, int index, int delta) async {
    final updated = <ChartTemplate>[];
    for (final t in chartTemplates) {
      if (t.id != templateId) {
        updated.add(t);
        continue;
      }
      final items = [...t.items];
      final target = index + delta;
      if (target < 0 || target >= items.length) {
        updated.add(t);
        continue;
      }
      final moved = items.removeAt(index);
      items.insert(target, moved);
      updated.add(t.copyWith(items: items));
    }
    chartTemplates = updated;
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> addChartTemplate() async {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final template = ChartTemplate(
      id: 'chart_$stamp',
      title: l10n.t('newChartTitle'),
      kind: ChartKind.weekly,
      builtIn: false,
      items: [ChartItem(id: 'chart_${stamp}_0', text: '')],
    );
    chartTemplates = [...chartTemplates, template];
    final child = editorChildId;
    if (child != null) {
      final base = editorCharts ?? ChildCharts.empty(child, kDefaultAssignedCharts);
      final next = base.withAssigned([...base.assigned, template.id]);
      editorCharts = next;
      if (activeChild?.id == child) charts = next;
      await db.saveChildCharts(next);
    }
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> deleteChartTemplate(String templateId) async {
    chartTemplates = [for (final t in chartTemplates) if (t.id != templateId) t];
    final child = editorChildId;
    if (child != null) {
      final base = editorCharts ?? ChildCharts.empty(child, kDefaultAssignedCharts);
      final next = base.withAssigned([for (final id in base.assigned) if (id != templateId) id]);
      editorCharts = next;
      if (activeChild?.id == child) charts = next;
      await db.saveChildCharts(next);
    }
    notifyListeners();
    await _saveTemplates();
  }

  Future<void> toggleAssignment(String templateId) async {
    final child = editorChildId;
    if (child == null) return;
    final base = editorCharts ?? ChildCharts.empty(child, kDefaultAssignedCharts);
    final assigned = [...base.assigned];
    if (assigned.contains(templateId)) {
      assigned.remove(templateId);
    } else {
      assigned.add(templateId);
    }
    final next = base.withAssigned(assigned);
    editorCharts = next;
    if (activeChild?.id == child) charts = next;
    notifyListeners();
    await db.saveChildCharts(next);
  }

  // --- settings -----------------------------------------------------------
  Future<void> setLanguage(bool arabic) async {
    if (isArabic == arabic) return;
    isArabic = arabic;
    notifyListeners();
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: activeChild?.id, reciterId: reciterId),
    );
  }

  Future<void> toggleSound() async {
    soundOn = !soundOn;
    if (!soundOn) await speech.stop();
    notifyListeners();
    await db.saveSettings(
      AppSettings(isArabic: isArabic, soundOn: soundOn, activeChildId: activeChild?.id, reciterId: reciterId),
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
    _itemTimer?.cancel();
    super.dispose();
  }
}
