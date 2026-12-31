import 'package:material_ui/material_ui.dart';

import '../../models/reading.dart';

TextStyle readingStyle(Reading r, String kind, bool dark, double scale) {
  dynamic field(String name) => r.get('$kind.$name');
  final hex = field(dark ? 'night' : 'day');
  final bold = field('bold'), italic = field('italic'), size = field('size');
  return TextStyle(
    color: hex == null ? null : Color(0xff000000 | int.parse(hex, radix: 16)),
    fontFamily: field('font'),
    fontSize: size == null ? null : size * scale,
    fontWeight: bold == null
        ? (kind == 'speech' ? FontWeight.w500 : null)
        : (bold ? FontWeight.bold : FontWeight.normal),
    fontStyle: italic == null
        ? null
        : (italic ? FontStyle.italic : FontStyle.normal),
  );
}

class _Group {
  final Marker? marker;
  final List<InlineSpan> spans = [];
  _Group(this.marker);
  void add(String text, [TextStyle? style]) {
    if (text.isNotEmpty) spans.add(TextSpan(text: text, style: style));
  }
}

class ReadingParser {
  final List<Marker> rules;
  final Map<String, TextStyle> styles;
  ReadingParser(Reading r, bool dark, double scale)
    : rules = r.rules,
      styles = {
        for (final kind in labels.keys)
          kind: readingStyle(r, kind, dark, scale),
      };
  static final _special = RegExp(
    r'(`+)([\s\S]*?)\1|\[([^\]\n]+)\]\((?:[^()\n]|\([^()\n]*\))*\)|^> ?|^#{1,6} |^\* ',
    multiLine: true,
  );
  InlineSpan parse(String s, bool live, {bool links = true}) {
    final stack = [_Group(null)];
    var start = 0, i = 0;
    void flush() => stack.last.add(s.substring(start, i));
    void finish(bool matched) {
      final group = stack.removeLast(), rule = group.marker!;
      if (!matched && !live) {
        stack.last.add(rule.open);
        stack.last.spans.addAll(group.spans);
        return;
      }
      stack.last.spans.add(
        TextSpan(
          style: styles[rule.kind],
          children: [
            if (rule.visible) TextSpan(text: rule.open),
            ...group.spans,
            if (matched && rule.visible) TextSpan(text: rule.close),
          ],
        ),
      );
    }

    while (i < s.length) {
      if (s[i] == '\\' && i + 1 < s.length) {
        final escaped =
            rules
                .expand((r) => [r.open, r.close])
                .where((t) => s.startsWith(t, i + 1))
                .toList()
              ..sort((a, b) => b.length.compareTo(a.length));
        if (escaped.isNotEmpty || s[i + 1] == '\\' || s[i + 1] == '`') {
          flush();
          final literal = escaped.firstOrNull ?? s[i + 1];
          stack.last.add(literal);
          start = i += 1 + literal.length;
          continue;
        }
      }
      final m = _special.matchAsPrefix(s, i);
      if (m != null && (links || m[3] == null)) {
        flush();
        if (m[1] != null) {
          stack.last.add(
            m[2]!,
            const TextStyle(
              fontFamily: 'monospace',
              backgroundColor: Color(0x208899aa),
            ),
          );
        } else if (m[3] != null) {
          stack.last.spans.add(
            TextSpan(
              style: const TextStyle(decoration: TextDecoration.underline),
              children: [parse(m[3]!, false, links: false)],
            ),
          );
        } else {
          stack.last.add(
            m[0]!.startsWith('*')
                ? '• '
                : m[0]!.startsWith('>')
                ? '│ '
                : '',
            const TextStyle(fontWeight: FontWeight.bold),
          );
          if (m[0]!.startsWith('#')) {
            final end = s.indexOf('\n', m.end);
            stack.last.spans.add(
              TextSpan(
                style: const TextStyle(fontWeight: FontWeight.bold),
                children: [
                  parse(s.substring(m.end, end < 0 ? s.length : end), live),
                ],
              ),
            );
            start = i = end < 0 ? s.length : end;
            continue;
          }
        }
        start = i = m.end;
        continue;
      }
      if (s.startsWith('```', i)) {
        flush();
        stack.last.add(
          s.substring(i),
          const TextStyle(fontFamily: 'monospace'),
        );
        start = i = s.length;
        break;
      }
      final close = stack.last.marker?.close;
      Marker? open;
      for (final rule in rules) {
        if (s.startsWith(rule.open, i)) {
          open = rule;
          break;
        }
      }
      if (close != null &&
          s.startsWith(close, i) &&
          close.length >= (open?.open.length ?? 0)) {
        flush();
        finish(true);
        start = i += close.length;
      } else if (open != null && stack.length < 64) {
        flush();
        stack.add(_Group(open));
        start = i += open.open.length;
      } else {
        i++;
      }
    }
    flush();
    while (stack.length > 1) {
      finish(false);
    }
    return TextSpan(children: stack.single.spans);
  }
}

class ReadingText extends StatefulWidget {
  final String text;
  final Reading reading;
  final bool dark, live;
  final double scale;
  const ReadingText(
    this.text,
    this.reading,
    this.dark, {
    super.key,
    this.live = false,
    this.scale = 1,
  });
  @override
  State<ReadingText> createState() => _ReadingTextState();
}

class _ReadingTextState extends State<ReadingText> {
  late ReadingParser parser;
  final parts = <InlineSpan>[];
  int offset = 0;
  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    parts.clear();
    offset = 0;
    parser = ReadingParser(widget.reading, widget.dark, widget.scale);
  }

  @override
  void didUpdateWidget(ReadingText old) {
    super.didUpdateWidget(old);
    if (old.reading != widget.reading ||
        old.dark != widget.dark ||
        old.scale != widget.scale ||
        !widget.text.startsWith(old.text)) {
      reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    // Freeze completed paragraphs; fenced code can span blank lines.
    while (true) {
      final end = text.indexOf('\n\n', offset);
      if (end < 0) break;
      final block = text.substring(offset, end + 2);
      if ('```'.allMatches(block).length.isOdd) break;
      parts.add(parser.parse(block, false));
      offset = end + 2;
    }
    return Text.rich(
      TextSpan(
        children: [
          ...parts,
          parser.parse(text.substring(offset), widget.live),
          if (widget.live) const TextSpan(text: '▏'),
        ],
      ),
      style: TextStyle(
        fontSize: 15 * widget.scale,
        height: 1.6,
      ).merge(parser.styles['plain']),
    );
  }
}
