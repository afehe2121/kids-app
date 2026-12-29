#!/usr/bin/env python3
"""Rewrite the service worker's PRECACHE list from the real build output.

Run after `flutter build web`. Flutter copies web/sw.js into build/web, then
this script fills in every file the app needs to open with no connection: the
shell, the engine, the local canvaskit files (the build must use
--no-web-resources-cdn), the bundled Quran text, fonts and avatars.

It deliberately leaves out source maps, symbol files and the engine variants
this app never asks for, so a phone does not download 40 MB of extras.
"""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'build', 'web')
SW = os.path.join(ROOT, 'sw.js')

SKIP_SUFFIX = ('.map', '.symbols')
SKIP_PREFIX = (
    # The build's loader asks for canvaskit/chromium/* in Chrome; the plain
    # canvaskit and skwasm builds are never fetched, so they stay out of the
    # offline cache.
    'canvaskit/canvaskit.',
    'canvaskit/skwasm.',
    'canvaskit/skwasm_heavy',
    'canvaskit/wimp',
    'canvaskit/webparagraph',
    'flutter_service_worker.js',
    'sw.js',
    'flutter.js.map',
)
TOP = {
    'index.html',
    'manifest.json',
    'version.json',
    'flutter_bootstrap.js',
    'flutter.js',
    'main.dart.js',
    'favicon.png',
}


def collect():
    files = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        rel_dir = os.path.relpath(dirpath, ROOT)
        for name in filenames:
            rel = name if rel_dir == '.' else os.path.join(rel_dir, name)
            rel = rel.replace(os.sep, '/')
            if rel.endswith(SKIP_SUFFIX):
                continue
            if any(rel.startswith(p) for p in SKIP_PREFIX):
                continue
            if rel.startswith('canvaskit/') and not rel.endswith(('.js', '.wasm')):
                continue
            if rel_dir == '.' and rel not in TOP:
                continue
            files.append(rel)
    return sorted(files)


def main():
    if not os.path.isfile(SW):
        print('sw.js missing at', SW)
        return 1
    files = collect()
    body = '\n'.join("  '%s'," % f for f in files)
    source = open(SW, encoding='utf-8').read()
    new_list = 'const PRECACHE = [\n%s\n];' % body
    source = re.sub(r'const PRECACHE = \[[^\]]*\];', new_list, source, count=1)
    open(SW, 'w', encoding='utf-8').write(source)
    total = sum(os.path.getsize(os.path.join(ROOT, f)) for f in files)
    print('precached %d files, %.1f MB' % (len(files), total / 1048576.0))
    return 0


if __name__ == '__main__':
    sys.exit(main())
