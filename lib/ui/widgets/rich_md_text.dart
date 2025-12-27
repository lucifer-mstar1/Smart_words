import 'package:flutter/material.dart';

/// Very small "markdown-like" text renderer.
///
/// Supports only **bold** spans. Everything else is plain text.
/// This keeps translations easy while allowing highlighted, motivational lines.
class RichMdText extends StatelessWidget {
  const RichMdText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final spans = <TextSpan>[];

    final s = text;
    var i = 0;
    while (i < s.length) {
      final open = s.indexOf('**', i);
      if (open < 0) {
        spans.add(TextSpan(text: s.substring(i)));
        break;
      }
      if (open > i) {
        spans.add(TextSpan(text: s.substring(i, open)));
      }
      final close = s.indexOf('**', open + 2);
      if (close < 0) {
        // unmatched, treat the rest as plain
        spans.add(TextSpan(text: s.substring(open)));
        break;
      }
      final boldText = s.substring(open + 2, close);
      spans.add(TextSpan(text: boldText, style: base.copyWith(fontWeight: FontWeight.w900)));
      i = close + 2;
    }

    return RichText(
      text: TextSpan(style: base, children: spans),
    );
  }
}
