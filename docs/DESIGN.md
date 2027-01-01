# TeachHope design: Class Day

On 2026-12-31 the teacher chose the **Class Day design** for TeachHope. The six
screens are copied in `docs/design/` (open them in a browser; they load the two
fonts from the web only for viewing). They are the reference for every screen.

Where Class Day and sections 3 and 4 of `docs/PROMPT.md` differ, **Class Day wins**.
Everything Class Day doesn't cover still follows the prompt.

## Rules that still hold, whatever the design shows

- **Never show a woman or a girl** in any picture, icon, splash, widget or store
  image. Where a picture needs a person, it is a man or a boy, in modest everyday
  clothes, drawn simply with no facial features.
- The app is called **TeachHope** everywhere. "Class Day" was the design's working
  name, so its notification label becomes "TeachHope".
- Pictures are drawn in code (`CustomPainter`), with no photos, PNGs or downloads.
- Fonts are bundled. The design files load them from the web only for viewing.
- Only findings checked in `docs/IDEAS-CHECK.md` are shown. The design's "+20" and
  "−9" study figures were marked "approximate", so they are not used until checked.
- Touch targets at least 48 x 48, nothing smaller than 14 pt, text scaling up to 1.3x.
- English only, fully offline, no internet permission.

## Colors

| Name | Hex | Use |
|---|---|---|
| Sun | `#FFC22E` | Next-class header, ELA rows, highlight buttons, ticks inside done circles |
| Sun shade | `#EBA50F` | Shadow side of sun-colored shapes |
| Plum | `#2B1A66` | Main buttons, selected items, done circles, quote cards, reminders screen |
| Plum deep | `#1C0F49` | Shadow side of plum shapes, dark theme background |
| Ink | `#21143F` | All text on light colors |
| Muted ink | `#5B5074` | Times, sources, done count, done class names |
| Ring | `#8A7FA6` | Empty tick circles, field borders, switches off |
| Line | `#E9E5F2` | Row dividers |
| Lavender | `#D9CFFF` | Homeroom rows, quote captions |
| Mist | `#E3DEEE` | Meeting rows |
| Coral | `#FF6B4A` | Bright accent in pictures |
| Coral shade | `#D94A2C` | Shadow side of coral shapes |
| Salmon | `#FF8E70` | Picture backgrounds |
| Peach | `#FFA48C` | Literacy rows |
| Sky | `#A9DBFA` | Timetable header, Social Studies rows, picture backgrounds |
| Pale sky | `#D3EEFF` | Far layers in pictures |
| Blue | `#3FA7E8` | Pictures |
| Leaf | `#8BCB6B` | Plants in pictures |
| Danger | `#B3301A` | "Remove class" |
| White | `#FFFFFF` | Page background, cards, forms |

White text only on Plum or Plum deep.

### Subject colors (timetable rows)

| Class | Color |
|---|---|
| ELA | Sun `#FFC22E` |
| Literacy | Peach `#FFA48C` |
| Social Studies | Sky `#A9DBFA` |
| Homeroom | Lavender `#D9CFFF` |
| CL Meeting, CT Meeting, and any other name | Mist `#E3DEEE` |
| Free period | White, with a plus sign |

### Idea picture backgrounds

Class Day gives each picture one flat background color instead of the prompt's
gradients. Each category has one:

| Category | Background |
|---|---|
| Calm classroom | Sky `#A9DBFA` |
| Relationships | Salmon `#FF8E70` |
| Memory | `#FFE08A` |
| Checking and feedback | Peach `#FFA48C` |
| English learners | Pale sky `#D3EEFF` |
| Reading and writing | Lavender `#D9CFFF` |
| History and thinking | `#FFD25C` |
| Motivation and growth | Sun `#FFC22E` |

### Dark theme

Class Day shows no dark screens. TeachHope's dark theme uses Plum deep `#1C0F49`
as the background, white text, and Plum `#2B1A66` for cards. Colored rows and
picture backgrounds keep their colors with Ink text on them.

## Type

Gabarito for headings (700, 800), Figtree for text (400, 600). The design also
uses weights 500 and 600 of Gabarito and 500 and 700 of Figtree; those are drawn
with the nearest bundled weight.

| Use | Size |
|---|---|
| Next class name in the header | 84, Gabarito 800 |
| Screen titles (Timetable, Edit class, idea page) | 44, Gabarito 800 |
| Idea title in the feed | 28, Gabarito 700 |
| Section titles (Today, Reminders) | 24, Gabarito 700 |
| Body | 17 to 19, Figtree |
| Small (times, sources) | 14 to 16, Figtree |

## Shape

- Headers end in a rounded bottom edge of 36.
- Pictures and cards: corners of 28. Timetable rows: 20. Fields: 16.
- Buttons fully round, at least 48 high (56 for "Save class").
- Rows separated by a 1 px Line, no card borders, no heavy shadows.

## Screens

1. **Feed (home, `1-feed.html`).** A scrolling page. A Sun header shows the day,
   "Next, in 25 min", the class name very large and "Period 6, 12:45 – 13:35",
   with a picture at the right. Below it **Today**: the day's classes with a round
   tick, the time and "1 of 4 done". Then idea cards: picture, title, Try line,
   source. A quote card on Plum after every 20 ideas. A bottom bar with
   **Feed** and **Timetable**.
2. **Reading an idea (`2-reading-an-idea.html`).** Tapping a card opens its page:
   the picture at the top with a round back button, title, Try line, then the
   finding with its source in a Sun card, and a "Tried it" button and save.
   The design's "Try it today" steps aren't in the brief's idea list, so they are
   left out unless the teacher supplies them.
3. **Timetable (`3-timetable.html`).** Sky header, title, seven day buttons from
   Sunday. Eight period rows colored by subject; free periods white with a plus.
   A day with no classes shows "Day off" and an "Add a class" button.
4. **Edit class (`4-edit-class.html`).** Sun header with back button, "Edit class"
   and "Wednesday, period 6". Class name, Starts, Ends, two reminder switches
   ("5 minutes before class", "Rings at 12:40"), "Save class" and "Remove class".
5. **Reminders (`5-reminders.html`).** Shows how the two notifications read on the
   lock screen. The "ends" one has a **Mark done** button.
6. **Home screen widget (`6-home-widget.html`).** White card: a Sun strip with
   "Next, in 25 min", the class name and period, the day's ticks, then one idea.

Things in the prompt that Class Day doesn't show (the timetable menu, backup and
restore, pausing reminders, "Check reminders", the first-run screen, the filter)
follow the prompt, drawn in Class Day's colors and shapes.

## Changes Abdu asked for (Dec 31)

- **Feed:** one idea fills the screen, and you swipe up for the next one, like a short-video feed. A short Sun bar on top shows the next class, a "Today" button (today's ticks in a sheet) and the filter. Save and Tried sit on the right side of each idea.
- **Reading passage:** each idea has a short passage (lib/data/passages.dart). Key words are marked `**like this**` and shown on a Sun highlight; the main idea is marked `==like this==` and shown on Lavender. "Read the passage" opens it.
- **Picture colors:** pictures 1 to 25 keep the Class Day colors. Pictures 26 to 100 use a calm night palette. The app's screens keep the Class Day colors.
- **Icon and splash:** the plum open book with a coral sun rising, on Sun yellow (android/app/src/main/res/drawable/ic_launcher_foreground.xml). Older Android versions use PNGs made by test/tool/launcher_icons_test.dart.
- **Medium home screen widget:** Sun yellow card with the class on now or next (NextClassWidget.kt). The app sends the week to it; the widget refreshes itself when a class starts or ends.
- **Large home screen widget:** always dark, in light mode too (`widget_large.xml`). Yellow NOW or NEXT pill, class name, minutes left and a bar, today's classes in one list, and the hour's idea. It refreshes every minute while a class is on.
