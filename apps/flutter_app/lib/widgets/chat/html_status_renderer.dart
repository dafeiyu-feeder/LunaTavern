import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../models/theme_pack.dart';

/// Native 120fps sandboxed HTML/CSS status card renderer for `luna.html-status-bar`.
///
/// Parses HTML status blocks (e.g. `.status-card`, `寒竹剑心 · 状态录`, `荆棘玫瑰 · 夜宴录`,
/// tables, kv grids, progress bars, `<details>`, quotes, badges) into isolated dark-glass
/// Flutter widgets without WebView flicker or script execution, with a source-code toggle.
class HtmlStatusRenderer extends StatefulWidget {
  final String html;
  final ThemePack themePack;
  final Color? characterAccent;

  const HtmlStatusRenderer({
    super.key,
    required this.html,
    required this.themePack,
    this.characterAccent,
  });

  @override
  State<HtmlStatusRenderer> createState() => _HtmlStatusRendererState();
}

class _HtmlStatusRendererState extends State<HtmlStatusRenderer> {
  bool _showSource = false;

  @override
  Widget build(BuildContext context) {
    final parsed = _ParsedStatusCard.parse(
      widget.html,
      fallbackAccent: widget.characterAccent ?? widget.themePack.accent,
    );
    final accent = parsed.accentColor;
    final secondaryAccent = parsed.secondaryAccentColor;
    final scale = widget.themePack.fontScale.clamp(0.88, 1.25);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: (widget.themePack.glassBlur * 0.75).clamp(6.0, 20.0),
          sigmaY: (widget.themePack.glassBlur * 0.75).clamp(6.0, 20.0),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xE00C1020), accent, 0.14) ?? const Color(0xE00C1020),
                Color.lerp(const Color(0xDC13192C), secondaryAccent, 0.12) ?? const Color(0xDC13192C),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: 0.36),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          parsed.title.isNotEmpty ? parsed.title : '状态栏',
                          style: TextStyle(
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w700,
                            color: Color.lerp(Colors.white, accent, 0.45),
                            letterSpacing: 0.6,
                          ),
                        ),
                        if (parsed.subtitle.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: Text(
                              parsed.subtitle,
                              style: TextStyle(
                                fontSize: 10.5 * scale,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _showSource = !_showSource),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: _showSource
                            ? accent.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _showSource
                              ? accent.withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showSource ? Icons.dashboard_customize_rounded : Icons.code_rounded,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _showSource ? '卡片' : '源码',
                            style: TextStyle(
                              fontSize: 10 * scale,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: accent.withValues(alpha: 0.18),
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                crossFadeState: _showSource ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                firstChild: _buildCardBody(parsed, accent, secondaryAccent, scale),
                secondChild: _buildSourceView(scale),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardBody(
    _ParsedStatusCard parsed,
    Color accent,
    Color secondaryAccent,
    double scale,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (parsed.badges.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: parsed.badges
                .map(
                  (b) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: accent.withValues(alpha: 0.34)),
                    ),
                    child: Text(
                      b,
                      style: TextStyle(
                        fontSize: 11 * scale,
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
        ],
        if (parsed.items.isNotEmpty) _buildItemsGrid(parsed.items, accent, secondaryAccent, scale),
        if (parsed.details.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...parsed.details.map((d) => _StatusDetailsTile(detail: d, accent: accent, scale: scale)),
        ],
        if (parsed.notes.isNotEmpty) ...[
          const SizedBox(height: 9),
          ...parsed.notes.map(
            (note) => Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.only(left: 9, top: 2, bottom: 2),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: accent.withValues(alpha: 0.85), width: 2.2)),
              ),
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 11.5 * scale,
                  fontStyle: FontStyle.italic,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ),
          ),
        ],
        if (parsed.items.isEmpty &&
            parsed.notes.isEmpty &&
            parsed.details.isEmpty &&
            parsed.fallbackLines.isNotEmpty) ...[
          ...parsed.fallbackLines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: TextStyle(
                  fontSize: 12 * scale,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.86),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildItemsGrid(
    List<_StatusItem> items,
    Color accent,
    Color secondaryAccent,
    double scale,
  ) {
    final rows = <Widget>[];
    var i = 0;
    while (i < items.length) {
      final current = items[i];
      final isWide = current.value.length > 26 || (i == items.length - 1 && items.length.isOdd);
      if (isWide) {
        rows.add(_buildStatBox(current, accent, secondaryAccent, scale));
        i += 1;
      } else {
        final next = items[i + 1];
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildStatBox(current, accent, secondaryAccent, scale)),
                const SizedBox(width: 8),
                Expanded(child: _buildStatBox(next, accent, secondaryAccent, scale)),
              ],
            ),
          ),
        );
        i += 2;
      }
      if (i < items.length) {
        rows.add(const SizedBox(height: 8));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }

  Widget _buildStatBox(
    _StatusItem item,
    Color accent,
    Color secondaryAccent,
    double scale,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.label.isNotEmpty)
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10.5 * scale,
                fontWeight: FontWeight.w600,
                color: Color.lerp(accent, Colors.white, 0.2),
                letterSpacing: 0.3,
              ),
            ),
          if (item.label.isNotEmpty && item.value.isNotEmpty) const SizedBox(height: 3),
          if (item.value.isNotEmpty)
            Text(
              item.value,
              style: TextStyle(
                fontSize: 12 * scale,
                color: Colors.white.withValues(alpha: 0.94),
                height: 1.35,
              ),
            ),
          if (item.progress != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 5.5,
                color: Colors.white.withValues(alpha: 0.13),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: item.progress!.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: [accent, secondaryAccent],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSourceView(double scale) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      constraints: const BoxConstraints(maxHeight: 220),
      child: SingleChildScrollView(
        child: SelectableText(
          widget.html.trim(),
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 10.5 * scale,
            height: 1.45,
            color: const Color(0xFFCBD5E1),
          ),
        ),
      ),
    );
  }
}

class _StatusDetailsTile extends StatefulWidget {
  final _StatusDetail detail;
  final Color accent;
  final double scale;

  const _StatusDetailsTile({
    required this.detail,
    required this.accent,
    required this.scale,
  });

  @override
  State<_StatusDetailsTile> createState() => _StatusDetailsTileState();
}

class _StatusDetailsTileState extends State<_StatusDetailsTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: widget.accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                children: [
                  Icon(
                    _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 16,
                    color: widget.accent,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.detail.summary,
                      style: TextStyle(
                        fontSize: 12 * widget.scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded && widget.detail.body.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 9),
              child: Text(
                widget.detail.body,
                style: TextStyle(
                  fontSize: 11.5 * widget.scale,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusItem {
  final String label;
  final String value;
  final double? progress;

  const _StatusItem({
    required this.label,
    required this.value,
    this.progress,
  });
}

class _StatusDetail {
  final String summary;
  final String body;

  const _StatusDetail({required this.summary, required this.body});
}

class _ParsedStatusCard {
  final String title;
  final String subtitle;
  final List<_StatusItem> items;
  final List<String> notes;
  final List<String> badges;
  final List<_StatusDetail> details;
  final List<String> fallbackLines;
  final Color accentColor;
  final Color secondaryAccentColor;

  const _ParsedStatusCard({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.notes,
    required this.badges,
    required this.details,
    required this.fallbackLines,
    required this.accentColor,
    required this.secondaryAccentColor,
  });

  static _ParsedStatusCard parse(String rawHtml, {required Color fallbackAccent}) {
    // 1. Extract CSS accent hints before stripping <style> blocks
    final cssColors = _extractCssAccentColors(rawHtml);
    final accent = cssColors.isNotEmpty ? cssColors.first : fallbackAccent;
    final secondary = cssColors.length > 1
        ? cssColors[1]
        : (Color.lerp(accent, Colors.white, 0.35) ?? accent);

    // Strip <style> and <script> blocks
    var body = rawHtml
        .replaceAll(RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false), '')
        .trim();

    String title = '';
    String subtitle = '';
    final items = <_StatusItem>[];
    final notes = <String>[];
    final badges = <String>[];
    final details = <_StatusDetail>[];

    // 2. Extract <details><summary>...</summary>...</details>
    final detailsReg = RegExp(
      r'<details[^>]*>([\s\S]*?)</details>',
      caseSensitive: false,
    );
    for (final m in detailsReg.allMatches(body)) {
      final inner = m.group(1) ?? '';
      final sumMatch = RegExp(r'<summary[^>]*>([\s\S]*?)</summary>', caseSensitive: false)
          .firstMatch(inner);
      final summary = sumMatch != null ? _cleanText(sumMatch.group(1) ?? '') : '展开详情';
      final rest = sumMatch != null
          ? _cleanText(inner.replaceFirst(sumMatch.group(0) ?? '', ''))
          : _cleanText(inner);
      if (summary.isNotEmpty || rest.isNotEmpty) {
        details.add(_StatusDetail(summary: summary, body: rest));
      }
    }
    body = body.replaceAll(detailsReg, '');

    // 3. Extract Header (.st-*-hd, class containing hd/header/title, or <h1>-<h4>)
    final headerDivReg = RegExp(
      r'<(?:div|header)[^>]*class="[^"]*(?:-hd|header|head|top)[^"]*"[^>]*>([\s\S]*?)</(?:div|header)>',
      caseSensitive: false,
    );
    final hdMatch = headerDivReg.firstMatch(body);
    if (hdMatch != null) {
      final inner = hdMatch.group(1) ?? '';
      final spans = RegExp(r'<(?:span|div|h[1-6]|p|b|strong)[^>]*>([\s\S]*?)</(?:span|div|h[1-6]|p|b|strong)>',
              caseSensitive: false)
          .allMatches(inner)
          .map((e) => _cleanText(e.group(1) ?? ''))
          .where((s) => s.isNotEmpty)
          .toList();
      if (spans.isNotEmpty) {
        title = spans.first;
        if (spans.length > 1) {
          subtitle = spans.skip(1).join(' · ');
        }
      } else {
        title = _cleanText(inner);
      }
      body = body.replaceFirst(hdMatch.group(0) ?? '', '');
    } else {
      final hTag = RegExp(r'<h[1-4][^>]*>([\s\S]*?)</h[1-4]>', caseSensitive: false).firstMatch(body);
      if (hTag != null) {
        title = _cleanText(hTag.group(1) ?? '');
        body = body.replaceFirst(hTag.group(0) ?? '', '');
      }
    }

    // 4. Extract Whisper / Note / Blockquote blocks
    final noteReg = RegExp(
      r'<(?:div|p|blockquote)[^>]*class="[^"]*(?:note|whisper|quote|thought|footer|monologue)[^"]*"[^>]*>([\s\S]*?)</(?:div|p|blockquote)>',
      caseSensitive: false,
    );
    for (final m in noteReg.allMatches(body)) {
      final t = _cleanText(m.group(1) ?? '');
      if (t.isNotEmpty) notes.add(t);
    }
    body = body.replaceAll(noteReg, '');

    final bqReg = RegExp(r'<blockquote[^>]*>([\s\S]*?)</blockquote>', caseSensitive: false);
    for (final m in bqReg.allMatches(body)) {
      final t = _cleanText(m.group(1) ?? '');
      if (t.isNotEmpty) notes.add(t);
    }
    body = body.replaceAll(bqReg, '');

    // 5. Extract badges / tags
    final badgeReg = RegExp(
      r'<span[^>]*class="[^"]*(?:badge|tag|pill|chip)[^"]*"[^>]*>([\s\S]*?)</span>',
      caseSensitive: false,
    );
    for (final m in badgeReg.allMatches(body)) {
      final t = _cleanText(m.group(1) ?? '');
      if (t.isNotEmpty) badges.add(t);
    }
    body = body.replaceAll(badgeReg, '');

    // 6. Extract stat items (.st-*-item, .st-*-box, .stat, .kv, etc.)
    final itemReg = RegExp(
      r'<div[^>]*class="[^"]*(?:-item|-box|stat-item|kv-item|field|cell|metric)[^"]*"[^>]*>([\s\S]*?)</div>(?:\s*</div>)?',
      caseSensitive: false,
    );
    // Careful extraction for items that may contain a nested progress bar <div>
    final gridItemMatches = _extractBalancedDivsWithClass(
      body,
      RegExp(r'(?:-item|-box|stat-item|kv-item|metric|field)\b', caseSensitive: false),
    );
    for (final match in gridItemMatches) {
      final inner = match.innerHtml;
      final progress = _extractProgress(inner);
      final keyMatch = RegExp(
        r'<(?:span|div|label|dt|b|strong)[^>]*class="[^"]*(?:-k|key|label|title|name)[^"]*"[^>]*>([\s\S]*?)</(?:span|div|label|dt|b|strong)>',
        caseSensitive: false,
      ).firstMatch(inner);
      String label = '';
      String value = '';
      if (keyMatch != null) {
        label = _cleanText(keyMatch.group(1) ?? '');
        value = _cleanText(inner.replaceFirst(keyMatch.group(0) ?? '', ''));
      } else {
        final plain = _cleanText(inner);
        final sep = _splitKeyValue(plain);
        label = sep.$1;
        value = sep.$2;
      }
      final inferredProgress = progress ?? _inferRatioProgress(value);
      if (label.isNotEmpty || value.isNotEmpty) {
        items.add(_StatusItem(label: label, value: value, progress: inferredProgress));
      }
      body = body.replaceFirst(match.fullMatch, '');
    }

    // Also try simple itemReg if balanced extractor found nothing
    if (items.isEmpty) {
      for (final m in itemReg.allMatches(body)) {
        final inner = m.group(1) ?? '';
        final plain = _cleanText(inner);
        if (plain.isNotEmpty) {
          final sep = _splitKeyValue(plain);
          items.add(_StatusItem(
            label: sep.$1,
            value: sep.$2,
            progress: _extractProgress(inner) ?? _inferRatioProgress(sep.$2),
          ));
        }
      }
    }

    // 7. Extract HTML <table> rows (<tr><th>/<td>)
    final trReg = RegExp(r'<tr[^>]*>([\s\S]*?)</tr>', caseSensitive: false);
    for (final m in trReg.allMatches(body)) {
      final rowHtml = m.group(1) ?? '';
      final cells = RegExp(r'<t[dh][^>]*>([\s\S]*?)</t[dh]>', caseSensitive: false)
          .allMatches(rowHtml)
          .map((c) => c.group(1) ?? '')
          .toList();
      if (cells.length >= 2) {
        final k = _cleanText(cells[0]);
        final vHtml = cells.skip(1).join(' ');
        final v = _cleanText(vHtml);
        if (k.isNotEmpty || v.isNotEmpty) {
          items.add(_StatusItem(
            label: k,
            value: v,
            progress: _extractProgress(vHtml) ?? _inferRatioProgress(v),
          ));
        }
      }
    }
    body = body.replaceAll(trReg, '');

    // 8. Extract <dt>/<dd> pairs
    final dlPairReg = RegExp(r'<dt[^>]*>([\s\S]*?)</dt>\s*<dd[^>]*>([\s\S]*?)</dd>', caseSensitive: false);
    for (final m in dlPairReg.allMatches(body)) {
      final k = _cleanText(m.group(1) ?? '');
      final vHtml = m.group(2) ?? '';
      final v = _cleanText(vHtml);
      if (k.isNotEmpty || v.isNotEmpty) {
        items.add(_StatusItem(
          label: k,
          value: v,
          progress: _extractProgress(vHtml) ?? _inferRatioProgress(v),
        ));
      }
    }
    body = body.replaceAll(dlPairReg, '');

    // 9. Fallback lines from any remaining text
    final fallbackLines = _extractFallbackLines(body);
    if (title.isEmpty && fallbackLines.isNotEmpty) {
      title = fallbackLines.removeAt(0);
    }
    // Convert key:value fallback lines into structured items if items are still empty
    if (items.isEmpty && fallbackLines.isNotEmpty) {
      final remaining = <String>[];
      for (final line in fallbackLines) {
        final sep = _splitKeyValue(line);
        if (sep.$1.isNotEmpty && sep.$2.isNotEmpty) {
          items.add(_StatusItem(
            label: sep.$1,
            value: sep.$2,
            progress: _inferRatioProgress(sep.$2),
          ));
        } else {
          remaining.add(line);
        }
      }
      fallbackLines
        ..clear()
        ..addAll(remaining);
    }

    return _ParsedStatusCard(
      title: title,
      subtitle: subtitle,
      items: items,
      notes: notes,
      badges: badges,
      details: details,
      fallbackLines: fallbackLines,
      accentColor: accent,
      secondaryAccentColor: secondary,
    );
  }

  static List<Color> _extractCssAccentColors(String raw) {
    final results = <Color>[];
    final hexReg = RegExp(r'#([0-9a-fA-F]{6})\b');
    for (final m in hexReg.allMatches(raw)) {
      final hex = m.group(1)!;
      final value = int.tryParse('FF$hex', radix: 16);
      if (value == null) continue;
      final c = Color(value);
      final hsl = HSLColor.fromColor(c);
      // Prefer vivid accent colors over pure dark backgrounds or white text
      if (hsl.saturation >= 0.35 && hsl.lightness >= 0.35 && hsl.lightness <= 0.85) {
        if (!results.any((e) => e.toARGB32() == c.toARGB32())) {
          results.add(c);
        }
      }
    }
    return results;
  }

  static double? _extractProgress(String html) {
    final widthMatch = RegExp(r'width\s*:\s*(\d+(?:\.\d+)?)\s*%', caseSensitive: false).firstMatch(html);
    if (widthMatch != null) {
      final pct = double.tryParse(widthMatch.group(1) ?? '');
      if (pct != null) return (pct / 100.0).clamp(0.0, 1.0);
    }
    final progTag = RegExp(
      r'<progress[^>]*value="(\d+(?:\.\d+)?)"[^>]*max="(\d+(?:\.\d+)?)"',
      caseSensitive: false,
    ).firstMatch(html);
    if (progTag != null) {
      final v = double.tryParse(progTag.group(1) ?? '');
      final max = double.tryParse(progTag.group(2) ?? '');
      if (v != null && max != null && max > 0) return (v / max).clamp(0.0, 1.0);
    }
    return null;
  }

  static double? _inferRatioProgress(String text) {
    final ratio = RegExp(r'(\d+(?:\.\d+)?)\s*/\s*(\d+(?:\.\d+)?)').firstMatch(text);
    if (ratio != null) {
      final v = double.tryParse(ratio.group(1) ?? '');
      final max = double.tryParse(ratio.group(2) ?? '');
      if (v != null && max != null && max > 0 && v <= max) {
        return (v / max).clamp(0.0, 1.0);
      }
    }
    return null;
  }

  static (String, String) _splitKeyValue(String plain) {
    final idx = plain.indexOf(RegExp(r'[:：]'));
    if (idx > 0 && idx < 16) {
      return (plain.substring(0, idx).trim(), plain.substring(idx + 1).trim());
    }
    return ('', plain);
  }

  static List<String> _extractFallbackLines(String html) {
    final withBreaks = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(?:div|p|li|tr|h[1-6])>', caseSensitive: false), '\n');
    return withBreaks
        .split('\n')
        .map(_cleanText)
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static String _cleanText(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<_BalancedDivMatch> _extractBalancedDivsWithClass(String html, RegExp classPattern) {
    final matches = <_BalancedDivMatch>[];
    final openReg = RegExp(r'<div\b([^>]*)>', caseSensitive: false);
    final tagReg = RegExp(r'<(/?)div\b[^>]*>', caseSensitive: false);

    var searchStart = 0;
    while (searchStart < html.length) {
      final openMatch = openReg.firstMatch(html.substring(searchStart));
      if (openMatch == null) break;
      final absStart = searchStart + openMatch.start;
      final attrs = openMatch.group(1) ?? '';
      final classAttr = RegExp(r'class="([^"]*)"', caseSensitive: false).firstMatch(attrs)?.group(1) ?? '';
      if (!classPattern.hasMatch(classAttr)) {
        searchStart = searchStart + openMatch.end;
        continue;
      }

      // Walk nested <div>...</div> to find matching close
      var depth = 0;
      var absEnd = -1;
      for (final t in tagReg.allMatches(html, absStart)) {
        final isClosing = t.group(1) == '/';
        depth += isClosing ? -1 : 1;
        if (depth == 0) {
          absEnd = t.end;
          break;
        }
      }

      if (absEnd > absStart) {
        final full = html.substring(absStart, absEnd);
        final innerStart = openMatch.end - openMatch.start;
        final innerEnd = full.length - 6; // length of '</div>'
        final inner = innerEnd > innerStart ? full.substring(innerStart, innerEnd) : '';
        matches.add(_BalancedDivMatch(fullMatch: full, innerHtml: inner));
        searchStart = absEnd;
      } else {
        searchStart = searchStart + openMatch.end;
      }
    }
    return matches;
  }
}

class _BalancedDivMatch {
  final String fullMatch;
  final String innerHtml;
  const _BalancedDivMatch({required this.fullMatch, required this.innerHtml});
}
