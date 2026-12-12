# Mutqin

**Recite • Revise • Reflect** — a premium Qur'an companion built with Flutter.

Mutqin pairs an authentic 15-line Madinah Mushaf with a teacher-style revision
engine, a guided memorization workflow, and an Apple-Music-grade audio library.
The design language is glacier blue on near-white, deep navy type, generous
radii and whisper-soft shadows — inspired by Apple Fitness, Arc, Linear and
Tarteel, with zero religious clip-art.

---

## Quick start

```bash
flutter pub get
flutter run
```

The app runs **fully offline out of the box** using the bundled mock corpus, so
you can explore every screen with no credentials and no network.

---

## What's implemented

| Area | Status |
|---|---|
| Home (streak, continue reading, stats, goals, achievements, share card, quick modes) | ✅ |
| Bottom navigation (Home · Mushaf · Progress · Settings) | ✅ |
| Mushaf (page view, zoom, bookmark, highlight, notes, juz/surah/page nav) | ✅ |
| Revision Mode (range → reciter → random ayah → hidden page → reveal → feedback → summary) | ✅ |
| Teacher Mode (Listen → Look → Hidden → Record → Compare → Review, configurable reps) | ✅ |
| Listen & Recite (audio, recording, hidden ayah, comparison sheet) | ✅ |
| Qur'an Play (library, reciter profiles, playlists, recent, mini + expanded player) | ✅ |
| Study & Tafseer (library, translations, scholars, videos, references, bookmarks) | ✅ |
| Progress (khatmah ring, weekly chart, lifetime stats, session history) | ✅ |
| Settings (light/dark/system, content, audio, sync, reset) | ✅ |
| Guest-first accounts + optional Supabase sync | ✅ |
| Dark mode | ✅ |

---

## Architecture

```
lib/
├── main.dart                  # bootstrap + providers
├── app.dart                   # MaterialApp, theme mode, onboarding gate
├── core/
│   ├── config/app_config.dart # feature flags + API endpoints
│   ├── theme/                 # colors, Palette ThemeExtension, typography, spacing
│   └── widgets/               # component system (logo, cards, buttons, rings, waveform)
├── data/
│   ├── models/models.dart     # Surah, Ayah, MushafPage, Goal, NoteItem, …
│   ├── mock/mock_quran.dart   # offline Uthmani corpus + reciters
│   ├── repositories/          # QuranRepository (mock + live, with fallback)
│   └── services/              # Quran Foundation, QAF.AI, Supabase, audio engine
├── state/
│   ├── app_state.dart         # identity, theme, stats, goals, notes, playlists
│   ├── mushaf_state.dart      # page, zoom, selection, page cache
│   └── player_controller.dart # queue, playback, favourites
└── features/
    ├── onboarding/  shell/  home/  mushaf/  revision/
    ├── listen/  teacher/  quran_play/  study/  progress/  settings/  notes/
```

**State** is `provider` + `ChangeNotifier`. **Persistence** is
`shared_preferences` (JSON snapshots) — guest data never leaves the device
unless the user signs in.

---

## The Mushaf

`features/mushaf/widgets/mushaf_page_renderer.dart` renders a page two ways:

1. **Vector mode (default)** — Uthmani text laid out inside a gold-ruled page
   frame with drawn ayah rosettes. Every ayah is its own `TextSpan`, which is
   what makes Revision Mode possible: the focused ayah stays legible while the
   rest of the page is masked, then the whole page is revealed.
2. **Image mode** — authentic QUL page scans. Set `QUL_IMAGE_BASE` and the
   renderer swaps in `{base}/{page:03}.png`.

To ship the real Mushaf:

1. Download the 15-line layout from
   <https://qul.tarteel.ai/resources/mushaf-layout/15>
2. Drop the page images into `assets/mushaf/` (or host them on a CDN)
3. Add the Uthmanic Hafs font from <https://qul.tarteel.ai/resources/font>
   and uncomment the `fonts:` block in `pubspec.yaml`

---

## APIs

All external calls sit behind `AppConfig` flags and degrade gracefully to mock
data, so nothing breaks without credentials.

### Quran Foundation — <https://api-docs.quran.foundation/docs/quickstart/>
`data/services/quran_foundation_api.dart`

OAuth2 client-credentials → bearer token, then:

- `GET /content/api/v4/chapters`
- `GET /content/api/v4/verses/by_chapter/{id}?fields=text_uthmani`
- `GET /content/api/v4/verses/by_page/{page}?fields=text_uthmani`
- `GET /content/api/v4/resources/recitations`

```bash
flutter run --dart-define=MUTQIN_LIVE=true \
  --dart-define=QF_CLIENT_ID=... --dart-define=QF_CLIENT_SECRET=...
```

### QAF.AI — <https://docs.qaf.ai/>
`data/services/qaf_api.dart`

Recitation analysis (transcript, word-level mistakes, tajweed violations,
similar-ayah warnings). The UI already consumes `RecitationAnalysis`, so wiring
the real endpoints changes nothing above the service layer.

```bash
--dart-define=QAF_API_KEY=...
```

### QUL — <https://qul.tarteel.ai/docs> · <https://qul.tarteel.ai/resources>
Mushaf layouts, fonts, page images and ayah audio
(`{QUL_IMAGE_BASE}/{page:03}.png`).

### Supabase (optional)
`data/services/supabase_service.dart` — the client is stubbed behind a flag.
Create the tables `profiles`, `goals`, `notes`, `sessions`, `playlists` and
`khatmah` (each keyed by `user_id` with row-level security), then enable sync:

```bash
--dart-define=MUTQIN_SUPABASE=true \
--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

---

## Audio

`data/services/audio_service.dart` defines an `AudioEngine` abstraction:

- `SimulatedAudioEngine` — timer-driven, zero network (default)
- `JustAudioEngine` — real streaming via `just_audio`

Enable real playback with `--dart-define=MUTQIN_AUDIO=true`. For lock-screen and
background controls, add `audio_service` and wrap the engine in an
`AudioHandler` — the controller API does not change.

---

## Extending the AI features

The three "intelligent" surfaces are deliberately isolated:

| Feature | Seam |
|---|---|
| Tajweed analysis | `QafApi.analyze()` → `RecitationAnalysis.tajweedNotes` |
| Recitation comparison | `QafApi.analyze()` → `mistakes` + `transcript` |
| Similar-ayah detection | `QafApi.analyze()` → `similarAyahWarnings` |

Replace the `_placeholder()` body with real calls; every screen that renders
these already handles empty and populated states.

---

## Design tokens

| Token | Value |
|---|---|
| Background | `#FAFBFD` |
| Glacier primary | `#B8DDFD` |
| Action blue | `#2F7CF6` |
| Deep navy text | `#16243A` |
| Muted text | `#6B7A90` |
| Stroke | `#E7EDF6` |
| Card radius | 20–22 |
| Mushaf paper | `#FFFDF7` with `#C9A227` gold rules |

Dark mode mirrors the same scale (`#0C131E` / `#151F2C`) and is available from
Settings or by following the system.
