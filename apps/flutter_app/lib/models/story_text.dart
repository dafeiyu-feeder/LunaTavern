import 'character.dart';
import 'chat.dart';

final _panel = RegExp(
  r'status-card|st-goth|st-xh-|st-gt-|寒竹剑心|夜宴录|角色状态栏|luna-status|status-panel',
  caseSensitive: false,
);
final _fence = RegExp(r'```html\b([\s\S]*?)```', caseSensitive: false);
final _div = RegExp(r'</?div\b[^>]*>', caseSensitive: false);
final _rule = RegExp(
  r'(?:3\. )?每次回复末尾请?附带一个 ```html 代码块，使用[^。\n]*\.status-card[^。\n]*。|，(?:每次回复结尾务必附带|并在每次回复末尾输出)更新后的 ```html [^。\n]*状态栏卡片',
);

/// Only complete, recognized legacy panels are removed. Never persist this view.
String storyText(String text) {
  if (!text.contains('<') && !text.contains('```')) return text;
  final clean = text.replaceAllMapped(
    _fence,
    (m) => _panel.hasMatch(m[1]!) ? '' : m[0]!,
  );
  final result = StringBuffer();
  int start = 0, depth = 0, offset = 0;
  for (final tag in _div.allMatches(clean)) {
    final end = tag[0]!.startsWith('</');
    if (depth == 0) {
      if (end || !_panel.hasMatch(tag[0]!)) continue;
      start = tag.start;
    }
    depth += end ? -1 : 1;
    if (depth == 0) {
      result.write(clean.substring(offset, start));
      offset = tag.end;
    }
  }
  result.write(clean.substring(offset));
  return result.toString().trim();
}

List<ChatMessage> storyHistory(List<ChatMessage> history) {
  final messages = <ChatMessage>[];
  for (final m in history) {
    if (m.role != 'assistant') {
      messages.add(m);
      continue;
    }
    final text = storyText(m.activeContent);
    if (text.isNotEmpty) {
      messages.add(
        text == m.activeContent && text == m.content
            ? m
            : m.copyWith(content: text, swipes: [text], swipeId: 0),
      );
    }
  }
  return messages;
}

LunaCharacter storyCharacter(LunaCharacter c) {
  String clean(String value) => storyText(value.replaceAll(_rule, '')).trim();
  return c.copyWith(
    description: clean(c.description),
    personality: clean(c.personality),
    scenario: clean(c.scenario),
    firstMes: clean(c.firstMes),
    alternateGreetings: c.alternateGreetings.map(clean).toList(),
    mesExample: clean(c.mesExample),
    systemPrompt: clean(c.systemPrompt),
    postHistoryInstructions: clean(c.postHistoryInstructions),
  );
}
