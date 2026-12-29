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
/// Extracts HTML/CSS status cards (such as ` ```html ` blocks or `.status-card` divs)
/// via [RustBridge] so the Flutter UI can render them cleanly as structured/sandboxed HUD cards.
class HtmlStatusBarPlugin extends LunaPlugin {
  final RustBridge bridge;

  HtmlStatusBarPlugin({RustBridge? rustBridge}) : bridge = rustBridge ?? RustBridge.instance;

  @override
  String get id => 'luna.html-status-bar';
  @override
  String get name => 'HTML 状态栏渲染';
  @override
  String get description => '解析角色卡内置的 ```html / CSS 玻璃态状态栏并在气泡底部安全渲染';
  @override
  bool get isBuiltin => true;
  @override
  Map<String, dynamic> get defaultSettings => const {'stripFromMainText': true};

  @override
  void setup(LunaPluginContext ctx) {
    ctx.onDisplayTransform((payload) {
      if (payload.role != 'assistant') return;
      final res = bridge.extractHtmlStatus(payload.text);
      if (res.htmlBlocks.isNotEmpty) {
        payload.metadata['htmlStatusBlocks'] = res.htmlBlocks;
        if (ctx.getConfig<bool>('stripFromMainText', true)) {
          payload.text = res.cleanContent;
        }
      }
    });
  }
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
    ctx.registerSlot(const PluginSlotRegistration(
      id: 'reply_inspiration_btn',
      pluginId: 'luna.reply-inspiration',
      slot: PluginSlotName.chatToolbar,
      title: '回复灵感',
      icon: 'auto_awesome',
      description: 'AI 生成 3 条沉浸式回复建议',
      order: 20,
      actionId: 'generate_reply_inspiration',
    ));
  }

  /// Generates 3 contextual Chinese roleplay reply suggestions.
  static Future<List<String>> generateSuggestions({
    required GenerationProvider provider,
    required ConnectionProfile profile,
    required LunaCharacter character,
    required List<ChatMessage> messages,
    Persona? persona,
  }) async {
    if (!profile.hasApiKey) {
      return [
        '*微微走近一步，迎上${character.name}的目光，轻声试探着回应。*',
        '「你刚刚说的那句话……能再告诉我多一点吗？」',
        '*沉默片刻后浅浅一笑，决定换一种更轻松的方式打破眼前的微妙气氛。*',
      ];
    }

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
          content: '你是互动故事回复灵感助手。请站在用户视角，结合当前对话生成 3 条风格各异（例如：温柔推进 / 机智试探 / 戏剧转折）的下一句回复，每条 25~60 字，包含简洁动作或对话。请仅输出 3 行文本，每行一条，不要编号也不要解释。',
        ),
        ChatMessageInput(
          role: 'user',
          content: '当前角色：${character.name}\n场景：${character.scenario}\n最近对话：\n$transcript',
        ),
      ],
      preset: defaultChatPreset.copyWith(temperature: 0.9, maxTokens: 320),
    );

    final lines = raw
        .split('\n')
        .map((l) => l.trim().replaceFirst(RegExp(r'^[\d\-\*\.\、\s]+'), '').trim())
        .where((l) => l.isNotEmpty)
        .take(3)
        .toList();

    return lines.isNotEmpty
        ? lines
        : [
            '*抬眸望向${character.name}，指尖微微收紧，轻声开口回应。*',
            '「我倒是很好奇，你接下来打算怎么做？」',
            '*轻轻叹了口气，向前迈出半步，把话题拉回眼下最紧要的事。*',
          ];
  }
}

/// Returns fresh instances of all 5 built-in LunaTavern standard plugins.
List<LunaPlugin> createBuiltinPlugins({RustBridge? rustBridge}) => [
      ReasoningFoldPlugin(rustBridge: rustBridge),
      RegexProcessorPlugin(rustBridge: rustBridge),
      HtmlStatusBarPlugin(rustBridge: rustBridge),
      StoryMemoryPlugin(),
      ReplyInspirationPlugin(),
    ];
