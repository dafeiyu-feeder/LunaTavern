import '../core/contracts/modes.dart';
import '../core/rust_bridge.dart';
import '../models/models.dart';
import 'plugin_system.dart';

/// 1. Built-in Plugin: `luna.reasoning-fold`
/// Extracts `<think>...</think>` / `<thought>...</thought>` / `reasoning_content` via [RustBridge]
/// so the chat UI renders a sleek collapsible thinking pill.
class ReasoningFoldPlugin extends LunaPlugin {
  final RustBridge bridge;

  ReasoningFoldPlugin({RustBridge? rustBridge}) : bridge = rustBridge ?? RustBridge.instance;

  @override
  String get id => 'luna.reasoning-fold';
  @override
  String get name => '深度思考折叠';
  @override
  String get description => '自动提取 DeepSeek-R1 / Claude Thinking / <think> 思考过程并折叠展示';
  @override
  bool get isBuiltin => true;
  @override
  Map<String, dynamic> get defaultSettings => const {'autoCollapse': true};

  @override
  void setup(LunaPluginContext ctx) {
    void extract(MessageHookPayload payload) {
      if (payload.role != 'assistant') return;
      final res = bridge.extractReasoning(payload.text);
      final combinedReasoning = <String>[
        if (payload.reasoning != null && payload.reasoning!.trim().isNotEmpty) payload.reasoning!.trim(),
        if (res.reasoning != null && res.reasoning!.trim().isNotEmpty && res.reasoning!.trim() != payload.reasoning?.trim())
          res.reasoning!.trim(),
      ].join('\n\n');

      if (combinedReasoning.isNotEmpty) {
        payload.reasoning = combinedReasoning;
        payload.text = res.content;
        payload.metadata['reasoning'] = combinedReasoning;
        payload.metadata['reasoningClosed'] = res.closed;
        payload.metadata['autoCollapseReasoning'] = ctx.getConfig<bool>('autoCollapse', true);
      }
    }

    ctx.onAfterReceive(extract);
    ctx.onDisplayTransform(extract);
  }
}

/// 2. Built-in Plugin: `luna.regex-processor`
/// Runs SillyTavern Regex scripts on user input, AI output, and display pipelines.
class RegexProcessorPlugin extends LunaPlugin {
  final RustBridge bridge;

  RegexProcessorPlugin({RustBridge? rustBridge}) : bridge = rustBridge ?? RustBridge.instance;

  @override
  String get id => 'luna.regex-processor';
  @override
  String get name => 'SillyTavern 正则脚本引擎';
  @override
  String get description => '兼容酒馆 Regex Scripts，在发送提示词与前端展示阶段自动执行正则替换';
  @override
  bool get isBuiltin => true;

  @override
  void setup(LunaPluginContext ctx) {
    ctx.onBeforeSend((payload) {
      if (payload.regexScripts.isEmpty) return;
      payload.text = bridge.applyRegex(
        text: payload.text,
        scripts: payload.regexScripts,
        placement: 1,
        isPrompt: true,
        depth: payload.depth ?? 0,
        macroContext: payload.macroContext,
        characterId: payload.character?.id,
      );
    });

    ctx.onDisplayTransform((payload) {
      if (payload.regexScripts.isEmpty) return;
      payload.text = bridge.applyRegex(
        text: payload.text,
        scripts: payload.regexScripts,
        placement: payload.role == 'user' ? 1 : 2,
        isDisplay: true,
        depth: payload.depth ?? 0,
        macroContext: payload.macroContext,
        characterId: payload.character?.id,
      );
    });
  }
}

/// 3. Built-in Plugin: `luna.html-status-bar`
class HtmlStatusBarPlugin extends LunaPlugin {
  @override
  String get id => 'luna.html-status-bar';
  @override
  String get name => 'HTML 渲染 · 实验性';
  @override
  String get description => '仅在插件设置里预览固定样例，不用于角色聊天。';
  @override
  bool get isBuiltin => true;
  @override
  bool get defaultEnabled => false;
  @override
  void setup(LunaPluginContext ctx) {}
}

/// 4. Built-in Plugin: `luna.story-memory`
/// Injects active long-term story memories into `beforePromptBuild`, registers a `chatDrawer`
/// slot, and provides a 1-click AI story summarization helper.
class StoryMemoryPlugin extends LunaPlugin {
  @override
  String get id => 'luna.story-memory';
  @override
  String get name => '记忆本 (长期剧情记忆)';
  @override
  String get description => '自动将启用的长期剧情记忆注入上下文，并支持一键 AI 剧情摘要归档';
  @override
  bool get isBuiltin => true;
  @override
  Map<String, dynamic> get defaultSettings => const {'maxInjectedEntries': 8};

  @override
  void setup(LunaPluginContext ctx) {
    ctx.registerSlot(const PluginSlotRegistration(
      id: 'story_memory_drawer',
      pluginId: 'luna.story-memory',
      slot: PluginSlotName.chatDrawer,
      title: '记忆本',
      icon: 'auto_stories',
      description: '查看、编辑或一键 AI 总结当前剧情记忆',
      order: 10,
      actionId: 'open_story_memory',
    ));

    ctx.onBeforePromptBuild((buildCtx) {
      final maxEntries = ctx.getConfig<int>('maxInjectedEntries', 8);
      final active = buildCtx.storyMemories
          .where((m) => m.enabled && m.content.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => b.importance.compareTo(a.importance));

      if (active.isEmpty) return;
      final selected = active.take(maxEntries);
      final summaryText = selected.map((m) => '- 【${m.title}】${m.content.trim()}').join('\n');
      buildCtx.extraInjections.add(PromptInjectionItem(
        role: 'system',
        position: 'before_history',
        identifier: 'story_memory_plugin',
        content: '[长期剧情记忆 · 重要事件与关系进展]\n$summaryText',
      ));
    });
  }

  /// Helper for 1-click AI story summarization of recent chat turns.
  static Future<String> summarizeStory({
    required GenerationProvider provider,
    required ConnectionProfile profile,
    required LunaCharacter character,
    required List<ChatMessage> messages,
    Persona? persona,
  }) async {
    final recent = messages.length > 20 ? messages.sublist(messages.length - 20) : messages;
    final userName = persona?.name ?? '旅人';
    final transcript = recent
        .map((m) => '${m.role == 'user' ? userName : character.name}: ${m.activeContent}')
        .join('\n\n');

    return provider.completeChat(
      profile: profile,
      messages: [
        const ChatMessageInput(
          role: 'system',
          content: '你是一位剧情档案记录员。请将以下角色扮演对话精炼总结为 120~220 字的长期剧情记忆，包含关键事件、约定、道具与情感关系变化，使用客观简洁的中文，不要输出多余寒暄。',
        ),
        ChatMessageInput(
          role: 'user',
          content: '角色：${character.name}\n对话记录：\n$transcript',
        ),
      ],
      preset: defaultChatPreset.copyWith(temperature: 0.4, maxTokens: 400),
    );
  }

  /// Distills user-selected messages into a concise Event Bond (title + 1-2 sentence summary + keywords).
  static Future<({String title, String content, List<String> keywords})> distillEventBond({
    required GenerationProvider provider,
    required ConnectionProfile profile,
    required LunaCharacter character,
    required List<ChatMessage> selectedMessages,
    Persona? persona,
  }) async {
    final userName = persona?.name ?? '旅人';
    final transcript = selectedMessages
        .map((m) {
          final speaker = m.role == 'user'
              ? userName
              : (m.role == 'system' ? '旁白' : character.name);
          return '$speaker: ${m.activeContent}';
        })
        .join('\n\n');

    final raw = await provider.completeChat(
      profile: profile,
      messages: [
        const ChatMessageInput(
          role: 'system',
          content: '你是互动故事事件羁绊提炼助手。请将用户勾选的片段提炼为一条永久记忆，严格按以下三行格式输出（不要 Markdown、不要多余说明）：\n标题：<6到14字的简短事件名>\n摘要：<1到2句精炼中文，保留关键人物、约定、物品与情感变化>\n关键词：<2到4个用中文逗号分隔的触发词>',
        ),
        ChatMessageInput(
          role: 'user',
          content: '角色：${character.name}\n玩家：$userName\n选定片段：\n$transcript',
        ),
      ],
      preset: defaultChatPreset.copyWith(temperature: 0.35, maxTokens: 260),
    );

    String title = '${character.name} · 事件羁绊';
    String content = raw.trim();
    List<String> keywords = const [];
    for (final line in raw.split('\n')) {
      final t = line.trim();
      if (t.startsWith('标题：') || t.startsWith('标题:')) {
        final v = t.substring(3).trim();
        if (v.isNotEmpty) title = v;
      } else if (t.startsWith('摘要：') || t.startsWith('摘要:')) {
        final v = t.substring(3).trim();
        if (v.isNotEmpty) content = v;
      } else if (t.startsWith('关键词：') || t.startsWith('关键词:')) {
        keywords = t
            .substring(4)
            .split(RegExp(r'[,，、\s]+'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .take(5)
            .toList();
      }
    }
    return (title: title, content: content, keywords: keywords);
  }
}

/// 5. Built-in Plugin: `luna.reply-inspiration`
/// Registers a `chatToolbar` slot and generates 3 contextual reply suggestions via current LLM.
class ReplyInspirationPlugin extends LunaPlugin {
  @override
  String get id => 'luna.reply-inspiration';
  @override
  String get name => '回复灵感';
  @override
  String get description => '结合当前剧情氛围，一键生成 3 条不同风格的回复灵感建议';
  @override
  bool get isBuiltin => true;
  @override
  Map<String, dynamic> get defaultSettings => const {'suggestionCount': 3};

  @override
  void setup(LunaPluginContext ctx) {
    ctx.registerSlot(
      const PluginSlotRegistration(
        id: 'reply_inspiration_btn',
        pluginId: 'luna.reply-inspiration',
        slot: PluginSlotName.chatToolbar,
        title: '获取建议',
        icon: 'auto_awesome',
        description: 'AI 生成 3 条沉浸式回复建议',
        order: 20,
        actionId: 'generate_reply_inspiration',
      ),
    );
  }

  /// Generates 3 contextual Chinese roleplay reply suggestions.
  static Future<List<String>> generateSuggestions({
    required GenerationProvider provider,
    required ConnectionProfile profile,
    required LunaCharacter character,
    required List<ChatMessage> messages,
    Persona? persona,
  }) async {
    if (!profile.hasApiKey) return const [];
    final recent = messages.length > 6 ? messages.sublist(messages.length - 6) : messages;
    final userName = persona?.name ?? '旅人';
    final transcript = recent
        .map((m) => '${m.role == 'user' ? userName : character.name}: ${m.activeContent}')
        .join('\n\n');

    final raw = await provider.completeChat(
      profile: profile,
      messages: [
        const ChatMessageInput(
          role: 'system',
          content: '你是互动故事回复灵感助手。请站在用户视角，结合当前对话生成 3 条风格各异（例如：温柔推进 / 机智试探 / 戏剧转折）的下一句回复，每条 25~60 字，只用普通正文、（动作）与“对白”，不要标签、代码或说明。请仅输出 3 行文本，每行一条，不要编号也不要解释。',
        ),
        ChatMessageInput(
          role: 'user',
          content: '当前角色：${character.name}\n玩家：$userName\n玩家设定：${persona?.description ?? ''}\n场景：${character.scenario}\n最近对话：\n$transcript',
        ),
      ],
      preset: defaultChatPreset.copyWith(temperature: 0.9, maxTokens: 320),
    );

    final lines = raw
        .split('\n')
        .map((l) => l.trim().replaceFirst(RegExp(r'^(?:\d+[.、)]\s*|[-*•]\s+)'), '').trim())
        .where((l) => l.isNotEmpty && !RegExp(r'<[^>]+>|```').hasMatch(l))
        .toSet()
        .take(3)
        .toList();

    return lines;
  }
}

/// Returns fresh instances of all 5 built-in LunaTavern standard plugins.
List<LunaPlugin> createBuiltinPlugins({RustBridge? rustBridge}) => [
  ReasoningFoldPlugin(rustBridge: rustBridge),
  RegexProcessorPlugin(rustBridge: rustBridge),
  HtmlStatusBarPlugin(),
  StoryMemoryPlugin(),
  ReplyInspirationPlugin(),
];
