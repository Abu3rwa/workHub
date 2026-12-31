# TeachHope

An offline Android app for one teacher, built in Flutter.

- A full-screen feed of 100 research-based teaching ideas (the home screen).
- Today's classes, with a tick to mark each one done.
- An editable timetable, with reminders 5 minutes before a class starts and ends.
- A home screen widget with the next class, today's ticks and one idea.

No accounts, no server, no ads, no analytics, and no internet permission.

## Building

Release APKs are built by GitHub Actions (`.github/workflows/release.yml`):

- Every push to `main` checks formatting, runs `flutter analyze` and `flutter test`,
  and checks that the Android app compiles.
- A manual run (Actions > Check and release > Run workflow) or a tag like `v1.0.0`
  also builds the signed release APKs. Only release builds are ever shared.

Before the first release, follow [docs/SETUP.md](docs/SETUP.md) to make the signing
key and add the four GitHub secrets.

## Layout

- `lib/data`, `lib/models`, `lib/services`, `lib/art`, `lib/screens`, `lib/theme`
- `assets/fonts`: Gabarito and Figtree, cut down to Latin letters, with their
  SIL Open Font License files.
- `docs/PROMPT.md`: the build brief this app follows.
- `docs/DESIGN.md` and `docs/design/`: the Class Day design, which wins where it differs from the brief.

## Fonts

Gabarito (Copyright 2023 The Gabarito Project Authors) and Figtree (Copyright 2022
The Figtree Project Authors) are used under the SIL Open Font License 1.1. See
`assets/fonts/*-OFL.txt`.
