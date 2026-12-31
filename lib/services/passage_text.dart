/// One run of passage text and how it is shown.
enum PassageMark { plain, keyWord, mainIdea }

class PassagePart {
  const PassagePart(this.text, this.mark);

  final String text;
  final PassageMark mark;

  @override
  bool operator ==(Object other) =>
      other is PassagePart && other.text == text && other.mark == mark;

  @override
  int get hashCode => Object.hash(text, mark);

  @override
  String toString() => '${mark.name}($text)';
}

/// Splits a passage into plain text, **key words** and ==main ideas==.
/// Marks do not nest. An unclosed mark is shown as plain text.
List<PassagePart> parsePassage(String source) {
  final parts = <PassagePart>[];
  final pattern = RegExp(r'\*\*(.+?)\*\*|==(.+?)==');
  var at = 0;
  for (final m in pattern.allMatches(source)) {
    if (m.start > at) {
      parts.add(PassagePart(source.substring(at, m.start), PassageMark.plain));
    }
    if (m.group(1) != null) {
      parts.add(PassagePart(m.group(1)!, PassageMark.keyWord));
    } else {
      parts.add(PassagePart(m.group(2)!, PassageMark.mainIdea));
    }
    at = m.end;
  }
  if (at < source.length) {
    parts.add(PassagePart(source.substring(at), PassageMark.plain));
  }
  return parts;
}

/// The key words of a passage, in order, without repeats.
List<String> keyWords(String source) {
  final seen = <String>{};
  return [
    for (final p in parsePassage(source))
      if (p.mark == PassageMark.keyWord && seen.add(p.text.toLowerCase()))
        p.text,
  ];
}
