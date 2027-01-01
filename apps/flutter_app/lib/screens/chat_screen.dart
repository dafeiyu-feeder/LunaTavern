import '../models/reading.dart';
import '../theme/luna_motion.dart';
import '../widgets/chat/avg_stage_view.dart';
import '../widgets/chat/reading_editor.dart';
import '../widgets/chat/story_chrome.dart';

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
import '../widgets/profile/connection_profiles_screen.dart';

/// Full-screen portrait chat and continuous story reader.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.characterId,
    this.sessionId,
    this.initialMessage,
    this.createNew = false,
  });

  final String characterId;
  final String? sessionId;
  final String? initialMessage;
  final bool createNew;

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
      _reduced = false,
      _fastScrolling = false,
      _avgMode = false,
      _selectingBonds = false;
  final Set<String> _selectedMessageIds = <String>{};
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
    duration: LunaMotion.panelExit,
    child: _immersive ? const SizedBox.shrink() : child,
  );
  bool _purePortraitMode = false;
  bool _loadingSession = true;
  String? _expandedGreeting;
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
    final requested = widget.sessionId;
    late final String target;
    try {
      if (requested != null) {
        if (!state.sessions.any(
          (s) => s.id == requested && s.characterId == widget.characterId,
        )) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('找不到这个篇章，请重新选择')));
          Navigator.pop(context);
          return;
        }
        await state.selectSession(requested);
        target = requested;
      } else {
        final session = await state.openCharacterChat(
          widget.characterId,
          createNew: widget.createNew,
        );
        target = session.id;
      }
    } finally {
      if (mounted) {
        setState(() => _loadingSession = false);
        _scrollToBottom(animated: false);
      }
    }

    final initial = widget.initialMessage?.trim();
    if (mounted &&
        initial != null &&
        initial.isNotEmpty &&
        state.activeSession?.id == target) {
      // The initial load can complete before the next build binds the draft.
      final draft = _drafts.putIfAbsent(target, TextEditingController.new);
      draft.value = TextEditingValue(
        text: initial,
        selection: TextSelection.collapsed(offset: initial.length),
      );
      if (!state.isStreaming) await _handleSendText(initial, draft: draft);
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
    _inputFocusNode.unfocus();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ConnectionProfilesScreen()));
  }

  Future<void> _handleSendText(
    String rawText, {
    TextEditingController? draft,
  }) async {
    final text = rawText.trim();
    if (_loadingSession || text.isEmpty) return;

    final state = context.read<AppState>();
    if (state.isStreaming) return;

    // Support Xingye-style `/旁白 <content>` or `/narration <content>` slash command.
    final narrationMatch = RegExp(
      r'^/(?:旁白|narration)(?:!)?(?:\s+([\s\S]+))?$',
      caseSensitive: false,
    ).firstMatch(text);
    if (narrationMatch != null) {
      final silent =
          text.startsWith('/旁白!') ||
          text.toLowerCase().startsWith('/narration!');
      final body = (narrationMatch.group(1) ?? '').trim();
      if (body.isEmpty) {
        await _openNarrationDialog(state);
        return;
      }
      (draft ?? _inputController).clear();
      _follow = true;
      HapticFeedback.selectionClick();
      _scrollToBottom();
      await state.sendNarration(body, triggerReply: !silent);
      _scrollToBottom();
      return;
    }

    final profile = state.activeProfile;
    if (profile == null || !profile.hasApiKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('尚未配置 API Key，配置后即可开始沉浸对话'),
          action: SnackBarAction(label: '去配置', onPressed: _openApiSettings),
        ),
      );
      return;
    }

    (draft ?? _inputController).clear();
    _follow = true;
    HapticFeedback.selectionClick();
    _scrollToBottom();
    await state.sendMessage(text);
    _scrollToBottom();
  }

  Future<void> _openNarrationDialog(AppState state) async {
    final ctrl = TextEditingController();
    bool triggerReply = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (dCtx, setDialogState) => AlertDialog(
          title: const Text('插入剧情旁白 (/旁白)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: '例如：三天后的雨夜，港口灯塔熄灭了最后一盏灯。',
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('插入后让角色立即接续演绎'),
                  value: triggerReply,
                  onChanged: (v) => setDialogState(() => triggerReply = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dCtx, true),
              child: const Text('插入旁白'),
            ),
          ],
        ),
      ),
    );
    final text = ctrl.text.trim();
    ctrl.dispose();
    if (ok == true && text.isNotEmpty && mounted) {
      _follow = true;
      await state.sendNarration(text, triggerReply: triggerReply);
      _scrollToBottom();
    }
  }

  void _startBondSelection([String? initialMessageId]) {
    _inputFocusNode.unfocus();
    setState(() {
      _avgMode = false;
      _selectingBonds = true;
      _selectedMessageIds.clear();
      if (initialMessageId != null) {
        _selectedMessageIds.add(initialMessageId);
      }
    });
  }

  void _cancelBondSelection() {
    setState(() {
      _selectingBonds = false;
      _selectedMessageIds.clear();
    });
  }

  void _toggleBondSelection(String messageId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedMessageIds.contains(messageId)) {
        _selectedMessageIds.remove(messageId);
      } else {
        _selectedMessageIds.add(messageId);
      }
    });
  }

  Future<void> _confirmEventBond(
    LunaCharacter char,
    List<ChatMessage> allMessages,
  ) async {
    final chosen = allMessages
        .where((m) => _selectedMessageIds.contains(m.id))
        .toList();
    if (chosen.isEmpty) return;
    final saved = await showEventBondSheet(
      context: context,
      character: char,
      selectedMessages: chosen,
    );
    if (!mounted) return;
    if (saved) {
      _cancelBondSelection();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已沉淀为永久「事件羁绊」')));
    }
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
        _expandedGreeting = null;
        _selectingBonds = false;
        _selectedMessageIds.clear();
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
      _fastScrolling,
      _selectingBonds,
      _selectedMessageIds.length,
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
    final opening =
        !isStreaming &&
        (messages.isEmpty ||
            (messages.length == 1 &&
                messages.first.extra['isGreeting'] == true));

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

    final media = MediaQuery.of(context);
    final topPadding = media.padding.top;
    final keyboardInset = media.viewInsets.bottom;
    final available =
        media.size.height - keyboardInset - media.padding.vertical;
    final isShort = available < 300;
    final showIntro = opening && !_immersive && keyboardInset == 0;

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
            // Keep the centre portrait untouched; Xingye 133dp top scrim + MaoBox dual bottom scrim.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topPadding + 133,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: LunaMotion.adapt(
                    context,
                    LunaMotion.panelEnter,
                    reduced: _reduced,
                  ),
                  opacity: _purePortraitMode || _peek || _immersive ? 0 : 1,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xCC000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: keyboardInset),
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: LunaMotion.adapt(
                    context,
                    LunaMotion.drawerDuration,
                    reduced: _reduced,
                  ),
                  opacity: _purePortraitMode || _peek || _immersive ? 0 : 1,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, .58, .76, .88, 1],
                        colors: [
                          Color(0x00090c16),
                          Color(0x00090c16),
                          Color(0x49090c16),
                          Color(0xb40d1323),
                          Color(0xe5121928),
                        ],
                      ),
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
                    if (isShort)
                      SizedBox(height: topPadding)
                    else
                      _chrome(_buildTopHeader(activeProfile, topPadding)),

                    if (!_immersive &&
                        state.lastError != null &&
                        state.lastError!.isNotEmpty)
                      _buildErrorBanner(state),

                    // Message List (IM) <-> AVG Visual Novel Stage (500ms pure opacity cross-fade)
                    Expanded(
                      child: _loadingSession
                          ? Center(
                              child: CircularProgressIndicator(
                                color: charAccent,
                                strokeWidth: 2.4,
                              ),
                            )
                          : AnimatedSwitcher(
                              duration: LunaMotion.adapt(
                                context,
                                LunaMotion.avgCrossFade,
                                reduced: _reduced,
                              ),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: _avgMode && !_selectingBonds
                                  ? AvgStageView(
                                      key: const ValueKey('avg_stage'),
                                      messages: messages,
                                      isStreaming: isStreaming,
                                      streamingDisplay: isStreaming
                                          ? _buildStreamingDisplay(state)
                                          : null,
                                      processMessage: (msg, depth) =>
                                          state.processMessageForDisplay(
                                            msg,
                                            depth: depth,
                                          ),
                                      reading: _reading,
                                      reduced: _reduced,
                                      themePack: pack,
                                      character: char,
                                      userName: state.activePersona.name,
                                      characterAccent: charAccent,
                                      onExitAvg: () =>
                                          setState(() => _avgMode = false),
                                      onRegenerate: () {
                                        HapticFeedback.lightImpact();
                                        state.regenerateLastResponse();
                                      },
                                      onDirectedRegenerate: () async {
                                        HapticFeedback.lightImpact();
                                        final directive =
                                            await showDirectedRerollDialog(
                                              context: context,
                                              characterName: char.name,
                                            );
                                        if (directive != null &&
                                            directive.trim().isNotEmpty &&
                                            context.mounted) {
                                          await state.regenerateLastResponse(
                                            directive: directive,
                                          );
                                        }
                                      },
                                      onContinue: () {
                                        HapticFeedback.lightImpact();
                                        state.continueLastResponse();
                                      },
                                      onEdit: (msg) => showEditMessageDialog(
                                        context,
                                        state,
                                        msg,
                                      ),
                                      onSwipe: (msg, delta) {
                                        HapticFeedback.selectionClick();
                                        if (msg.extra['isGreeting'] == true) {
                                          state.switchGreeting(
                                            msg.swipeId + delta,
                                          );
                                        } else {
                                          state.swipeMessage(msg.id, delta);
                                        }
                                      },
                                    )
                                  : GestureDetector(
                                      key: const ValueKey('im_list'),
                                      behavior: HitTestBehavior.translucent,
                                      onTap: _inputFocusNode.unfocus,
                                      onDoubleTap: _toggleReading,
                                      onLongPressStart: (_) =>
                                          setState(() => _peek = true),
                                      onLongPressEnd: (_) =>
                                          setState(() => _peek = false),
                                      onLongPressCancel: () {
                                        if (_peek) {
                                          setState(() => _peek = false);
                                        }
                                      },
                                      child: NotificationListener<ScrollNotification>(
                                        onNotification: (n) {
                                          if (n.depth == 0 &&
                                              n.metrics.axis == Axis.vertical) {
                                            if (n is ScrollUpdateNotification &&
                                                n.dragDetails != null) {
                                              final follow =
                                                  n.metrics.extentBefore < 4;
                                              if (follow != _follow) {
                                                setState(
                                                  () => _follow = follow,
                                                );
                                              }
                                            }
                                            if (n is ScrollUpdateNotification) {
                                              final fast =
                                                  (n.scrollDelta?.abs() ?? 0) >
                                                  36;
                                              if (fast && !_fastScrolling) {
                                                setState(
                                                  () => _fastScrolling = true,
                                                );
                                              }
                                            } else if (n
                                                    is ScrollEndNotification &&
                                                _fastScrolling) {
                                              setState(
                                                () => _fastScrolling = false,
                                              );
                                            }
                                          }
                                          return false;
                                        },
                                        child: ListView.builder(
                                          reverse: true,
                                          controller: _scrollController,
                                          physics: const BouncingScrollPhysics(
                                            parent:
                                                AlwaysScrollableScrollPhysics(),
                                          ),
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            12,
                                            12,
                                            9,
                                          ),
                                          itemCount:
                                              messages.length +
                                              (isStreaming ? 1 : 0) +
                                              (showIntro ? 1 : 0),
                                          itemBuilder: (context, slot) {
                                            if (showIntro &&
                                                slot == messages.length) {
                                              return StoryIntro(
                                                character: char,
                                                onOpen: () =>
                                                    showCharacterInfoSheet(
                                                      context: context,
                                                      character: char,
                                                    ),
                                              );
                                            }
                                            // Slot zero is the live reply or newest message.
                                            final index =
                                                messages.length -
                                                (isStreaming ? 0 : 1) -
                                                slot;
                                            if (isStreaming && slot == 0) {
                                              return MessageBubble(
                                                key: const ValueKey('stream'),
                                                reading: _reading,
                                                reduced:
                                                    _reduced || _fastScrolling,
                                                avatar: char.displayCover,
                                                display: _buildStreamingDisplay(
                                                  state,
                                                ),
                                                themePack: pack,
                                                characterName: char.name,
                                                userName:
                                                    state.activePersona.name,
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
                                                (msg.extra['isGreeting'] ==
                                                        true ||
                                                    char.allGreetings.length >
                                                        1);
                                            final isLatestAssistant =
                                                !isUser &&
                                                !msg.isNarration &&
                                                index == messages.length - 1 &&
                                                msg.extra['isGreeting'] != true;

                                            if (_history.length >= 48) {
                                              _history.remove(
                                                _history.keys.first,
                                              );
                                            }
                                            return _history[index] = MessageBubble(
                                              key: ValueKey(
                                                '${msg.id}_${msg.swipeId}_${msg.isEdited}',
                                              ),
                                              reading: _reading,
                                              reduced:
                                                  _reduced || _fastScrolling,
                                              avatar: isUser
                                                  ? (state
                                                            .activePersona
                                                            .avatar ??
                                                        '')
                                                  : char.displayCover,
                                              message: msg,
                                              display: display,
                                              themePack: pack,
                                              characterName: char.name,
                                              userName:
                                                  state.activePersona.name,
                                              characterAccent: charAccent,
                                              isUser: isUser,
                                              isFirstGreeting: isFirstGreeting,
                                              selectionMode: _selectingBonds,
                                              selected: _selectedMessageIds
                                                  .contains(msg.id),
                                              onToggleSelect: () =>
                                                  _toggleBondSelection(msg.id),
                                              onCollapseGreeting:
                                                  opening &&
                                                      !_immersive &&
                                                      _expandedGreeting ==
                                                          '${msg.id}:${msg.swipeId}'
                                                  ? () {
                                                      setState(() {
                                                        _expandedGreeting =
                                                            null;
                                                        _follow = true;
                                                      });
                                                      _scrollToBottom(
                                                        animated: false,
                                                      );
                                                    }
                                                  : null,
                                              onExpandGreeting:
                                                  opening &&
                                                      !_immersive &&
                                                      _expandedGreeting !=
                                                          '${msg.id}:${msg.swipeId}'
                                                  ? () => _expandGreeting(msg)
                                                  : null,
                                              isLatestAssistant:
                                                  isLatestAssistant,
                                              autoCollapseReasoning:
                                                  autoCollapseReasoning,
                                              onSwipeLeft: () {
                                                HapticFeedback.selectionClick();
                                                if (isFirstGreeting) {
                                                  state.switchGreeting(
                                                    msg.swipeId - 1,
                                                  );
                                                } else {
                                                  state.swipeMessage(
                                                    msg.id,
                                                    -1,
                                                  );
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
                                              onDirectedRegenerate:
                                                  isLatestAssistant
                                                  ? () async {
                                                      HapticFeedback.lightImpact();
                                                      final directive =
                                                          await showDirectedRerollDialog(
                                                            context: context,
                                                            characterName:
                                                                char.name,
                                                          );
                                                      if (directive != null &&
                                                          directive
                                                              .trim()
                                                              .isNotEmpty &&
                                                          context.mounted) {
                                                        await state
                                                            .regenerateLastResponse(
                                                              directive:
                                                                  directive,
                                                            );
                                                      }
                                                    }
                                                  : null,
                                              onContinue: isLatestAssistant
                                                  ? () {
                                                      HapticFeedback.lightImpact();
                                                      state
                                                          .continueLastResponse();
                                                    }
                                                  : null,
                                              onEdit: isLatestAssistant
                                                  ? () => showEditMessageDialog(
                                                      context,
                                                      state,
                                                      msg,
                                                    )
                                                  : null,
                                              onBranch: isLatestAssistant
                                                  ? () async {
                                                      final branched =
                                                          await showCreateSlotDialog(
                                                            context: context,
                                                            character: char,
                                                            messageId: msg.id,
                                                            switchToNew: true,
                                                          );
                                                      if (branched != null &&
                                                          context.mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              '已创建并切换至平行存档「${branched.title}」',
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  : null,
                                              onOpenMenu: () =>
                                                  showMessageActionsSheet(
                                                    context: context,
                                                    message: msg,
                                                    isLatestAssistant:
                                                        isLatestAssistant,
                                                    pluginSlots:
                                                        messageActionSlots,
                                                    onStartBondSelect: () =>
                                                        _startBondSelection(
                                                          msg.id,
                                                        ),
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
                    ),
                    if (!_follow && !isShort && !_avgMode)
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
                    // Bottom Bond Selection Bar OR Plugin Toolbar + Frosted Input Bar
                    if (_selectingBonds)
                      SafeArea(
                        top: false,
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xE6141928),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: charAccent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '已勾选 ${_selectedMessageIds.length} 条对话',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _cancelBondSelection,
                                child: const Text(
                                  '取消',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                              const SizedBox(width: 6),
                              FilledButton.icon(
                                onPressed: _selectedMessageIds.isEmpty
                                    ? null
                                    : () => _confirmEventBond(char, messages),
                                icon: const Icon(
                                  Icons.bookmark_added_rounded,
                                  size: 16,
                                ),
                                label: const Text('记入事件羁绊'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      _chrome(
                        Padding(
                          padding: EdgeInsets.only(bottom: keyboardInset),
                          child: _buildBottomComposer(
                            state: state,
                            char: char,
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

  void _expandGreeting(ChatMessage message) {
    setState(() => _expandedGreeting = '${message.id}:${message.swipeId}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      // A reversed list grows upward; start reading at the first line.
      final top = _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(top);
      if (top > 4) setState(() => _follow = false);
    });
  }

  Widget _buildTopHeader(ConnectionProfile? profile, double topPadding) {
    final configured = profile?.hasApiKey ?? false;
    final model = profile == null || !configured
        ? '配置模型'
        : profile.model.isEmpty
        ? profile.name
        : profile.model;
    return Padding(
      padding: EdgeInsets.fromLTRB(6, topPadding + 4, 8, 2),
      child: IconTheme(
        data: const IconThemeData(
          color: Colors.white,
          size: 23,
          shadows: [
            Shadow(
              color: Color(0x88000000),
              blurRadius: 6,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: '返回',
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22),
            ),
            Flexible(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                  label: Text(
                    model,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(
                          color: Color(0x88000000),
                          blurRadius: 6,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  onPressed: () => showApiQuickSwitcherSheet(
                    context: context,
                    onOpenApiSettings: _openApiSettings,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                _avgMode ? Icons.forum_outlined : Icons.auto_stories_outlined,
              ),
              tooltip: _avgMode ? '切换 IM 聊天流' : '切换 AVG 剧场态',
              onPressed: () {
                HapticFeedback.selectionClick();
                _inputFocusNode.unfocus();
                setState(() {
                  _selectingBonds = false;
                  _avgMode = !_avgMode;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.text_fields_rounded),
              tooltip: '阅读设置',
              onPressed: () {
                final app = context.read<AppState>();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReadingEditor(
                      app,
                      _session ?? '',
                      app.activeTheme.isDark,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.visibility_outlined),
              tooltip: '纯享立绘模式',
              onPressed: _togglePurePortrait,
            ),
          ],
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

  Future<void> _chooseLength(AppState state, ChatSession session) async {
    final choice = await showDialog<({WordRange? value})>(
      context: context,
      builder: (_) => WordRangeDialog(
        initial: session.wordRange,
        preset: state.activePreset,
        maxTokens: state.activePreset.maxTokens,
      ),
    );
    if (choice == null || !mounted) return;
    try {
      await state.setWordRange(session.id, choice.value);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('篇幅设置保存失败：$e')));
      }
    }
  }

  Future<void> _openTools(
    AppState state,
    LunaCharacter char,
    List<PluginSlotRegistration> slots,
    List<StoryAction> overflow,
  ) async {
    final current = _session;
    final session = state.activeSession;
    final overlay = state.overlayForCharacter(char.id);
    _inputFocusNode.unfocus();
    final selected = await showModalBottomSheet<VoidCallback>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final action in overflow)
              ListTile(
                leading: Icon(action.icon),
                title: Text(action.label),
                enabled: action.onPressed != null,
                onTap: () => Navigator.pop(ctx, action.onPressed),
              ),
            ListTile(
              leading: const Icon(Icons.layers_outlined),
              title: const Text('我的专属设定（无损覆盖）'),
              subtitle: const Text('仅对自己生效，不修改原作者角色卡'),
              trailing: Text(
                overlay.isActive ? '已启用' : '未启用',
                style: TextStyle(
                  fontSize: 12,
                  color: overlay.isActive
                      ? state.activeTheme.accent
                      : state.activeTheme.textSecondary,
                ),
              ),
              onTap: () => Navigator.pop<VoidCallback>(
                ctx,
                () => showCustomOverlaySheet(context: context, character: char),
              ),
            ),
            if (session != null)
              ListTile(
                leading: const Icon(Icons.format_quote_rounded),
                title: const Text('括号描写频率'),
                subtitle: const Text('控制动作与神态描写比重（分支自动继承）'),
                trailing: DropdownButton<String>(
                  value: session.bracketStyle,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'default', child: Text('默认')),
                    DropdownMenuItem(value: 'high', child: Text('高 · 细腻')),
                    DropdownMenuItem(value: 'low', child: Text('低 · 紧凑')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    await state.setBracketStyle(session.id, v);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ),
            ListTile(
              leading: const Icon(Icons.horizontal_rule_rounded),
              title: const Text('插入剧情旁白 (/旁白)'),
              subtitle: const Text('添加居中场景转场或时间跳跃旁白'),
              onTap: () => Navigator.pop<VoidCallback>(
                ctx,
                () => _openNarrationDialog(state),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_added_outlined),
              title: const Text('多选对话沉淀「事件羁绊」'),
              subtitle: const Text('勾选精彩对话一键记入长期记忆 / 世界书'),
              onTap: () =>
                  Navigator.pop<VoidCallback>(ctx, () => _startBondSelection()),
            ),
            ListTile(
              leading: const Icon(Icons.data_object_rounded),
              title: const Text('快捷符号'),
              subtitle: const Text('长按发送键左侧的符号也能选择'),
              onTap: () => Navigator.pop(ctx, _symbols),
            ),
            for (final slot in slots)
              ListTile(
                leading: Icon(resolvePluginSlotIcon(slot.icon)),
                title: Text(slot.title),
                trailing: slot.pluginId == 'luna.story-memory'
                    ? Text(
                        '${state.memoriesForCharacter(char.id).where((m) => m.enabled).length} 条启用',
                      )
                    : null,
                onTap: () => Navigator.pop<VoidCallback>(
                  ctx,
                  () => _handlePluginSlotTap(slot, state, char),
                ),
              ),
          ],
        ),
      ),
    );
    if (mounted && selected != null && current == _session) {
      selected();
    }
  }

  Widget _buildBottomComposer({
    required AppState state,
    required LunaCharacter char,
    required List<PluginSlotRegistration> toolbarSlots,
    required List<PluginSlotRegistration> drawerSlots,
  }) {
    final slots = [...toolbarSlots, ...drawerSlots];
    final suggestion = state.actionsEnabled
        ? slots.where((s) => s.pluginId == 'luna.reply-inspiration').firstOrNull
        : null;
    final tools = slots
        .where((s) => s.pluginId != 'luna.reply-inspiration')
        .toList();
    final session = state.activeSession;
    final busy = _loadingSession || state.isStreaming;
    final range =
        (session?.wordRange ?? state.activePreset.defaultRange)?.label ??
        '跟随预设';
    final media = MediaQuery.of(context);
    final space =
        media.size.height - media.viewInsets.bottom - media.padding.vertical;
    final compact = space < 430;
    final actions = <StoryAction>[
      StoryAction(
        icon: Icons.tune_rounded,
        label: '预设',
        onPressed: busy || session == null
            ? null
            : () => showChatPresets(context, draftText: _inputController.text),
      ),
      StoryAction(
        icon: Icons.format_align_left_rounded,
        label: '篇幅 · $range',
        width: 80,
        onPressed: busy || session == null
            ? null
            : () => _chooseLength(state, session),
      ),
      if (suggestion != null)
        StoryAction(
          icon: Icons.auto_awesome_rounded,
          label: suggestion.title,
          width: 60,
          onPressed: busy || state.isGeneratingSuggestions
              ? null
              : () => _handlePluginSlotTap(suggestion, state, char),
        ),
      StoryAction(
        icon: Icons.history_rounded,
        label: '历史',
        onPressed: _loadingSession
            ? null
            : () => showSessionBranchSheet(context: context, character: char),
      ),
    ];
    final overflow = space < 300 ? actions : const <StoryAction>[];
    final keyboardOpen = media.viewInsets.bottom > 0;
    // MaoBox dynamic composer bottom spacing: 22dp at rest, tightens to 10dp when keyboard opens.
    final bottomGap = (keyboardOpen || compact) ? 10.0 : 22.0;
    return SafeArea(
      top: false,
      child: AnimatedPadding(
        duration: LunaMotion.adapt(
          context,
          LunaMotion.panelEnter,
          reduced: _reduced,
        ),
        curve: LunaMotion.panelCurve,
        padding: EdgeInsets.fromLTRB(12, 0, 12, bottomGap),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (space >= 300)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!compact)
                    Expanded(
                      child: StoryIdentity(
                        character: char,
                        onOpen: () => showCharacterInfoSheet(
                          context: context,
                          character: char,
                        ),
                      ),
                    ),
                  ...actions,
                ],
              ),
            SizedBox(height: compact ? 2 : 10),

            if (state.actionsEnabled &&
                (state.isGeneratingSuggestions ||
                    state.suggestionError != null ||
                    state.replySuggestions.isNotEmpty))
              Material(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: space * .26),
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
            Material(
              color: const Color(0xa84c5466),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(19),
                side: const BorderSide(color: Color(0x38ffffff)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: '记忆本与快捷指令',
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                      onPressed: _loadingSession
                          ? null
                          : () => _openTools(state, char, tools, overflow),
                    ),
                    Expanded(
                      child: TextField(
                        enabled: !_loadingSession,
                        controller: _inputController,
                        focusNode: _inputFocusNode,
                        minLines: 1,
                        maxLines: space < 340
                            ? 1
                            : compact
                            ? 2
                            : 5,
                        textInputAction: TextInputAction.newline,
                        cursorColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.4,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                          hintText: '说点什么……',
                          hintMaxLines: 1,
                          hintStyle: TextStyle(
                            color: Color(0xffebedf2),
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    TextFieldTapRegion(
                      child: IconButton(
                        tooltip: '插入符号 · 长按选择',
                        onPressed: () => _insert(_reading.quick.first),
                        onLongPress: _symbols,
                        icon: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _reading.quick.first.$1 + _reading.quick.first.$2,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!_loadingSession && state.isStreaming)
                      IconButton(
                        tooltip: '停止生成',
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          state.cancelGeneration();
                        },
                        icon: const Icon(
                          Icons.stop_circle_rounded,
                          color: Color(0xffffbeba),
                          size: 32,
                        ),
                      )
                    else
                      ValueListenableBuilder(
                        valueListenable: _inputController,
                        builder: (context, draft, _) {
                          final enabled =
                              !_loadingSession && draft.text.trim().isNotEmpty;
                          return IconButton(
                            tooltip: '发送',
                            onPressed: enabled
                                ? () => _handleSendText(_inputController.text)
                                : null,
                            icon: Icon(
                              enabled
                                  ? Icons.arrow_circle_up_rounded
                                  : Icons.arrow_circle_up_outlined,
                              size: 32,
                              color: enabled ? Colors.white : Colors.white70,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
