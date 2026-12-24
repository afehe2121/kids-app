import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';

import 'chart_models.dart';
import 'models.dart';

/// Progress lives in the browser's IndexedDB, one store per concern.
/// Every write is small and immediate, so a step is never lost.
class AppDatabase {
  Database? _db;

  final _children = stringMapStoreFactory.store('children');
  final _progress = stringMapStoreFactory.store('progress');
  final _settings = stringMapStoreFactory.store('settings');
  final _guardians = stringMapStoreFactory.store('guardians');
  final _auth = stringMapStoreFactory.store('auth');
  final _charts = stringMapStoreFactory.store('charts');

  Database get db {
    final d = _db;
    if (d == null) throw StateError('database not open');
    return d;
  }

  Future<void> open() async {
    _db ??= await databaseFactoryWeb.openDatabase('rihla.db');
  }

  // --- children -----------------------------------------------------------
  Future<List<Child>> loadChildren() async {
    final rows = await _children.find(db, finder: Finder(sortOrders: [SortOrder('createdAt')]));
    return rows.map((r) => Child.fromMap(r.key, r.value)).toList();
  }

  Future<void> saveChild(Child child) => _children.record(child.id).put(db, child.toMap());

  Future<void> deleteChild(String id) async {
    await _children.record(id).delete(db);
    await _progress.record(id).delete(db);
    await _charts.record('child:$id').delete(db);
  }

  // --- progress -----------------------------------------------------------
  Future<ChildProgress?> loadProgress(String childId) async {
    final m = await _progress.record(childId).get(db);
    return m == null ? null : ChildProgress.fromMap(childId, m);
  }

  Future<void> saveProgress(ChildProgress progress) =>
      _progress.record(progress.childId).put(db, progress.toMap());

  Future<void> deleteProgress(String childId) => _progress.record(childId).delete(db);

  // --- settings -----------------------------------------------------------
  Future<AppSettings> loadSettings() async =>
      AppSettings.fromMap(await _settings.record('app').get(db));

  Future<void> saveSettings(AppSettings settings) =>
      _settings.record('app').put(db, settings.toMap());

  // --- charts -------------------------------------------------------------
  Future<List<ChartTemplate>?> loadChartTemplates() async {
    final row = await _charts.record('templates').get(db);
    if (row == null) return null;
    return [
      for (final raw in ((row['list'] as List?) ?? const []))
        ChartTemplate.fromMap((raw as Map?) ?? const {}),
    ];
  }

  Future<void> saveChartTemplates(List<ChartTemplate> templates) => _charts
      .record('templates')
      .put(db, {'list': [for (final t in templates) t.toMap()]});

  Future<ChildCharts?> loadChildCharts(String childId) async {
    final row = await _charts.record('child:$childId').get(db);
    return row == null ? null : ChildCharts.fromMap(childId, row);
  }

  Future<void> saveChildCharts(ChildCharts charts) =>
      _charts.record('child:${charts.childId}').put(db, charts.toMap());

  // --- guardians ----------------------------------------------------------
  /// Guardian accounts stay out of the progress export on purpose: that file is
  /// a child's progress, not a copy of the grown-up's account.
  Future<List<Map<String, Object?>>> loadGuardians() async {
    final rows = await _guardians.find(db, finder: Finder(sortOrders: [SortOrder('createdAt')]));
    return [
      for (final r in rows) {'email': r.key, ...r.value},
    ];
  }

  Future<void> saveGuardian(Map<String, Object?> account) async {
    final email = account['email']?.toString();
    if (email == null) return;
    final map = Map<String, Object?>.from(account)..remove('email');
    await _guardians.record(email).put(db, map);
  }

  Future<String?> loadGuardianSession() async {
    final row = await _auth.record('session').get(db);
    return row?['email']?.toString();
  }

  Future<void> saveGuardianSession(String? email) async {
    if (email == null) {
      await _auth.record('session').delete(db);
      return;
    }
    await _auth.record('session').put(db, {'email': email});
  }

  // --- backup -------------------------------------------------------------
  Future<Map<String, Object?>> exportAll() async {
    final kids = await _children.find(db);
    final progs = await _progress.find(db);
    final charts = await _charts.find(db);
    final settings = await loadSettings();
    return {
      'app': 'rihla',
      'schema': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': settings.toMap(),
      'children': [
        for (final r in kids) {'id': r.key, ...r.value},
      ],
      'progress': [
        for (final r in progs) {'id': r.key, ...r.value},
      ],
      'charts': [
        for (final r in charts) {'id': r.key, ...r.value},
      ],
    };
  }

  /// Replaces everything with the contents of an exported file.
  Future<void> importAll(Map<String, Object?> data) async {
    final kids = (data['children'] as List?) ?? const [];
    final progs = (data['progress'] as List?) ?? const [];
    final charts = (data['charts'] as List?) ?? const [];
    final settings = data['settings'] as Map?;

    await _children.delete(db);
    await _progress.delete(db);
    await _charts.delete(db);

    for (final item in kids) {
      final map = Map<String, Object?>.from(item as Map);
      final id = map.remove('id')?.toString();
      if (id == null) continue;
      await _children.record(id).put(db, map);
    }
    for (final item in charts) {
      final map = Map<String, Object?>.from(item as Map);
      final id = map.remove('id')?.toString();
      if (id == null) continue;
      await _charts.record(id).put(db, map);
    }
    for (final item in progs) {
      final map = Map<String, Object?>.from(item as Map);
      final id = map.remove('id')?.toString();
      if (id == null) continue;
      await _progress.record(id).put(db, map);
    }
    if (settings != null) {
      await _settings.record('app').put(db, Map<String, Object?>.from(settings));
    }
  }
}
