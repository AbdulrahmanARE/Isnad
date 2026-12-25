import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/json/invisible_marks.dart';

void main() {
  group('stripInvisibleMarksOutsideStrings', () {
    test('decodes JSON that carries direction marks between the tokens', () {
      const String pasted = '\u200F{\u200E\n  \u200F"title"\u200E: \u200F"امتحان"\u200E,\n'
          '  "count": 1\u200F\n}\u200F';

      final Map<String, dynamic> decoded =
          jsonDecode(stripInvisibleMarksOutsideStrings(pasted)) as Map<String, dynamic>;

      expect(decoded['title'], 'امتحان');
      expect(decoded['count'], 1);
    });

    test('keeps the marks that belong to the text itself', () {
      const String pasted = '{"q": "الم\u200Fصطلح\u200E هنا"}';

      final Map<String, dynamic> decoded =
          jsonDecode(stripInvisibleMarksOutsideStrings(pasted)) as Map<String, dynamic>;

      expect(decoded['q'], 'الم\u200Fصطلح\u200E هنا');
    });

    test('an escaped quote inside a string does not end the string', () {
      const String pasted = '{"q": "قال \\"لا\\" \u200F ثم مشي", \u200F"n": 2}';

      final Map<String, dynamic> decoded =
          jsonDecode(stripInvisibleMarksOutsideStrings(pasted)) as Map<String, dynamic>;

      expect(decoded['q'], 'قال "لا" \u200F ثم مشي');
      expect(decoded['n'], 2);
    });

    test('leaves clean JSON exactly as it was', () {
      const String clean = '{"a": [1, 2], "b": "نص عادي"}';
      expect(stripInvisibleMarksOutsideStrings(clean), clean);
    });
  });

  group('stripBackslashBeforeBrackets', () {
    test('repairs escaped square brackets from a copied file', () {
      const String pasted = '{"refs": \\[{"id": "a"}\\], "more": \\[\\]}';

      final Map<String, dynamic> decoded =
          jsonDecode(stripBackslashBeforeBrackets(pasted)) as Map<String, dynamic>;

      expect(decoded['refs'], <dynamic>[<String, dynamic>{'id': 'a'}]);
      expect(decoded['more'], <dynamic>[]);
    });

    test('repairs escaped braces', () {
      const String pasted = '\\{"exam": \\{"title": "t"\\}\\}';

      final Map<String, dynamic> decoded =
          jsonDecode(stripBackslashBeforeBrackets(pasted)) as Map<String, dynamic>;

      expect((decoded['exam'] as Map<String, dynamic>)['title'], 't');
    });

    test('keeps a real escaped backslash', () {
      const String pasted = '{"path": "C:\\\\[temp\\\\]"}';

      final Map<String, dynamic> decoded =
          jsonDecode(stripBackslashBeforeBrackets(pasted)) as Map<String, dynamic>;

      expect(decoded['path'], 'C:\\[temp\\]');
    });

    test('leaves the valid escapes alone', () {
      const String pasted = '{"a": "سطر\\nجديد", "b": "\\"نص\\""}';
      final Object? decoded = jsonDecode(stripBackslashBeforeBrackets(pasted));
      expect((decoded as Map<String, dynamic>)['a'], 'سطر\nجديد');
      expect(decoded['b'], '"نص"');
    });
  });

  group('stripCodeFences', () {
    test('drops the fence a copied code block brings with it', () {
      const String pasted = '```json\n{"a": 1}\n```';

      expect(stripCodeFences(pasted), '{"a": 1}');
      expect(jsonDecode(stripCodeFences(pasted)), <String, dynamic>{'a': 1});
    });

    test('drops a fence with no language tag', () {
      expect(stripCodeFences('```\n{"a": 1}\n```'), '{"a": 1}');
    });

    test('leaves text without a fence alone', () {
      const String plain = '{"a": 1}';
      expect(stripCodeFences(plain), plain);
    });
  });

  group('repairJsonText', () {
    test('reads a pasted code block with escaped brackets inside it', () {
      const String pasted =
          '```json\n\u200F{"exam": \u200F{"title": "التفكير النقدي", "refs": \\[1, 2\\]}}\n```';

      final Map<String, dynamic> decoded =
          jsonDecode(repairJsonText(pasted)) as Map<String, dynamic>;

      final Map<String, dynamic> exam = decoded['exam'] as Map<String, dynamic>;
      expect(exam['title'], 'التفكير النقدي');
      expect(exam['refs'], <dynamic>[1, 2]);
    });

    test('fixes both problems in one pass and leaves the rest untouched', () {
      const String pasted =
          '\u200F{"exam": \u200F{"title": "التفكير النقدي", "refs": \\[1, 2\\]}}\u200E';

      final Map<String, dynamic> decoded =
          jsonDecode(repairJsonText(pasted)) as Map<String, dynamic>;

      final Map<String, dynamic> exam = decoded['exam'] as Map<String, dynamic>;
      expect(exam['title'], 'التفكير النقدي');
      expect(exam['refs'], <dynamic>[1, 2]);
    });
  });
}
