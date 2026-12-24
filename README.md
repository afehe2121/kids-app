# رحلة · Rihla

A playful, offline-first learning journey for kids (5–12), built with Flutter Web.
Arabic RTL by default with an English switch. No ads, no chat, no purchases, no data collection.

## What is built

**Stage 1 — profiles and persistence**
- Child profiles: name, age band, avatar (picture animals for a five-year-old, numbers for older children).
- Autosave after every step, stored in IndexedDB.
- Resume exactly where the child left off, including a half-finished profile.
- Settings: language switch, spoken instructions on/off, export and import of progress.
- Installable PWA: manifest, service worker, offline after first load.

**Stage 2 — sections and stations**
- Six sections on the home screen, each with its own progress: programming, game engine,
  Lua, Arabic, English, drawing. Sections are all open from the start.
- Inside a section the stations are sequential: the first is open, each later one stays locked
  until the station before it is completed.
- Programming section is playable: four arrow-programming stations
  (first step, turn, around the obstacle, the long way). The child places arrows, runs the
  program, and the robot walks to the star.
- Completion rule: the run must end on the star. A bump ends the run and clears the board.
- Stars: 3 for a first-try success, 2 for a second run, 1 for any later run. Best kept.
- Completed stations can be replayed at any time; replay never lowers the star count.
- Locked stations show a padlock badge; tapping one names the station to finish first.

The other five sections list their stations as coming soon. The Quran section waits on the
recitation licensing decision.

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
