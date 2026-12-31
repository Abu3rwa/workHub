<!--
The build brief for TeachHope, saved as it was pasted on 2026-12-31.
The paste was cut off partway through idea 15 in section 10. Ideas 15 to 100,
the rest of section 10 and section 11 (the quotes) are still to be added before Phase 2.
-->

# Build TeachHope: full prompt

You are building **TeachHope**, an offline Android app for one teacher, in Flutter. Work in the GitHub repository `Abu3rwa/workHub` (it is empty; if it has been renamed, use the new name). Follow this whole document. Ask me only if something here is impossible.

## 1. How to work

1. Work one phase at a time, in order. There are 8 phases, in section 9.
2. At the end of each phase: run `dart format`, `flutter analyze` (zero issues) and `flutter test`, then commit and **push to `main`**. Use the commit message `Phase N: <what was built>`.
3. If Flutter or the Android tools cannot be installed where you are working, use GitHub Actions to analyze, test and build. Read the results and fix every failure before you call a phase finished.
4. After each push, tell me in five lines or fewer: what now works, what you tested, what you could not test, and the commit link. Then stop and wait for me to say "next".
5. **Release builds only.** Never give me a debug APK, and never sign a release with the debug key.
6. Never commit a keystore, password, token or `key.properties`. Add them to `.gitignore` in Phase 1.
7. Never claim something works if you have not seen it work. Things only a real phone can prove (reminder timing, the widget, the splash) go on a short list for me to test.

## 2. What the app is

- For one teacher, on his own phone. Android only. No accounts, no server, no ads, no analytics.
- Fully offline. Do **not** request the `INTERNET` permission in the release manifest.
- Name shown everywhere: **TeachHope**. Application id: `com.teachhope.app`. English only.
- It does four things:
  1. A full-screen feed of 100 teaching ideas, which is the home screen.
  2. Today's classes, with a tick to mark each one done.
  3. A timetable he can edit, with reminders 5 minutes before a class starts and 5 minutes before it ends.
  4. A home screen widget with the next class, today's ticks and one idea.

## 3. Design

### Feeling
Early morning light: calm, hopeful and smooth. Large soft shapes, one picture per screen, very little text, lots of room. It should look like a finished product from a good studio.

### Colors
Dark ink text always sits on the light gradients. White text is allowed only on Lagoon or Night.

| Name | Hex | Use |
|---|---|---|
| Lagoon | `#0E5E6F` | Brand color, main buttons, selected items |
| Deep ink | `#12313A` | All text on light colors |
| Pomelo | `#FF7F7A` | The one bright accent: ticks, the live class dot |
| Apricot | `#FFB38A` | Warm light, sun shapes |
| Pistachio | `#C9E7A3` | Growth, plants, "done" |
| Milk sky | `#BFE6F2` | Soft fields, timetable header |
| White | `#FFFFFF` | Sheets, forms |
| Night | `#0B2730` | Dark theme background |

Each idea category has its own smooth two-color gradient, from top left to bottom right:

| Category | From | To |
|---|---|---|
| Calm classroom | `#BFE6F2` | `#A8E0D1` |
| Relationships | `#FFD0B5` | `#FFB0A8` |
| Memory | `#DDEFB8` | `#A9DFC3` |
| Checking and feedback | `#FFE3A6` | `#FFC49A` |
| English learners | `#B9E8E0` | `#B5D5F5` |
| Reading and writing | `#FFD6D0` | `#F6C6E0` |
| History and thinking | `#F3E2B3` | `#C9E0B0` |
| Motivation and growth | `#FFDDA1` | `#FFABA0` |

As the user swipes, blend one page's gradient into the next so the background color flows. Never cut hard from one to the other. Paint each gradient on its own layer, and check there is no visible banding.

In the dark theme, keep the same hues but mix each gradient color 70% toward Night, and use `#EAF6F5` text.

### Type
- Headings: **Gabarito** (700, 800). Body: **Figtree** (400, 600). Both have an open license. Bundle them in the app, cut down to the Latin letters, numbers and punctuation the app uses. Include their license files.
- Idea title 40, body 19, small text 14. Nothing smaller than 14.
- Respect the phone's text size setting up to 1.3x with nothing cut off. Above that, let the text area scroll.

### Shape and motion
- Corners: 28 for sheets, 20 for rows, full round for buttons. No borders around cards and no heavy shadows.
- Touch targets at least 48 x 48.
- Motion is slow and soft: 350 ms, `Curves.easeOutCubic`. In the feed, the picture moves slightly slower than the text. When a class is ticked, a small sun rises behind the tick.
- If the phone has animations turned off, show the finished state with no movement.
- Do not use emoji, stock icon packs, glass blur, purple gradients or lorem ipsum.

### Pictures: strict rules
- **Never show a woman or a girl in any picture, icon, splash, widget or store image.** This has no exceptions.
- Most pictures show objects: desks, doors, books, windows, plants, paths, lamps, maps, clocks.
- Where a person is truly needed, show a male teacher or boys, in modest everyday clothes, drawn simply with no detailed face. Hands alone are fine.
- No real people, no known characters, no logos, no flags.
- Draw everything in code with `CustomPainter`: no photos, no PNG pictures, no downloads. This keeps the app small and sharp.
- Style: few large confident shapes, light always from the top left, one shadow side per object, three to five layers of depth, far layers paler. Rounded shapes, no outlines.
- Build a kit of shared parts first (book, desk, door, window, lamp, plant, sun, hills, cloud, clock, board, speech shape, paper, pencil, path, stairs, bridge, jar, map, hand, figure). Then compose a **different scene for each of the 100 ideas** using the Picture column in section 10. No two ideas may share the same composition.
- Every picture needs a short spoken description for screen readers.

### App icon
An open book seen from the front, with a sun rising from its middle. Book pages white, cover Lagoon, sun Apricot with a Pomelo lower half, background a smooth gradient from `#BFE6F2` to `#FFD0B5`. It must be easy to recognize at 48 px. Make an adaptive icon (separate foreground and background, everything important inside the safe circle), a one-color themed icon for Android 13 and later, and a simple white notification icon.

### Splash
Use Android's own splash screen (the Android 12 API, with a matching launch theme for older versions). Background `#BFE6F2`, the book and sun in the center. The sun rises in under 600 ms, then the feed fades in. Add no fake waiting time.

## 4. Screens

### Feed (home)
- The app opens straight here. A vertical, full-screen pager with one idea per page, drawn edge to edge behind the system bars.
- Each page, from top to bottom:
  - A small **next class pill** at the top left: "ELA in 25 min", or "ELA now, ends 13:35". On a day with no more classes: "Next: Social Studies, Sunday 12:45". Tapping it opens the Today sheet.
  - A small round button at the top right that opens the Timetable.
  - The picture, filling about 55% of the screen.
  - The idea title, then the "Try" line.
  - Source in small text: "Cook et al., 2018".
  - A save button (a bookmark) and a "Why it works" button.
- "Why it works" slides up a sheet with the finding, the source, and a "Tried it" button that records today's date.
- There is no bottom navigation bar and no visible page counter.
- Order: shuffle once when the app is installed and keep that order. Never put two ideas from the same category next to each other. Remember the last page. After idea 100, start again.
- After every 20 ideas, show one quote page from section 11: large type on Lagoon, with a quiet picture below.
- A filter opens from a long press on the page: All, Saved, or one category.

### Today sheet
- Slides up over the feed. Shows the day, how many classes are done ("1 of 4 done"), and each class with its time and a round tick.
- Tapping a row marks it done or not done. The class that is on now has a Pomelo dot.
- On a day off: "No classes today" and the next class.

### Timetable
- Milk sky header with seven day buttons, Sunday first. Eight period rows below. Free periods show a plus sign.
- Tap a row to edit it. Changes save at once and the reminders are rebuilt.
- A menu offers: edit bell times, copy a day to another day, pause reminders until a date (for holidays and exam week), save a backup file, restore a backup file, reset to the starting timetable. Use Android's own file picker for backups, so no storage permission is needed.

### Edit class
- Class name (with quick choices from names already used), start time, end time, a switch for each of the two reminders, Save and Remove.
- Removing shows an Undo message for 5 seconds.
- Do not allow an end time before the start time. Warn if two classes overlap.

### First run
One short screen asking for notification permission, saying why in one sentence, with a "Not now" choice. Then the feed.

## 5. Starting timetable

Bell times:

| Period | Start | End |
|---|---|---|
| 1 | 08:30 | 09:25 |
| 2 | 09:25 | 10:15 |
| 3 | 10:15 | 11:05 |
| 4 | 11:05 | 11:55 |
| 5 | 11:55 | 12:45 |
| 6 | 12:45 | 13:35 |
| 7 | 13:35 | 14:25 |
| 8 | 14:25 | 15:20 |

Classes (Friday and Saturday are days off):

| Day | Classes |
|---|---|
| Sunday | P1 CL Meeting, P4 Homeroom, P6 ELA, P7 Social Studies |
| Monday | P1 Homeroom, P3 Literacy, P4 ELA, P7 Social Studies |
| Tuesday | P1 Social Studies, P2 Literacy, P4 ELA, P6 ELA |
| Wednesday | P3 ELA, P6 ELA, P7 Literacy, P8 Social Studies |
| Thursday | P1 ELA, P2 CT Meeting, P8 Homeroom |

## 6. Reminders

- Local notifications only, using `flutter_local_notifications`, `timezone` and `flutter_timezone`.
- Use the phone's own time zone. Do not hard-code one. If the time zone changes, rebuild every reminder.
- Repeat weekly by day and time. Rebuild after an edit, a restart of the phone, an app update, and each time the app opens.
- **Before class:** 5 minutes before the start. Title "ELA starts in 5 minutes", text "Period 6, 12:45 – 13:35".
- **Before the end:** 5 minutes before the end. Title "ELA ends in 5 minutes", text "Next: Literacy at 13:35", or "Last class today". It has a "Mark done" action that works without opening the app.
- **When one class ends as the next begins, send one notification, not two.** Use the "ends" message, which already names the next class.
- Exact timing: declare `USE_EXACT_ALARM` for Android 13 and later, and `SCHEDULE_EXACT_ALARM` with `maxSdkVersion="32"` for Android 12. Check at run time, and fall back to inexact alarms rather than crash.
- One notification channel, "Class reminders", with sound and vibration.
- In the Timetable menu add "Check reminders". It shows whether notifications and exact alarms are allowed and whether battery saving may delay them, has a button to the right settings page for each, and sends a test reminder after 10 seconds.
- Do not schedule anything while reminders are paused. Start again by themselves on the chosen date.

## 7. Home screen widget

- A native Android widget in Kotlin with `RemoteViews`, sharing data with Flutter through `home_widget`. Real text and views, not a picture of the app, so it stays sharp and small.
- Two sizes: medium (next class and ticks) and large (the same, plus one idea).
- Same gradients, colors and rounded corners as the app, in light and dark.
- Tapping a tick marks the class done at once without opening the app. The app and the widget must always agree.
- Tapping anything else opens the app: a class opens the Today sheet, an idea opens that idea in the feed.
- Refresh at each bell, at each hour for a new idea, at midnight, after a restart, and after any change in the app.
- On Friday and Saturday, show an idea with its finding instead of a class list.

## 8. Technical rules

- Latest stable Flutter. Add packages with `flutter pub add` so versions are current. Commit `pubspec.lock`.
- Keep packages few: the reminder packages above, `home_widget`, `shared_preferences`, and a file picker for backups. Ask before adding another. Use plain Flutter state (`ChangeNotifier`), with no state library.
- Structure: `lib/data`, `lib/models`, `lib/services`, `lib/art`, `lib/screens`, `lib/theme`.
- Store the timetable, ticks, saved ideas and settings as versioned JSON, so later versions can upgrade old data.
- Keep all date and class logic in pure functions that take "now" as an input, so they can be tested.
- Turn on core library desugaring, which the notification package needs.
- `minSdk` 24, or whatever the packages need if higher. Target the latest stable SDK.

### Small size
- Goal: the arm64 APK **under 12 MB**. If it is larger, run `flutter build apk --analyze-size --target-platform android-arm64` and tell me what takes the space.
- Build with `--release --split-per-abi --obfuscate --split-debug-info=build/symbols --tree-shake-icons`.
- Turn on R8 code shrinking and resource shrinking, with keep rules for the notification and widget classes. Test that the reminders and widget still work in the shrunk build.
- Keep only English resources. No photo assets. Fonts cut down to what is used.
- Use the smaller time zone data file (`latest_10y`).

## 9. Phases

### Phase 1: Project and release pipeline
- Create the Flutter project, name, id, theme colors, fonts, `.gitignore` and a short README.
- Add the workflow `.github/workflows/release.yml`. On each push to `main` it runs analyze and tests. On a manual run or a tag `v*` it also builds the signed release APKs.
- Signing uses these GitHub secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. If any is missing, the release job must stop with a clear message.
- Write `docs/SETUP.md` with exact steps, for someone who has not done this before, to create the keystore, add the four secrets and keep a safe copy of the keystore. Say clearly that losing it means the app can no longer be updated without uninstalling it.
- **Done when:** main is green and an empty TeachHope screen builds.

### Phase 2: Data and logic
- Models, the starting timetable, storage, all 100 ideas and the quotes as Dart data.
- Pure functions: classes for a day, the class on now, the next class, done count, the reminder list, the idea for this hour.
- **Check the ideas.** Look up every source in section 10: author, year, and whether the study really supports the sentence. Write the results in `docs/IDEAS-CHECK.md`. Correct any mistake. If you cannot confirm one, do not guess: list it there and tell me.
- **Done when:** tests cover days off, the last class of the week, back-to-back classes, midnight and a time zone change. A test proves there are exactly 100 ideas with unique titles, and that every field is filled.

### Phase 3: Picture kit and first 25 pictures
- Build the shared parts, then the pictures for ideas 1 to 25.
- Add a test that renders each picture to an image file, and put a contact sheet of all of them in `docs/art/`. Look at the sheet yourself and redraw anything weak, unclear or against the picture rules.
- **Done when:** I have seen the contact sheet and approved the style. Do not draw the other 75 before that.

### Phase 4: Full-screen feed
- The feed, flowing gradients, "Why it works", save, "Tried it", filter and quote pages.
- **Done when:** swiping is smooth (watch for slow frames and cache the pictures that are costly to paint) and large text does not break the layout.

### Phase 5: Timetable and Today
- The next class pill, Today sheet, Timetable, Edit class, backup and restore.
- **Done when:** an edit survives closing the app, and widget tests cover adding, editing, removing and undoing.

### Phase 6: Reminders
- Everything in section 6, plus the first-run screen.
- **Done when:** tests prove the exact reminder list for each weekday, including the one-notification rule. Give me a five-step test to run on my phone.

### Phase 7: Remaining pictures, icon, splash and widget
- Pictures 26 to 100, with an updated contact sheet. Then the icon, splash and home screen widget.
- **Done when:** all 100 pictures are different and follow the rules, and the widget and the app agree after ticks made in either one.

### Phase 8: Release and Google Drive
- Final check of both themes, screen reader labels, text sizes, app size and permissions. Set the version to 1.0.0.
- Build the signed release APKs with the workflow, and attach them to a GitHub Release as `TeachHope-1.0.0-arm64.apk` and so on.
- Then upload the arm64 APK to a Google Drive folder named `TeachHope`. The workflow does this with `rclone`, using a GitHub secret named `RCLONE_CONF`. Put the steps to create it in `docs/SETUP.md`, using the limited `drive.file` access so it can only touch files it made itself. Do not use a service account, because it has no storage in a personal Drive.
- If `RCLONE_CONF` is missing, do not fail the release: finish it, give me the GitHub download link, and say that the Drive copy was not made.
- After the upload, check that the file is in Drive and its size matches.
- **Done when:** I have the Drive link, the file size, the SHA-256 and simple install steps.

## 10. The 100 ideas

Use the text as written, apart from corrections you make in Phase 2. "Why" is the text for the "Why it works" sheet.

### Calm classroom

| # | Title | Try | Why | Source | Picture |
|---|---|---|---|---|---|
| 1 | Greet at the door | Greet each student by name as they walk in. | Greetings at the door raised time on task and cut disruption. | Cook et al., 2018 | Open door with morning light on the floor |
| 2 | See it early | Scan the room often. Use a look before words. | Calm classes came from what teachers did before trouble began. | Kounin, 1970 | Lighthouse beam over rows of desks |
| 3 | Teach the routine | Practise one routine until it runs by itself. | Strong managers taught routines from the first day. | Emmer et al., 1980 | Footprints on a looping path |
| 4 | Correct quietly | Give the next correction so only that student hears it. | Quiet corrections reduced disruption more than loud ones. | O'Leary et al., 1970 | Small speech shape beside a big empty one |
| 5 | Name the good | Say exactly what the student did well. | Praise works best when it is specific and sincere. | Brophy, 1981 | Magnifying glass over a shining page |
| 6 | Few clear rules | Keep three to five rules and point to them often. | Clear rules and procedures go with fewer behavior problems. | Marzano et al., 2003 | Four smooth stones in a row |
| 7 | Rows for solo work | Turn desks to rows when students work alone. | Students working alone stayed on task more in rows. | Wannarka & Ruhl, 2008 | Desks in neat rows from above |
| 8 | Two things at once | Keep teaching while you walk toward the problem. | Good managers handled a problem without stopping the lesson. | Kounin, 1970 | Two kites held by one hand |
| 9 | Smooth changes | Say the next step before anyone moves. | More disruption happened during changes, unless they were structured. | Arlin, 1979 | Train switching tracks |
| 10 | More chances to answer | Ask many short questions, not one long one. | More chances to respond brought more time on task. | Sutherland et al., 2003 | Many small bells on a line |
| 11 | Offer two choices | Give two choices, and be happy with both. | Small choices share control and prevent power struggles. | Fay & Funk, 1995 | Path that splits toward two sunny hills |
| 12 | Empathy first | Show you care before you give the consequence. | Empathy lets the student think about the mistake, not about you. | Fay & Funk, 1995 | Umbrella held over a small plant |
| 13 | Move around | Walk through the room and stop near every desk. | Active supervision is one of the best supported classroom practices. | Simonsen et al., 2008 | Dotted path winding between desks |

### Relationships

| # | Title | Try | Why | Source | Picture |
|---|---|---|---|---|---|
| 14 | Relationships first | Ask one quiet student about something they love. | Strong relationships went with about 31 percent fewer behavior problems. | Marzano & Marzano, 2003 | Two chairs facing each other by a window |
| 15 | Two minutes, ten days | Talk with one student for two minutes a day, for ten days. | Short daily talks about the student's li

<!-- The paste ends here. Still to add: the rest of idea 15, ideas 16 to 100, and section 11 (quotes). -->
