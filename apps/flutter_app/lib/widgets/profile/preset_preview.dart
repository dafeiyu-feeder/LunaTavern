import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/rust_bridge.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

/// Returns the source block when the editor requested navigation.
Future<String?> showPresetPreview(
  BuildContext context,
  ChatCompletionPreset preset, {
  String draftText = '',
  bool allowJump = true,
}) async {
  final state = context.read<AppState>();
  var session = state.activeSession;
  if (session == null) {
    final characters = state.characters.map((c) => c.id).toSet();
    final chats = state.sessions
        .where((s) => characters.contains(s.characterId))
        .toList();
    if (chats.isEmpty) {
      showLunaSnack(context, '请先创建聊天');
      return null;
    }
    session = await showModalBottomSheet<ChatSession>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: chats.length + 1,
          itemBuilder: (_, i) => i == 0
              ? const ListTile(title: Text('选择预览聊天'))
              : ListTile(
                  title: Text(chats[i - 1].title),
                  onTap: () => Navigator.pop(sheet, chats[i - 1]),
                ),
        ),
      ),
    );
    if (session == null || !context.mounted) return null;
  }
  final chat = session;
  final result = state.previewPreset(preset, chat, draftText: draftText);
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (context) {
        final theme = context.watch<AppState>().activeTheme;
        return LunaAmbientScaffold(
          themePack: theme,
          appBar: AppBar(title: const Text('提示词预览')),
          body: FutureBuilder<PromptBuildResult>(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('无法生成预览，请检查预设和聊天内容'));
              }
              final built = snapshot.data;
              if (built == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final blocks = {
                for (final item in preset.prompts) item.identifier: item.name,
              };
              final historyEnabled = preset.promptOrder.any(
                (o) => o.enabled && o.identifier == 'chatHistory',
              );
              final cut = built.trimmedHistoryCount;
              final wi = built.activatedWorldInfo;
              final budget = preset.maxContext - preset.maxTokens;
              final retained = built.messages
                  .where((m) => m.identifier == 'chatHistory')
                  .length;
              var historyIndex = cut;
              final numbers = <int, int>{
                for (final (index, msg) in built.messages.indexed)
                  if (msg.identifier == 'chatHistory') index: ++historyIndex,
              };
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: built.messages.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${preset.name} · ${chat.title}',
                          style: TextStyle(color: theme.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${built.messages.length} 条消息 · 约 ${built.estimatedTokens} / $budget token',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: built.estimatedTokens > budget
                                ? Theme.of(context).colorScheme.error
                                : theme.accent,
                          ),
                        ),
                        if (!historyEnabled)
                          const Text('聊天历史未启用')
                        else if (cut > 0)
                          Text('已裁剪第 1–$cut 条历史，保留 $retained 条'),
                        if (wi.budgetTrimmedCount > 0)
                          Text('世界书已裁剪 ${wi.budgetTrimmedCount} 条'),
                        if (built.messages.isEmpty) const Text('没有可发送的消息'),
                      ],
                    );
                  }
                  final message = built.messages[i - 1];
                  final id = message.identifier;
                  final number = numbers[i - 1];
                  final entries = switch (id) {
                    'worldInfoBefore' => wi.beforeChar,
                    'worldInfoAfter' => wi.afterChar,
                    'authorsNote' => [...wi.beforeAn, ...wi.afterAn],
                    _ => wi.atDepth.where((e) => 'wi:${e.id}' == id),
                  };
                  final source = number != null
                      ? '聊天历史 #$number'
                      : blocks[id] ??
                            switch (id) {
                              'authorsNote' => '作者注释',
                              'luna.story-memory' ||
                              'story_memory_plugin' => '剧情记忆',
                              _ when id != null && id.startsWith('wi:') =>
                                '世界书 · 深度注入',
                              _ => id ?? '插件',
                            };
                  return LunaGlassCard(
                    themePack: theme,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            LunaBadge(
                              label: '$i · ${message.role}',
                              color: theme.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                source,
                                style: TextStyle(color: theme.textSecondary),
                              ),
                            ),
                            if (allowJump && blocks.containsKey(id))
                              IconButton(
                                tooltip: '定位到提示词块',
                                icon: const Icon(Icons.my_location_outlined),
                                onPressed: () => Navigator.pop(context, id),
                              ),
                          ],
                        ),
                        for (final entry in entries)
                          Text(
                            '世界书 · ${entry.comment.isEmpty ? entry.id : entry.comment}',
                            style: TextStyle(color: theme.accentSecondary),
                          ),
                        const SizedBox(height: 8),
                        SelectableText(
                          message.content,
                          style: TextStyle(
                            color: theme.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    ),
  );
}
