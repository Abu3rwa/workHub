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
