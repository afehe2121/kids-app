# رحلة · Rihla

A playful, offline-first learning journey for kids (5–12), built with Flutter Web.
Arabic RTL by default with an English switch. No ads, no chat, no purchases, no data collection.

## Stage 1 (this build)

- Child profiles: name, age band, avatar (picture animals for a five-year-old, numbers for older children).
- Autosave after every step, stored in IndexedDB.
- Resume exactly where the child left off, including a half-finished profile.
- Home screen with the journey map and its station entry points.
- Settings: language switch, spoken instructions on/off, export and import of progress.
- Installable PWA: manifest, service worker, offline after first load.

Later stages add the sections themselves (block programming, game engine, Lua, Arabic,
English, Quran, drawing). The Quran section waits on the recitation licensing decision.

## Run and build

```bash
flutter pub get
flutter run -d chrome
flutter build web --release --base-href /kids-app/
```

## Deploy

Pushing to `main` builds and deploys to GitHub Pages via
`.github/workflows/deploy.yml`. Live at https://afehe2121.github.io/kids-app/

## Structure

```
lib/
  app/        controller, scope, root app widget
  core/       theme, strings (ar/en)
  data/       models, IndexedDB (sembast) storage, backup, web file IO
  services/   speech (spoken instructions)
  ui/         screens and widgets
```
