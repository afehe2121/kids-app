import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One surah of the Quran, as listed in assets/quran/surahs.json.
class Surah {
  const Surah({
    required this.number,
    required this.ar,
    required this.en,
    required this.ayat,
    required this.place,
  });

  final int number;
  final String ar;
  final String en;
  final int ayat;
  final String place; // مكية / مدنية

  factory Surah.fromMap(Map<String, Object?> m) => Surah(
        number: (m['n'] as num?)?.toInt() ?? 0,
        ar: (m['ar'] as String?) ?? '',
        en: (m['en'] as String?) ?? '',
        ayat: (m['ayat'] as num?)?.toInt() ?? 0,
        place: (m['place'] as String?) ?? '',
      );
}

/// A reciter. The audio directory is data, not code: changing the default, or
/// adding a reciter later, is a one-line edit to assets/quran/reciters.json
/// and needs no rebuild of the player.
class Reciter {
  const Reciter({
    required this.id,
    required this.ar,
    required this.en,
    required this.dir,
  });

  final String id;
  final String ar;
  final String en;

  /// Folder on everyayah.com holding one mp3 per ayah.
  final String dir;

  String urlFor(int surah, int ayah) =>
      'https://everyayah.com/data/$dir/${_pad(surah)}${_pad(ayah)}.mp3';

  static String _pad(int v) => v.toString().padLeft(3, '0');

  factory Reciter.fromMap(Map<String, Object?> m) => Reciter(
        id: (m['id'] as String?) ?? '',
        ar: (m['ar'] as String?) ?? '',
        en: (m['en'] as String?) ?? '',
        dir: (m['dir'] as String?) ?? '',
      );
}

const Reciter kFallbackReciter = Reciter(
  id: 'alafasy',
  ar: 'مشاري العفاسي',
  en: 'Mishary Alafasy',
  dir: 'Alafasy_128kbps',
);

/// Reads the bundled Quran data. Everything the child sees is on the device,
/// so the text never needs a connection.
class QuranContent {
  static List<Surah>? _surahs;
  static List<Reciter>? _reciters;
  static final Map<int, List<String>> _ayahs = {};

  static Future<List<Surah>> surahs() async {
    final cached = _surahs;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/quran/surahs.json');
    final list = [
      for (final item in (jsonDecode(raw) as List))
        Surah.fromMap(Map<String, Object?>.from(item as Map)),
    ];
    _surahs = list;
    return list;
  }

  static Future<List<Reciter>> reciters() async {
    final cached = _reciters;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/quran/reciters.json');
    final list = [
      for (final item in (jsonDecode(raw) as List))
        Reciter.fromMap(Map<String, Object?>.from(item as Map)),
    ];
    _reciters = list;
    return list;
  }

  static Future<List<String>> ayahsOf(int surah) async {
    final cached = _ayahs[surah];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/quran/text/$surah.json');
    final map = jsonDecode(raw) as Map<String, Object?>;
    final list = [for (final a in (map['a'] as List)) a.toString()];
    _ayahs[surah] = list;
    return list;
  }

  /// The basmala opens every surah but Al-Fatiha (where it is ayah one) and
  /// At-Tawbah (which has none).
  static bool showsBasmala(int surah) => surah != 1 && surah != 9;

  static const String basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
}
