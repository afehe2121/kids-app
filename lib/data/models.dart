import 'dart:math';

String newId() {
  final rnd = Random();
  return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${rnd.nextInt(1 << 20).toRadixString(36)}';
}

/// A child profile. Age is stored as a band representative:
/// 5 = five years old, 7 = six to eight, 10 = nine to twelve.
class Child {
  const Child({
    required this.id,
    required this.name,
    required this.ageYears,
    required this.avatarKind,
    required this.avatarValue,
    required this.colorIndex,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int ageYears;
  final String avatarKind; // 'picture' | 'number'
  final String avatarValue; // asset name or number
  final int colorIndex;
  final DateTime createdAt;

  static const List<String> pictureValues = [
    'cat', 'panda', 'bear', 'fox', 'bunny', 'frog',
    'owl', 'penguin', 'lion', 'koala', 'whale', 'unicorn',
  ];

  bool get usesPicture => avatarKind == 'picture';
  String? get assetPath => usesPicture ? 'assets/avatars/$avatarValue.png' : null;

  /// Pre-readers get picture avatars; older children get number badges.
  static String defaultKindFor(int ageYears) => ageYears <= 5 ? 'picture' : 'number';

  Map<String, Object?> toMap() => {
        'name': name,
        'ageYears': ageYears,
        'avatarKind': avatarKind,
        'avatarValue': avatarValue,
        'colorIndex': colorIndex,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Child.fromMap(String id, Map<String, Object?> m) => Child(
        id: id,
        name: (m['name'] as String?) ?? '',
        ageYears: (m['ageYears'] as num?)?.toInt() ?? 7,
        avatarKind: (m['avatarKind'] as String?) ?? 'picture',
        avatarValue: (m['avatarValue'] as String?) ?? 'cat',
        colorIndex: (m['colorIndex'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse((m['createdAt'] as String?) ?? '') ?? DateTime.now(),
      );

  Child copyWith({
    String? name,
    int? ageYears,
    String? avatarKind,
    String? avatarValue,
    int? colorIndex,
  }) =>
      Child(
        id: id,
        name: name ?? this.name,
        ageYears: ageYears ?? this.ageYears,
        avatarKind: avatarKind ?? this.avatarKind,
        avatarValue: avatarValue ?? this.avatarValue,
        colorIndex: colorIndex ?? this.colorIndex,
        createdAt: createdAt,
      );
}

/// How a child did on one station.
class StationRecord {
  const StationRecord({
    required this.completed,
    this.attempts = 0,
    this.stars = 0,
    this.completedAt,
  });

  final bool completed;
  final int attempts;
  final int stars;
  final DateTime? completedAt;

  StationRecord copyWith({bool? completed, int? attempts, int? stars, DateTime? completedAt}) =>
      StationRecord(
        completed: completed ?? this.completed,
        attempts: attempts ?? this.attempts,
        stars: stars ?? this.stars,
        completedAt: completedAt ?? this.completedAt,
      );

  Map<String, Object?> toMap() => {
        'completed': completed,
        'attempts': attempts,
        'stars': stars,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory StationRecord.fromMap(Map<Object?, Object?> m) => StationRecord(
        completed: (m['completed'] as bool?) ?? false,
        attempts: (m['attempts'] as num?)?.toInt() ?? 0,
        stars: (m['stars'] as num?)?.toInt() ?? 0,
        completedAt: DateTime.tryParse((m['completedAt'] as String?) ?? ''),
      );
}

/// Where the child stopped, so the app can put them back there on reopen.
class ChildProgress {
  const ChildProgress({
    required this.childId,
    required this.lastScreen,
    this.setupStep = 0,
    this.draftName = '',
    this.draftAge,
    this.draftAvatarKind = 'picture',
    this.draftAvatarValue = 'cat',
    this.lastStation,
    this.lastSection,
    this.stations = const {},
    this.updatedAt,
  });

  final String childId;
  final String lastScreen; // 'home' | 'setup'
  final int setupStep;
  final String draftName;
  final int? draftAge;
  final String draftAvatarKind;
  final String draftAvatarValue;
  final String? lastStation;
  final String? lastSection;
  final Map<String, StationRecord> stations;
  final DateTime? updatedAt;

  ChildProgress copyWith({
    String? lastScreen,
    int? setupStep,
    String? draftName,
    int? draftAge,
    String? draftAvatarKind,
    String? draftAvatarValue,
    String? lastStation,
    String? lastSection,
    Map<String, StationRecord>? stations,
    DateTime? updatedAt,
  }) =>
      ChildProgress(
        childId: childId,
        lastScreen: lastScreen ?? this.lastScreen,
        setupStep: setupStep ?? this.setupStep,
        draftName: draftName ?? this.draftName,
        draftAge: draftAge ?? this.draftAge,
        draftAvatarKind: draftAvatarKind ?? this.draftAvatarKind,
        draftAvatarValue: draftAvatarValue ?? this.draftAvatarValue,
        lastStation: lastStation ?? this.lastStation,
        lastSection: lastSection ?? this.lastSection,
        stations: stations ?? this.stations,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, Object?> toMap() => {
        'lastScreen': lastScreen,
        'setupStep': setupStep,
        'draftName': draftName,
        'draftAge': draftAge,
        'draftAvatarKind': draftAvatarKind,
        'draftAvatarValue': draftAvatarValue,
        'lastStation': lastStation,
        'lastSection': lastSection,
        'stations': {
          for (final entry in stations.entries) entry.key: entry.value.toMap(),
        },
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };

  factory ChildProgress.fromMap(String childId, Map<String, Object?> m) => ChildProgress(
        childId: childId,
        lastScreen: (m['lastScreen'] as String?) ?? 'home',
        setupStep: (m['setupStep'] as num?)?.toInt() ?? 0,
        draftName: (m['draftName'] as String?) ?? '',
        draftAge: (m['draftAge'] as num?)?.toInt(),
        draftAvatarKind: (m['draftAvatarKind'] as String?) ?? 'picture',
        draftAvatarValue: (m['draftAvatarValue'] as String?) ?? 'cat',
        lastStation: m['lastStation'] as String?,
        lastSection: m['lastSection'] as String?,
        stations: {
          for (final entry in ((m['stations'] as Map?) ?? const {}).entries)
            entry.key.toString(): StationRecord.fromMap((entry.value as Map?) ?? const {}),
        },
        updatedAt: DateTime.tryParse((m['updatedAt'] as String?) ?? ''),
      );
}

class AppSettings {
  const AppSettings({
    this.isArabic = true,
    this.soundOn = true,
    this.activeChildId,
    this.reciterId = 'alafasy',
  });

  final bool isArabic;
  final bool soundOn;
  final String? activeChildId;

  /// Who recites in the Quran section. Stored, not hard-coded, so the choice
  /// survives a restart and another reciter needs no rebuild.
  final String reciterId;

  AppSettings copyWith({
    bool? isArabic,
    bool? soundOn,
    String? activeChildId,
    String? reciterId,
  }) =>
      AppSettings(
        isArabic: isArabic ?? this.isArabic,
        soundOn: soundOn ?? this.soundOn,
        activeChildId: activeChildId ?? this.activeChildId,
        reciterId: reciterId ?? this.reciterId,
      );

  Map<String, Object?> toMap() => {
        'isArabic': isArabic,
        'soundOn': soundOn,
        'activeChildId': activeChildId,
        'reciterId': reciterId,
      };

  factory AppSettings.fromMap(Map<String, Object?>? m) {
    if (m == null) return const AppSettings();
    return AppSettings(
      isArabic: (m['isArabic'] as bool?) ?? true,
      soundOn: (m['soundOn'] as bool?) ?? true,
      activeChildId: m['activeChildId'] as String?,
      reciterId: (m['reciterId'] as String?) ?? 'alafasy',
    );
  }
}
