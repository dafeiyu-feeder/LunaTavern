import '../models/reading.dart';
import '../widgets/chat/reading_editor.dart';

import 'dart:ui';

import '../models/story_text.dart';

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
  final _drafts = <String?, TextEditingController>{};
  TextEditingController get _inputController =>
      _drafts.putIfAbsent(_session, TextEditingController.new);
  AppState? _owner;
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  static const _display = OptionalMethodChannel('luna/display');
  bool _immersive = false,
      _peek = false,
      _follow = true,
      _pending = false,
      _reduced = false;
  int _late = 0, _frames = 0, _stable = 0;
  Reading _reading = const Reading();
  String? _session;
  int _revision = -1;
  final _history = <int, Widget>{};
  Object? _historyKey;
  void _timings(List<FrameTiming> timings) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final hz = View.of(context).display.refreshRate;
    final budget = 1000000 / (hz > 0 ? hz : 60);
    for (final t in timings) {
      if (t.buildDuration.inMicroseconds > budget ||
          t.rasterDuration.inMicroseconds > budget) {
        _late++;
      }
      if (++_frames < 60) continue;
      if (_late >= 10) {
        _stable = 0;
        if (!_reduced) setState(() => _reduced = true);
      } else if (_late <= 2) {
        if (++_stable >= 6 && _reduced) setState(() => _reduced = false);
      } else {
        _stable = 0;
      }
      _frames = _late = 0;
    }
  }

  void _insert(Pair pair) {
    final value = _inputController.value;
    final s = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final (a, b) = pair;
    if (s.isCollapsed && value.text.startsWith(b, s.start)) {
      _inputController.selection = TextSelection.collapsed(
        offset: s.start + b.length,
      );
    } else {
      final next = value.text.replaceRange(
        s.start,
        s.end,
        a + s.textInside(value.text) + b,
      );
      _inputController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: s.end + a.length),
      );
    }
    _inputFocusNode.requestFocus();
  }

  Future<void> _symbols() async {
    final pair = await showModalBottomSheet<Pair>(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Wrap(
            spacing: 8,
            children: [
              for (final p in _reading.quick)
                ActionChip(
                  label: Text(p.$1 + p.$2),
                  onPressed: () => Navigator.pop(ctx, p),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && pair != null) _insert(pair);
  }

  void _toggleReading() {
    _inputFocusNode.unfocus();
    setState(() => _immersive = !_immersive);
    if (_follow) _scrollToBottom(animated: false);
  }

  Widget _chrome(Widget child) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 160),
    child: _immersive ? const SizedBox.shrink() : child,
  );
  bool _purePortraitMode = false;
  bool _loadingSession = true;
  bool _showApiKeyBanner = false;
  bool _dismissedApiKeyHint = false;
  int _lastRenderedMsgCount = 0;
  int _lastStreamingLen = 0;

  @override
  void initState() {
    super.initState();
    _display.invokeMethod<void>('chat', true);
    WidgetsBinding.instance.addTimingsCallback(_timings);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initChat());
  }

  Future<void> _initChat() async {
    if (!mounted) return;
    final state = context.read<AppState>();
    _owner = state;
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
    WidgetsBinding.instance.removeTimingsCallback(_timings);
    _display.invokeMethod<void>('chat', false);
    _owner?.leaveSuggestions(_session);
    for (final draft in _drafts.values) {
      draft.dispose();
    }
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_follow || _pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!mounted || !_follow || !_scrollController.hasClients) return;
      final target = _scrollController.position.minScrollExtent;
      if (_scrollController.offset == target) return;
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
    if (_loadingSession || text.isEmpty) return;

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
          action: SnackBarAction(label: '去配置', onPressed: _openApiSettings),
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

    if (state.pluginManager.isEnabled('luna.reasoning-fold') &&
        text.isNotEmpty) {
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

    text = storyText(text);

    return ProcessedMessageDisplay(
      text: text,
      reasoning: reasoning,
      reasoningClosed: closed,
    );
  }

  Future<void> _insertSuggestion(AppState state, String text) async {
    final revision = state.suggestionRevision;
    final controller = _inputController;
    final before = controller.value;
    if (before.text.isNotEmpty) {
      final insert = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const Text('保留已有草稿'),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('在光标处插入'),
            ),
          ],
        ),
      );
      if (!mounted ||
          insert != true ||
          controller != _inputController ||
          controller.value != before) {
        return;
      }
    }
    if (revision != state.suggestionRevision ||
        !state.replySuggestions.contains(text)) {
      return;
    }
    final offset = before.selection.isValid
        ? before.selection.end
        : before.text.length;
    controller.value = TextEditingValue(
      text: before.text.replaceRange(offset, offset, text),
      selection: TextSelection.collapsed(offset: offset + text.length),
    );
    state.clearReplySuggestions();
    _inputFocusNode.requestFocus();
  }

  void _handlePluginSlotTap(
    PluginSlotRegistration slot,
    AppState state,
    LunaCharacter character, {
    ChatMessage? targetMessage,
  }) {
    if (slot.actionId == 'generate_reply_inspiration' ||
        slot.pluginId == 'luna.reply-inspiration') {
      state.generateReplySuggestions();
      return;
    }

    if (slot.actionId == 'open_story_memory' ||
        slot.pluginId == 'luna.story-memory') {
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('已填入插件指令「${slot.title}」')));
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('已触发插件操作：${slot.title}')));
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
    final charAccent =
        LunaTheme.parseHexColor(char.extensions['luna_theme_accent']) ??
        pack.accent;
    final session = state.activeSession?.id ?? '';
    if (_session != session || _revision != state.readingRevision) {
      if (_session != session) {
        _follow = true;
        _lastRenderedMsgCount = -1;
      }
      _session = session;
      _revision = state.readingRevision;
      _reading = state.reading.resolve(session);
    }
    final blur = _reduced ? 0.0 : _reading.number('background');
    final history = state.activeMessages;
    final replacing = state.regeneratingMessageId;
    final messages = replacing == null
        ? history
        : history.where((m) => m.id != replacing).toList();
    final isStreaming = !_loadingSession && state.isStreaming;
    final historyKey = (
      session,
      _reading,
      _reduced,
      pack,
      state.activePersona,
      char,
      messages.length,
      isStreaming,
    );
    if (!isStreaming || historyKey != _historyKey) {
      _history.clear();
      _historyKey = historyKey;
    }
    final activeProfile = state.activeProfile;
    final missingKey = activeProfile == null || !activeProfile.hasApiKey;

    // Auto-scroll when messages arrive or streaming grows
    final streamLen =
        state.streamingContent.length + state.streamingReasoning.length;
    if (messages.length != _lastRenderedMsgCount ||
        (isStreaming && streamLen != _lastStreamingLen)) {
      _lastRenderedMsgCount = messages.length;
      _lastStreamingLen = streamLen;
      _scrollToBottom(animated: false);
    }

    final toolbarSlots = state.getSlots(PluginSlotName.chatToolbar);
    final drawerSlots = state.getSlots(PluginSlotName.chatDrawer);
    final messageActionSlots = state.getSlots(PluginSlotName.messageActions);
    final autoCollapseReasoning = state.pluginManager
        .getPluginConfigValue<bool>(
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
                child: RepaintBoundary(
                  child: ImageFiltered(
                    enabled: blur > 0,
                    imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                    child: PortraitImage(
                      source: char.displayCover,
                      fallbackLabel: char.name,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.25),
                      accentColor: charAccent,
                    ),
                  ),
                ),
              ),
            ),

            IgnorePointer(
              child: ColoredBox(
                color: Colors.black.withValues(
                  alpha: 1 - _reading.number('light') / 100,
                ),
              ),
            ),
            // 2. Smooth Bottom-Heavy Gradient Scrim (fades subtly in Pure Portrait Mode)
            IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                opacity: _purePortraitMode || _peek ? 0.14 : 1.0,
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
                opacity: _purePortraitMode || _peek ? 0.0 : 1.0,
                child: Column(
                  children: [
                    // Translucent Top Header Bar
                    _chrome(
                      _buildTopHeader(
                        context: context,
                        char: char,
                        charAccent: charAccent,
                        activeProfile: activeProfile,
                        topPadding: topPadding,
                      ),
                    ),

                    // Non-blocking API Key Hint or Error Banner
                    if (!_immersive &&
                        (_showApiKeyBanner || missingKey) &&
                        !_dismissedApiKeyHint)
                      _buildApiKeyBanner(pack, charAccent),

                    if (!_immersive &&
                        state.lastError != null &&
                        state.lastError!.isNotEmpty)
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
                              onTap: _inputFocusNode.unfocus,
                              onDoubleTap: _toggleReading,
                              onLongPressStart: (_) =>
                                  setState(() => _peek = true),
                              onLongPressEnd: (_) =>
                                  setState(() => _peek = false),
                              onLongPressCancel: () {
                                if (_peek) setState(() => _peek = false);
                              },
                              child:
                                  NotificationListener<
                                    ScrollUpdateNotification
                                  >(
                                    onNotification: (n) {
                                      if (n.depth == 0 &&
                                          n.dragDetails != null &&
                                          n.metrics.axis == Axis.vertical) {
                                        final follow =
                                            n.metrics.extentBefore < 4;
                                        if (follow != _follow) {
                                          setState(() => _follow = follow);
                                        }
                                      }
                                      return false;
                                    },
                                    child: ListView.builder(
                                      reverse: true,
                                      controller: _scrollController,
                                      physics: const BouncingScrollPhysics(
                                        parent: AlwaysScrollableScrollPhysics(),
                                      ),
                                      padding: EdgeInsets.fromLTRB(
                                        14,
                                        // Leave airy space at top so character face shines on first load
                                        messages.length <= 2
                                            ? screenHeight * 0.24
                                            : 16,
                                        14,
                                        18,
                                      ),
                                      itemCount:
                                          messages.length +
                                          (isStreaming ? 1 : 0),
                                      itemBuilder: (context, slot) {
                                        // Slot zero is the live reply or newest message.
                                        final index =
                                            messages.length -
                                            (isStreaming ? 0 : 1) -
                                            slot;
                                        if (isStreaming && slot == 0) {
                                          return MessageBubble(
                                            key: const ValueKey('stream'),
                                            reading: _reading,
                                            reduced: _reduced,
                                            avatar: char.displayCover,
                                            display: _buildStreamingDisplay(
                                              state,
                                            ),
                                            themePack: pack,
                                            characterName: char.name,
                                            userName: state.activePersona.name,
                                            characterAccent: charAccent,
                                            isUser: false,
                                            isStreaming: true,
                                            autoCollapseReasoning:
                                                autoCollapseReasoning,
                                          );
                                        }

                                        final msg = messages[index];
                                        final cached = _history[index];
                                        if (isStreaming &&
                                            cached is MessageBubble &&
                                            cached.message == msg) {
                                          return cached;
                                        }

                                        final depth =
                                            (messages.length - 1) - index;
                                        final display = state
                                            .processMessageForDisplay(
                                              msg,
                                              depth: depth,
                                            );
                                        final isUser = msg.role == 'user';
                                        final isFirstGreeting =
                                            index == 0 &&
                                            !isUser &&
                                            (msg.extra['isGreeting'] == true ||
                                                char.allGreetings.length > 1);
                                        final isLatestAssistant =
                                            !isUser &&
                                            index == messages.length - 1 &&
                                            msg.extra['isGreeting'] != true;

                                        if (_history.length >= 48) {
                                          _history.remove(_history.keys.first);
                                        }
                                        return _history[index] = MessageBubble(
                                          key: ValueKey(
                                            '${msg.id}_${msg.swipeId}',
                                          ),
                                          reading: _reading,
                                          reduced: _reduced,
                                          avatar: isUser
                                              ? (state.activePersona.avatar ??
                                                    '')
                                              : char.displayCover,
                                          message: msg,
                                          display: display,
                                          themePack: pack,
                                          characterName: char.name,
                                          userName: state.activePersona.name,
                                          characterAccent: charAccent,
                                          isUser: isUser,
                                          isFirstGreeting: isFirstGreeting,
                                          isLatestAssistant: isLatestAssistant,
                                          autoCollapseReasoning:
                                              autoCollapseReasoning,
                                          onSwipeLeft: () {
                                            HapticFeedback.selectionClick();
                                            if (isFirstGreeting) {
                                              state.switchGreeting(
                                                msg.swipeId - 1,
                                              );
                                            } else {
                                              state.swipeMessage(msg.id, -1);
                                            }
                                          },
                                          onSwipeRight: () {
                                            HapticFeedback.selectionClick();
                                            if (isFirstGreeting) {
                                              state.switchGreeting(
                                                msg.swipeId + 1,
                                              );
                                            } else {
                                              state.swipeMessage(msg.id, 1);
                                            }
                                          },
                                          onRegenerate: isLatestAssistant
                                              ? () {
                                                  HapticFeedback.lightImpact();
                                                  state
                                                      .regenerateLastResponse();
                                                }
                                              : null,
                                          onOpenMenu: () =>
                                              showMessageActionsSheet(
                                                context: context,
                                                message: msg,
                                                isLatestAssistant:
                                                    isLatestAssistant,
                                                pluginSlots: messageActionSlots,
                                                onPluginAction:
                                                    (slot, targetMsg) =>
                                                        _handlePluginSlotTap(
                                                          slot,
                                                          state,
                                                          char,
                                                          targetMessage:
                                                              targetMsg,
                                                        ),
                                              ),
                                        );
                                      },
                                    ),
                                  ),
                            ),
                    ),
                    if (!_follow)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 14, bottom: 6),
                          child: FilledButton.tonalIcon(
                            icon: const Icon(Icons.arrow_downward, size: 16),
                            label: const Text('回到底部'),
                            onPressed: () {
                              setState(() => _follow = true);
                              _scrollToBottom(animated: false);
                            },
                          ),
                        ),
                      ),
                    // Bottom Plugin Toolbar + Frosted Input Bar
                    _chrome(
                      Padding(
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
                        enabled: !_reduced,
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.visibility_rounded,
                                size: 15,
                                color: charAccent,
                              ),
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
        ? (activeProfile.model.isNotEmpty
              ? activeProfile.model
              : activeProfile.name)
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
                  onTap: () =>
                      showCharacterInfoSheet(context: context, character: char),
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
                                shadows: [
                                  Shadow(
                                    color: Color(0xAA000000),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (char.category != null &&
                              char.category!.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: charAccent.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: charAccent.withValues(alpha: 0.55),
                                ),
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
                            shadows: const [
                              Shadow(color: Color(0xAA000000), blurRadius: 6),
                            ],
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
                onPressed: () =>
                    showSessionBranchSheet(context: context, character: char),
              ),
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.text_fields_rounded,
                iconSize: 18,
                size: 36,
                tooltip: '阅读设置',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReadingEditor(
                      context.read<AppState>(),
                      _session ?? '',
                      context.read<AppState>().activeTheme.isDark,
                    ),
                  ),
                ),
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
                    enabled: !_reduced,
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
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
          enabled: !_reduced,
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
                const Icon(
                  Icons.key_rounded,
                  size: 17,
                  color: Color(0xFFFBBF24),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '尚未填写 API Key，配置 DeepSeek / OpenAI 等密钥即可对话',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _openApiSettings,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFDE68A),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '去配置',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() {
                    _dismissedApiKeyHint = true;
                    _showApiKeyBanner = false;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 15,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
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
            const Icon(
              Icons.error_outline_rounded,
              size: 17,
              color: Color(0xFFFCA5A5),
            ),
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
                child: Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: Colors.white70,
                ),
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
    final allQuickSlots = [...toolbarSlots, ...drawerSlots]
        .where(
          (slot) =>
              slot.pluginId != 'luna.reply-inspiration' || state.actionsEnabled,
        )
        .toList();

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
                        '篇幅 · ${(session?.wordRange ?? state.activePreset.defaultRange)?.label ?? "跟随"}',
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
                                      preset: state.activePreset,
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
                                    SnackBar(content: Text('篇幅设置保存失败：$e')),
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
                      enabled: !_reduced,
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.44),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap:
                              isInsp &&
                                  (state.isStreaming ||
                                      state.isGeneratingSuggestions)
                              ? null
                              : () => _handlePluginSlotTap(slot, state, char),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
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
                                  isMem && memCount > 0
                                      ? '${slot.title} ($memCount)'
                                      : slot.title,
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

            if (state.actionsEnabled &&
                (state.isGeneratingSuggestions ||
                    state.suggestionError != null ||
                    state.replySuggestions.isNotEmpty))
              Material(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .22,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                state.suggestionError ??
                                    (state.isGeneratingSuggestions
                                        ? '正在获取建议…'
                                        : '行动建议'),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            if (!state.isGeneratingSuggestions)
                              TextButton(
                                onPressed: state.generateReplySuggestions,
                                child: Text(
                                  state.suggestionError == null ? '换一组' : '重试',
                                ),
                              ),
                            IconButton(
                              tooltip: '关闭建议',
                              onPressed: state.clearReplySuggestions,
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        for (final text in state.replySuggestions)
                          ListTile(
                            title: Text(
                              text,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: const Text(
                              '填入编辑',
                              style: TextStyle(color: Colors.white70),
                            ),
                            onTap: () => _insertSuggestion(state, text),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            // Frosted Glass Input Field + Send / Stop Button
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                enabled: !_reduced,
                filter: ImageFilter.blur(
                  sigmaX: pack.glassBlur.clamp(10.0, 24.0),
                  sigmaY: pack.glassBlur.clamp(10.0, 24.0),
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.56),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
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
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                            hintText: '输入消息…',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.48),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextFieldTapRegion(
                        child: IconButton(
                          tooltip: '插入符号 · 长按选择',
                          onPressed: () => _insert(_reading.quick.first),
                          onLongPress: _symbols,
                          icon: Text(
                            _reading.quick.first.$1 + _reading.quick.first.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      if (!_loadingSession && state.isStreaming)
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
                                  color: Colors.redAccent.withValues(
                                    alpha: 0.4,
                                  ),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.stop_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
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
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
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
