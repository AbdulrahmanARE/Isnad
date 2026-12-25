/// Repairs the two kinds of damage that copied text carries into the import
/// box: invisible direction marks between the tokens, and backslashes that an
/// AI tool puts before a bracket (`\[`, `\]`, `\{`, `\}`), which JSON has no
/// escape for.
library;

const Set<int> _invisible = <int>{
  0x00AD, // soft hyphen
  0x200B, // zero width space
  0x200C, // zero width non-joiner
  0x200D, // zero width joiner
  0x200E, // left-to-right mark
  0x200F, // right-to-left mark
  0x202A, // left-to-right embedding
  0x202B, // right-to-left embedding
  0x202C, // pop directional formatting
  0x202D, // left-to-right override
  0x202E, // right-to-left override
  0x2066, // left-to-right isolate
  0x2067, // right-to-left isolate
  0x2068, // first strong isolate
  0x2069, // pop directional isolate
  0xFEFF, // byte order mark / zero width no-break space
};

/// Characters JSON allows right after a backslash.
const Set<int> _validEscapes = <int>{
  0x22, // "
  0x5C, // \
  0x2F, // /
  0x62, // b
  0x66, // f
  0x6E, // n
  0x72, // r
  0x74, // t
  0x75, // u
};

/// Brackets that some tools escape even though JSON does not escape them.
const Set<int> _brackets = <int>{0x5B, 0x5D, 0x7B, 0x7D};

/// Drops the invisible marks that sit outside JSON string literals.
///
/// Characters inside a quoted string are left exactly as they are, so question
/// text, answers and Arabic explanations keep the characters their author
/// wrote. Escapes (`\"`, `\\`) are respected, so a quote inside a string does
/// not flip the state.
String stripInvisibleMarksOutsideStrings(String input) {
  final StringBuffer out = StringBuffer();
  bool inString = false;
  bool escaped = false;

  for (final int rune in input.runes) {
    if (inString) {
      out.writeCharCode(rune);
      if (escaped) {
        escaped = false;
      } else if (rune == 0x5C) {
        escaped = true;
      } else if (rune == 0x22) {
        inString = false;
      }
      continue;
    }
    if (rune == 0x22) {
      inString = true;
      out.writeCharCode(rune);
      continue;
    }
    if (_invisible.contains(rune)) {
      continue;
    }
    out.writeCharCode(rune);
  }

  return out.toString();
}

/// Drops a backslash that sits before a bracket, inside or outside a string.
///
/// `\[` is not a JSON escape, so the file is rejected as invalid; the bracket
/// is what the writer meant. A real escaped backslash (`\\[`) is left alone,
/// because there the backslash is part of the text.
String stripBackslashBeforeBrackets(String input) {
  final List<int> runes = input.runes.toList(growable: false);
  final StringBuffer out = StringBuffer();

  for (var index = 0; index < runes.length; index++) {
    final int rune = runes[index];
    if (rune != 0x5C) {
      out.writeCharCode(rune);
      continue;
    }

    final int? next = index + 1 < runes.length ? runes[index + 1] : null;
    if (next != null && _brackets.contains(next)) {
      // Drop this backslash; the bracket is written on the next round.
      continue;
    }
    out.writeCharCode(rune);
    if (next != null && _validEscapes.contains(next)) {
      // Keep the escape pair together so its second character is not read as
      // the start of another escape.
      out.writeCharCode(next);
      index++;
    }
  }

  return out.toString();
}

/// Drops a markdown fence around the whole paste.
///
/// The prompt asks for the JSON inside one code block, and copying the block
/// brings the ```json line and the closing ``` with it.
String stripCodeFences(String input) {
  String text = input.trim();
  if (!text.startsWith('```')) {
    return text;
  }
  final int firstLineEnd = text.indexOf('\n');
  if (firstLineEnd == -1) {
    return text;
  }
  text = text.substring(firstLineEnd + 1).trimRight();
  if (text.endsWith('```')) {
    text = text.substring(0, text.length - 3).trimRight();
  }
  return text;
}

/// The text the importer decodes: the paste with the damage copied text can
/// carry removed, and nothing else changed.
String repairJsonText(String input) => stripCodeFences(
      stripBackslashBeforeBrackets(stripInvisibleMarksOutsideStrings(input)),
    );
