import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../plugins/plugins.dart';
import '../state/app_state.dart';
import '../theme/glass_widgets.dart';
import '../theme/luna_theme.dart';
import '../widgets/chat/chat_drawers.dart';
import '../widgets/chat/word_range_dialog.dart';
import '../widgets/chat/message_bubble.dart';
import '../widgets/profile/presets_screen.dart';

/// Flagship MaoBox / Xingye full-screen portrait immersive chat screen.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.characterId,
    this.sessionId,
    this.initialMessage,
  });

  final String characterId;
  final String? sessionId;
  final String? initialMessage;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  bool _purePortraitMode = false;
  bool _loadingSession = true;
  bool _showApiKeyBanner = false;
  bool _dismissedApiKeyHint = false;
  int _lastRenderedMsgCount = 0;
  int _lastStreamingLen = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initChat());
  }

  Future<void> _initChat() async {
    final state = context.read<AppState>();
    try {
      if (widget.sessionId != null &&
          state.sessions.any((s) => s.id == widget.sessionId)) {
        await state.selectSession(widget.sessionId!);
      } else {
        await state.openCharacterChat(widget.characterId);
      }
    } finally {
      if (mounted) {
        setState(() => _loadingSession = false);
        _scrollToBottom(animated: false);
      }
    }

    final initial = widget.initialMessage?.trim();
    if (mounted && initial != null && initial.isNotEmpty) {
      await _handleSendText(initial);
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  void _togglePurePortrait() {
    HapticFeedback.lightImpact();
    if (!_purePortraitMode) {
      _inputFocusNode.unfocus();
    }
    setState(() => _purePortraitMode = !_purePortraitMode);
  }

  void _openApiSettings() {
    Navigator.of(context).pop('open_profile');
  }

  Future<void> _handleSendText(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final state = context.read<AppState>();
    if (state.isStreaming) return;

    final profile = state.activeProfile;
    if (profile == null || !profile.hasApiKey) {
      setState(() {
        _showApiKeyBanner = true;
        _dismissedApiKeyHint = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('尚未配置 API Key，配置后即可开始沉浸对话'),
          action: SnackBarAction(
            label: '去配置',
            onPressed: _openApiSettings,
          ),
        ),
      );
      return;
    }

    _inputController.clear();
    HapticFeedback.selectionClick();
    _scrollToBottom();
    await state.sendMessage(text);
    _scrollToBottom();
  }

  ProcessedMessageDisplay _buildStreamingDisplay(AppState state) {
    var text = state.streamingContent;
    String? reasoning = state.streamingReasoning.trim().isNotEmpty
        ? state.streamingReasoning
        : null;
    bool closed = true;
    List<String> htmlBlocks = const [];

    if (state.pluginManager.isEnabled('luna.reasoning-fold') && text.isNotEmpty) {
      final res = state.rustBridge.extractReasoning(text);
      final parts = <String>[
        if (reasoning != null && reasoning.trim().isNotEmpty) reasoning.trim(),
        if (res.reasoning != null &&
            res.reasoning!.trim().isNotEmpty &&
            res.reasoning!.trim() != reasoning?.trim())
          res.reasoning!.trim(),
      ];
      if (parts.isNotEmpty) {
        reasoning = parts.join('\n\n');
        text = res.content;
        closed = res.closed;
      }
    }

    if (state.pluginManager.isEnabled('luna.html-status-bar') && text.isNotEmpty) {
      final res = state.rustBridge.extractHtmlStatus(text);
      if (res.htmlBlocks.isNotEmpty) {
        htmlBlocks = res.htmlBlocks;
        final strip = state.pluginManager.getPluginConfigValue<bool>(
          'luna.html-status-bar',
          'stripFromMainText',
          true,
        );
        if (strip) {
          text = res.cleanContent;
        }
      }
    }

    return ProcessedMessageDisplay(
      text: text,
      reasoning: reasoning,
      reasoningClosed: closed,
      htmlBlocks: htmlBlocks,
    );
  }

  void _handlePluginSlotTap(
    PluginSlotRegistration slot,
    AppState state,
    LunaCharacter character, {
    ChatMessage? targetMessage,
  }) {
    if (slot.actionId == 'generate_reply_inspiration' ||
        slot.pluginId == 'luna.reply-inspiration') {
      showReplyInspirationSheet(
        context: context,
        onFillInput: (text) {
          _inputController.text = text;
          _inputController.selection = TextSelection.fromPosition(
            TextPosition(offset: text.length),
          );
          _inputFocusNode.requestFocus();
        },
        onSendImmediately: (text) => _handleSendText(text),
      );
      return;
    }

    if (slot.actionId == 'open_story_memory' || slot.pluginId == 'luna.story-memory') {
      showStoryMemorySheet(context: context, character: character);
      return;
    }

    if (slot.actionId == 'quick_prompt') {
      final prompt = (slot.payload['prompt'] ?? '').toString().trim();
      if (prompt.isNotEmpty) {
        _inputController.text = prompt;
        _inputController.selection = TextSelection.fromPosition(
          TextPosition(offset: prompt.length),
        );
        _inputFocusNode.requestFocus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已填入插件指令「${slot.title}」')),
        );
        return;
      }
    }

    state.pluginManager.events.emit('plugin.slot.invoked', {
      'slotId': slot.id,
      'pluginId': slot.pluginId,
      'actionId': slot.actionId,
      'characterId': character.id,
      if (targetMessage != null) 'messageId': targetMessage.id,
      'payload': slot.payload,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已触发插件操作：${slot.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pack = state.activeTheme;

    LunaCharacter? character;
    for (final c in state.characters) {
      if (c.id == widget.characterId) {
        character = c;
        break;
      }
    }
    character ??= state.activeCharacter;

    if (character == null) {
      return Scaffold(
        backgroundColor: pack.bgPrimary,
        appBar: AppBar(title: const Text('对话')),
        body: const Center(child: Text('未找到该角色')),
      );
    }

    final char = character;
    final charAccent = LunaTheme.parseHexColor(char.extensions['luna_theme_accent']) ?? pack.accent;
    final messages = state.activeMessages;
    final isStreaming = state.isStreaming;
    final activeProfile = state.activeProfile;
    final missingKey = activeProfile == null || !activeProfile.hasApiKey;

    // Auto-scroll when messages arrive or streaming grows
    final streamLen = state.streamingContent.length + state.streamingReasoning.length;
    if (messages.length != _lastRenderedMsgCount || (isStreaming && streamLen != _lastStreamingLen)) {
      _lastRenderedMsgCount = messages.length;
      _lastStreamingLen = streamLen;
      _scrollToBottom(animated: true);
    }

    final toolbarSlots = state.getSlots(PluginSlotName.chatToolbar);
    final drawerSlots = state.getSlots(PluginSlotName.chatDrawer);
    final messageActionSlots = state.getSlots(PluginSlotName.messageActions);
    final autoCollapseReasoning = state.pluginManager.getPluginConfigValue<bool>(
      'luna.reasoning-fold',
      'autoCollapse',
      true,
    );

    final topPadding = MediaQuery.paddingOf(context).top;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Full-Screen 9:16 Portrait Background
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (_purePortraitMode) {
                    _togglePurePortrait();
                  } else if (_inputFocusNode.hasFocus) {
                    _inputFocusNode.unfocus();
                  } else {
                    _togglePurePortrait();
                  }
                },
                child: PortraitImage(
                  source: char.displayCover,
                  fallbackLabel: char.name,
                  heroTag: 'char_portrait_${char.id}',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.25),
                  accentColor: charAccent,
                ),
              ),
            ),

            // 2. Smooth Bottom-Heavy Gradient Scrim (fades subtly in Pure Portrait Mode)
            IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                opacity: _purePortraitMode ? 0.14 : 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.22, 0.48, 0.78, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.48),
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.34),
                        Colors.black.withValues(alpha: 0.72),
                        Colors.black.withValues(alpha: 0.90),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. Main Chat UI Layer (Fades out smoothly in Pure Portrait Mode)
            IgnorePointer(
              ignoring: _purePortraitMode,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                opacity: _purePortraitMode ? 0.0 : 1.0,
                child: Column(
                  children: [
                    // Translucent Top Header Bar
                    _buildTopHeader(
                      context: context,
                      char: char,
                      charAccent: charAccent,
                      activeProfile: activeProfile,
                      topPadding: topPadding,
                    ),

                    // Non-blocking API Key Hint or Error Banner
                    if ((_showApiKeyBanner || missingKey) && !_dismissedApiKeyHint)
                      _buildApiKeyBanner(pack, charAccent),

                    if (state.lastError != null && state.lastError!.isNotEmpty)
                      _buildErrorBanner(state),

                    // Message List
                    Expanded(
                      child: _loadingSession
                          ? Center(
                              child: CircularProgressIndicator(
                                color: charAccent,
                                strokeWidth: 2.4,
                              ),
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: () {
                                if (_inputFocusNode.hasFocus) {
                                  _inputFocusNode.unfocus();
                                } else {
                                  _togglePurePortrait();
                                }
                              },
                              child: ListView.builder(
                                controller: _scrollController,
                                physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                                padding: EdgeInsets.fromLTRB(
                                  14,
                                  // Leave airy space at top so character face shines on first load
                                  messages.length <= 2 ? screenHeight * 0.24 : 16,
                                  14,
                                  18,
                                ),
                                itemCount: messages.length + (isStreaming ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (isStreaming && index == messages.length) {
                                    return MessageBubble(
                                      display: _buildStreamingDisplay(state),
                                      themePack: pack,
                                      characterName: char.name,
                                      userName: state.activePersona.name,
                                      characterAccent: charAccent,
                                      isUser: false,
                                      isStreaming: true,
                                      autoCollapseReasoning: autoCollapseReasoning,
                                    );
                                  }

                                  final msg = messages[index];
                                  final depth = (messages.length - 1) - index;
                                  final display = state.processMessageForDisplay(msg, depth: depth);
                                  final isUser = msg.role == 'user';
                                  final isFirstGreeting = index == 0 &&
                                      !isUser &&
                                      (msg.extra['isGreeting'] == true || char.allGreetings.length > 1);
                                  final isLatestAssistant = !isUser &&
                                      index == messages.length - 1 &&
                                      msg.extra['isGreeting'] != true;

                                  return MessageBubble(
                                    key: ValueKey('${msg.id}_${msg.swipeId}'),
                                    message: msg,
                                    display: display,
                                    themePack: pack,
                                    characterName: char.name,
                                    userName: state.activePersona.name,
                                    characterAccent: charAccent,
                                    isUser: isUser,
                                    isFirstGreeting: isFirstGreeting,
                                    isLatestAssistant: isLatestAssistant,
                                    autoCollapseReasoning: autoCollapseReasoning,
                                    onSwipeLeft: () {
                                      HapticFeedback.selectionClick();
                                      if (isFirstGreeting) {
                                        state.switchGreeting(msg.swipeId - 1);
                                      } else {
                                        state.swipeMessage(msg.id, -1);
                                      }
                                    },
                                    onSwipeRight: () {
                                      HapticFeedback.selectionClick();
                                      if (isFirstGreeting) {
                                        state.switchGreeting(msg.swipeId + 1);
                                      } else {
                                        state.swipeMessage(msg.id, 1);
                                      }
                                    },
                                    onRegenerate: isLatestAssistant
                                        ? () {
                                            HapticFeedback.lightImpact();
                                            state.regenerateLastResponse();
                                          }
                                        : null,
                                    onOpenMenu: () => showMessageActionsSheet(
                                      context: context,
                                      message: msg,
                                      isLatestAssistant: isLatestAssistant,
                                      pluginSlots: messageActionSlots,
                                      onPluginAction: (slot, targetMsg) => _handlePluginSlotTap(
                                        slot,
                                        state,
                                        char,
                                        targetMessage: targetMsg,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),

                    // Bottom Plugin Toolbar + Frosted Input Bar
                    AnimatedPadding(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.only(bottom: keyboardInset),
                      child: _buildBottomComposer(
                        context: context,
                        state: state,
                        char: char,
                        pack: pack,
                        charAccent: charAccent,
                        toolbarSlots: toolbarSlots,
                        drawerSlots: drawerSlots,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Minimal Pure Portrait Mode Overlay (Tap anywhere to restore)
            if (_purePortraitMode)
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + 24,
                child: IgnorePointer(
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_rounded, size: 15, color: charAccent),
                              const SizedBox(width: 7),
                              Text(
                                '纯享立绘模式 · 轻触屏幕返回对话',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader({
    required BuildContext context,
    required LunaCharacter char,
    required Color charAccent,
    required ConnectionProfile? activeProfile,
    required double topPadding,
  }) {
    final hasKey = activeProfile != null && activeProfile.hasApiKey;
    final profileLabel = activeProfile != null
        ? (activeProfile.model.isNotEmpty ? activeProfile.model : activeProfile.name)
        : '未配置模型';

    return Padding(
      padding: EdgeInsets.fromLTRB(12, topPadding + 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GlassIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconSize: 18,
                size: 38,
                tooltip: '返回',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => showCharacterInfoSheet(context: context, character: char),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              char.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                                shadows: [Shadow(color: Color(0xAA000000), blurRadius: 8)],
                              ),
                            ),
                          ),
                          if (char.category != null && char.category!.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: charAccent.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: charAccent.withValues(alpha: 0.55)),
                              ),
                              child: Text(
                                char.category!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (char.tagline != null && char.tagline!.isNotEmpty)
                        Text(
                          char.tagline!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 11.5,
                            shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 6)],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.account_tree_rounded,
                iconSize: 18,
                size: 36,
                tooltip: '对话篇章与分支',
                onPressed: () => showSessionBranchSheet(context: context, character: char),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.info_outline_rounded,
                iconSize: 18,
                size: 36,
                tooltip: '角色档案与世界书',
                onPressed: () => showCharacterInfoSheet(context: context, character: char),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.visibility_outlined,
                iconSize: 18,
                size: 36,
                tooltip: '纯享立绘模式',
                onPressed: _togglePurePortrait,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Quick API Connection Profile Switcher Pill
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 48),
              child: GestureDetector(
                onTap: () => showApiQuickSwitcherSheet(
                  context: context,
                  onOpenApiSettings: _openApiSettings,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: hasKey
                              ? Colors.white.withValues(alpha: 0.18)
                              : const Color(0x99FBBF24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasKey
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFFFBBF24),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 190),
                            child: Text(
                              profileLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.2,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 15,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeyBanner(ThemePack pack, Color charAccent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xCC2A1E0A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x88FBBF24)),
            ),
            child: Row(
              children: [
                const Icon(Icons.key_rounded, size: 17, color: Color(0xFFFBBF24)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '尚未填写 API Key，配置 DeepSeek / OpenAI 等密钥即可对话',
                    style: TextStyle(fontSize: 12, color: Colors.white, height: 1.35),
                  ),
                ),
                TextButton(
                  onPressed: _openApiSettings,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFDE68A),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('去配置', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
                InkWell(
                  onTap: () => setState(() {
                    _dismissedApiKeyHint = true;
                    _showApiKeyBanner = false;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.close_rounded, size: 15, color: Colors.white.withValues(alpha: 0.65)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xD93B0F1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, size: 17, color: Color(0xFFFCA5A5)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.lastError!,
                style: const TextStyle(fontSize: 12, color: Colors.white),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            InkWell(
              onTap: state.clearError,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.close_rounded, size: 15, color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomComposer({
    required BuildContext context,
    required AppState state,
    required LunaCharacter char,
    required ThemePack pack,
    required Color charAccent,
    required List<PluginSlotRegistration> toolbarSlots,
    required List<PluginSlotRegistration> drawerSlots,
  }) {
    final allQuickSlots = [...toolbarSlots, ...drawerSlots];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allQuickSlots.length + 2,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  if (idx == 0) {
                    return ActionChip(
                      avatar: Icon(
                        Icons.tune_rounded,
                        color: charAccent,
                        size: 16,
                      ),
                      label: const Text(
                        '预设',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      backgroundColor: Colors.black.withValues(alpha: 0.44),
                      onPressed:
                          state.isStreaming || state.activeSession == null
                          ? null
                          : () => showChatPresets(
                              context,
                              draftText: _inputController.text,
                            ),
                    );
                  }
                  if (idx == 1) {
                    final session = state.activeSession;
                    return ActionChip(
                      label: Text(
                        '字数 · ${session?.wordRange?.label ?? "跟随预设"}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: Colors.black.withValues(alpha: 0.44),
                      onPressed: session == null || state.isStreaming
                          ? null
                          : () async {
                              final choice =
                                  await showDialog<({WordRange? value})>(
                                    context: context,
                                    builder: (_) => WordRangeDialog(
                                      initial: session.wordRange,
                                      maxTokens: state.activePreset.maxTokens,
                                    ),
                                  );
                              if (choice == null || !context.mounted) return;
                              try {
                                await state.setWordRange(
                                  session.id,
                                  choice.value,
                                );
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('字数设置保存失败：$e')),
                                  );
                                }
                              }
                            },
                    );
                  }
                  final slot = allQuickSlots[idx - 2];
                  final isInsp = slot.pluginId == 'luna.reply-inspiration';
                  final isMem = slot.pluginId == 'luna.story-memory';
                  final memCount = isMem
                      ? state
                            .memoriesForCharacter(char.id)
                            .where((m) => m.enabled)
                            .length
                      : 0;

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Material(
                          color: Colors.black.withValues(alpha: 0.44),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => _handlePluginSlotTap(slot, state, char),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: (isInsp || isMem)
                                      ? charAccent.withValues(alpha: 0.42)
                                      : Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    resolvePluginSlotIcon(slot.icon),
                                    size: 14,
                                    color: (isInsp || isMem)
                                        ? charAccent
                                        : Colors.white.withValues(alpha: 0.86),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isMem && memCount > 0 ? '${slot.title} ($memCount)' : slot.title,
                                    style: TextStyle(
                                      fontSize: 11.8,
                                      color: Colors.white.withValues(alpha: 0.92),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),

            // Frosted Glass Input Field + Send / Stop Button
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: pack.glassBlur.clamp(10.0, 24.0),
                  sigmaY: pack.glassBlur.clamp(10.0, 24.0),
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.56),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          focusNode: _inputFocusNode,
                          minLines: 1,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.8,
                            height: 1.4,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                            hintText: '对 ${char.name} 说点什么… (可用 *动作*)',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.48),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (state.isStreaming)
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            state.cancelGeneration();
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.redAccent.withValues(alpha: 0.88),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.redAccent.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.stop_rounded, color: Colors.white, size: 22),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () => _handleSendText(_inputController.text),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [charAccent, pack.accentSecondary],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: charAccent.withValues(alpha: 0.42),
                                  blurRadius: 12,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
