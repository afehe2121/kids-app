import 'package:flutter/foundation.dart';

import '../content/quran.dart';
import 'quran_audio.dart';

const String kDefaultReciterId = 'alafasy';

/// Listening state for the Quran section.
///
/// One surah at a time, one ayah at a time. Play, pause, next, repeat the
/// current ayah, or let it run through the surah. Downloaded surahs play from
/// the device, the rest stream once and can be downloaded for later.
class QuranPlayer extends ChangeNotifier {
  QuranPlayer({this.onReciterChanged}) {
    _audio.onEnded = _handleEnded;
  }

  /// Called after the reciter changes so the choice survives a restart.
  final Future<void> Function()? onReciterChanged;

  final QuranAudio _audio = QuranAudio();

  List<Surah> surahs = const [];
  List<Reciter> reciters = const [];
  String reciterId = kDefaultReciterId;

  Surah? surah;
  List<String> ayahs = const [];
  int index = 0;

  bool playing = false;
  bool loading = false;
  bool repeatAyah = false;
  bool continuous = true;
  bool downloadFailed = false;

  /// Surah number -> 0..1 while downloading.
  final Map<int, double> downloadProgress = {};
  final Set<int> saved = {};

  final Map<String, String> _objectUrls = {};
  bool _cancelDownload = false;

  Reciter get reciter => reciters.isEmpty
      ? kFallbackReciter
      : reciters.firstWhere((r) => r.id == reciterId,
          orElse: () => reciters.first);

  bool get hasSurah => surah != null && ayahs.isNotEmpty;
  bool get isSaved => surah != null && saved.contains(surah!.number);
  bool get isDownloading =>
      surah != null && downloadProgress.containsKey(surah!.number);
  double? get progressOf => surah == null ? null : downloadProgress[surah!.number];
  int get ayahNumber => index + 1;

  Future<void> load(String storedReciterId) async {
    surahs = await QuranContent.surahs();
    reciters = await QuranContent.reciters();
    if (reciters.any((r) => r.id == storedReciterId)) {
      reciterId = storedReciterId;
    }
    notifyListeners();
  }

  /// Which surahs of the current reciter are already on the device.
  Future<void> refreshDownloads() async {
    if (surahs.isEmpty) return;
    final found = <int>{};
    for (final s in surahs) {
      if (await QuranCache.hasSurah(reciter.id, s.number)) found.add(s.number);
    }
    saved
      ..clear()
      ..addAll(found);
    notifyListeners();
  }

  Future<void> setReciter(String id) async {
    if (id == reciterId) return;
    stop();
    reciterId = id;
    saved.clear();
    notifyListeners();
    await refreshDownloads();
    await onReciterChanged?.call();
  }

  Future<void> openSurah(Surah s) async {
    stop();
    surah = s;
    index = 0;
    loading = true;
    downloadFailed = false;
    notifyListeners();
    ayahs = await QuranContent.ayahsOf(s.number);
    loading = false;
    notifyListeners();
  }

  Future<void> playPause() async {
    if (playing) {
      stop();
      return;
    }
    await _playCurrent();
  }

  Future<void> _playCurrent() async {
    if (!hasSurah) return;
    final url = reciter.urlFor(surah!.number, ayahNumber);
    final local = _objectUrls[url] ?? await QuranCache.localUrl(url);
    if (local != null) _objectUrls[url] = local;
    playing = true;
    notifyListeners();
    final started = await _audio.play(local ?? url);
    if (!started) {
      playing = false;
      notifyListeners();
    }
  }

  Future<void> _handleEnded() async {
    if (repeatAyah) {
      await _playCurrent();
      return;
    }
    if (continuous && index < ayahs.length - 1) {
      index++;
      notifyListeners();
      await _playCurrent();
      return;
    }
    playing = false;
    notifyListeners();
  }

  Future<void> next() async {
    if (index >= ayahs.length - 1) return;
    index++;
    notifyListeners();
    if (playing) await _playCurrent();
  }

  Future<void> previous() async {
    if (index <= 0) return;
    index--;
    notifyListeners();
    if (playing) await _playCurrent();
  }

  Future<void> selectAyah(int i) async {
    if (i < 0 || i >= ayahs.length) return;
    index = i;
    notifyListeners();
    await _playCurrent();
  }

  void toggleRepeat() {
    repeatAyah = !repeatAyah;
    notifyListeners();
  }

  void toggleContinuous() {
    continuous = !continuous;
    notifyListeners();
  }

  void stop() {
    _audio.pause();
    if (playing) {
      playing = false;
      notifyListeners();
    }
  }

  Future<void> download(Surah s) async {
    if (downloadProgress.containsKey(s.number)) return;
    _cancelDownload = false;
    downloadFailed = false;
    downloadProgress[s.number] = 0;
    notifyListeners();

    final r = reciter;
    var done = 0;
    var failed = 0;
    for (var i = 1; i <= s.ayat; i++) {
      if (_cancelDownload) break;
      final ok = await QuranCache.store(r.urlFor(s.number, i));
      if (ok) {
        done++;
      } else {
        failed++;
      }
      downloadProgress[s.number] = i / s.ayat;
      notifyListeners();
    }

    if (failed == 0 && done == s.ayat) {
      await QuranCache.markSurah(r.id, s.number);
      saved.add(s.number);
    } else {
      downloadFailed = true;
    }
    downloadProgress.remove(s.number);
    notifyListeners();
  }

  void cancelDownload() {
    _cancelDownload = true;
  }

  Future<void> removeDownload(Surah s) async {
    await QuranCache.removeSurah(
      reciter.id,
      s.number,
      s.ayat,
      (ayah) => reciter.urlFor(s.number, ayah),
    );
    saved.remove(s.number);
    for (final url in _objectUrls.values) {
      QuranCache.revoke(url);
    }
    _objectUrls.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _audio.dispose();
    for (final url in _objectUrls.values) {
      QuranCache.revoke(url);
    }
    _objectUrls.clear();
    super.dispose();
  }
}
