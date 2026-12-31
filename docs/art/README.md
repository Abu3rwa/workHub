# Picture contact sheets

`contact-sheet-1-25.png`: the pictures for ideas 1 to 25 (Phase 3), drawn in code
with the kit in `lib/art/kit.dart` and the scenes in `lib/art/scenes.dart`.

To render them again:

```bash
mkdir -p /tmp/art && TEACHHOPE_ART_DIR=/tmp/art flutter test test/art
```

Each picture is saved as `idea-NNN.png`. The test also fails if two pictures
render the same.

Picture rules: no woman or girl anywhere; people only where needed, as a man or
a boy with no facial features. Ideas 1 to 25 show objects only, plus a hand in
ideas 8, 12 and 25.

## Pictures 26 to 100 (night colors)

`contact-sheet-26-100.png` shows pictures 26 to 100, drawn in the calm night palette (`ArtPalette.night` in lib/art/kit.dart) as Abdu asked on Dec 31. Pictures 1 to 25 keep the Class Day colors. No people appear in these 75 pictures.
