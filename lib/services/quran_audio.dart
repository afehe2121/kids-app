import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Name of the browser cache that holds downloaded ayah audio. One bucket for
/// the whole app; entries are per ayah mp3 plus one small marker per surah.
const String kQuranCacheName = 'rihla-quran-audio-v1';

/// Plays ayah audio and keeps downloaded ayahs on the device.
///
/// The audio is fetched once and stored in the browser's Cache Storage, so a
/// downloaded surah plays with no connection. Playback uses an <audio> element
/// pointed at either a blob URL (downloaded) or the remote mp3 (not yet
/// downloaded).
class QuranAudio {
  QuranAudio() {
    _element = web.HTMLAudioElement()..preload = 'auto';
    // Attached but invisible: a detached element plays fine in most browsers,
    // an attached one behaves the same everywhere.
    _element.style.display = 'none';
    web.document.body?.appendChild(_element);
    _element.addEventListener('ended', ((web.Event _) => onEnded?.call()).toJS);
  }

  late final web.HTMLAudioElement _element;
  void Function()? onEnded;
  String? _currentSrc;

  Future<bool> play(String src) async {
    try {
      if (_currentSrc != src) {
        _element.src = src;
        _currentSrc = src;
      }
      await _element.play().toDart;
      return true;
    } catch (_) {
      return false;
    }
  }

  void pause() {
    try {
      _element.pause();
    } catch (_) {}
  }

  void dispose() {
    pause();
    _currentSrc = null;
    onEnded = null;
  }
}

/// Download cache for ayah audio.
class QuranCache {
  QuranCache._();

  static Future<web.Cache> _open() =>
      web.window.caches.open(kQuranCacheName).toDart;

  /// A tiny key that says "this surah is fully downloaded for this reciter".
  /// Checking one key is far cheaper than checking 286 ayahs.
  static String markerFor(String reciterId, int surah) =>
      'https://rihla.local/quran/$reciterId/$surah';

  static Future<bool> hasSurah(String reciterId, int surah) async {
    final cache = await _open();
    final hit = await cache.match(markerFor(reciterId, surah).toJS).toDart;
    return hit != null;
  }

  static Future<void> markSurah(String reciterId, int surah) async {
    final cache = await _open();
    await cache
        .put(markerFor(reciterId, surah).toJS, web.Response('1'.toJS))
        .toDart;
  }

  static Future<bool> has(String url) async {
    final cache = await _open();
    final hit = await cache.match(url.toJS).toDart;
    return hit != null;
  }

  /// Downloads one ayah unless it is already stored. Returns false on failure.
  static Future<bool> store(String url) async {
    try {
      final cache = await _open();
      final hit = await cache.match(url.toJS).toDart;
      if (hit != null) return true;
      final response = await web.window.fetch(url.toJS).toDart;
      if (response.status >= 400) return false;
      await cache.put(url.toJS, response).toDart;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// A playable blob URL for a downloaded ayah, or null when it is not here.
  static Future<String?> localUrl(String url) async {
    try {
      final cache = await _open();
      final hit = await cache.match(url.toJS).toDart;
      if (hit == null) return null;
      final blob = await hit.blob().toDart;
      return web.URL.createObjectURL(blob);
    } catch (_) {
      return null;
    }
  }

  static Future<void> removeSurah(
      String reciterId, int surah, int ayat, String Function(int) urlFor) async {
    final cache = await _open();
    for (var i = 1; i <= ayat; i++) {
      await cache.delete(urlFor(i).toJS).toDart;
    }
    await cache.delete(markerFor(reciterId, surah).toJS).toDart;
  }

  static void revoke(String url) {
    try {
      web.URL.revokeObjectURL(url);
    } catch (_) {}
  }

  static bool get online {
    try {
      return web.window.navigator.onLine;
    } catch (_) {
      return true;
    }
  }
}
