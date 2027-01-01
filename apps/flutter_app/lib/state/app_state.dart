import '../data/catalog.dart';
import '../models/story_text.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/contracts/modes.dart';
import '../core/providers/llm_provider.dart';
import '../core/rust_bridge.dart';
import '../core/storage/local_repository.dart';
import '../data/seed_characters.dart';
import '../models/models.dart';
import '../models/reading.dart';
import '../plugins/plugins.dart';

/// Processed display payload for rendering a [ChatMessage] in the UI.
class ProcessedMessageDisplay {
  final String text;
  final String? reasoning;
  final bool reasoningClosed;
  final List<String> htmlBlocks;

  const ProcessedMessageDisplay({
    required this.text,
    this.reasoning,
    this.reasoningClosed = true,
    this.htmlBlocks = const [],
  });
}

/// Manages built-in, user-imported, and plugin-contributed [ThemePack]s.
class ThemeManager {
  final List<ThemePack> _customThemes = [];
  List<ThemePack> _pluginThemes = [];
  String _activeThemeId = kBuiltinDarkTheme.id;

  String get activeThemeId => _activeThemeId;

  List<ThemePack> get allThemes {
    final map = <String, ThemePack>{};
    for (final t in kBuiltinThemes) {
      map[t.id] = t;
    }
    for (final t in _pluginThemes) {
      map[t.id] = t;
    }
    for (final t in _customThemes) {
      map[t.id] = t;
    }
    return map.values.toList();
  }

  List<ThemePack> get customThemes => List.unmodifiable(_customThemes);

  ThemePack get activeTheme {
    return allThemes.firstWhere(
      (t) => t.id == _activeThemeId,
      orElse: () => kBuiltinDarkTheme,
    );
  }

  void hydrate({
    required List<ThemePack> customThemes,
    required List<ThemePack> pluginThemes,
    String? activeThemeId,
  }) {
    _customThemes
      ..clear()
      ..addAll(customThemes);
    _pluginThemes = List<ThemePack>.from(pluginThemes);
    if (activeThemeId != null && activeThemeId.isNotEmpty) {
      _activeThemeId = activeThemeId;
    }
  }

  void syncPluginThemes(List<ThemePack> pluginThemes) {
    _pluginThemes = List<ThemePack>.from(pluginThemes);
  }

  void setActive(String themeId) {
    _activeThemeId = themeId;
  }

  void upsertCustom(ThemePack theme) {
    final idx = _customThemes.indexWhere((t) => t.id == theme.id);
    if (idx >= 0) {
      _customThemes[idx] = theme;
    } else {
      _customThemes.add(theme);
    }
  }

  void removeCustom(String themeId) {
    _customThemes.removeWhere((t) => t.id == themeId);
    if (_activeThemeId == themeId) {
      _activeThemeId = kBuiltinDarkTheme.id;
    }
  }
}

class _Reply {
  _Reply(this.messages, this.replacing);

  List<ChatMessage> messages;
  final String? replacing;
  final token = CancelToken();
  String content = '';
  String reasoning = '';
}

/// Central reactive state controller for LunaTavern.
class AppState extends ChangeNotifier {
  final reading = ReadingStore();
  int readingRevision = 0;
  Future<void> saveReading(String id, Map<String, dynamic> patch) async {
    await reading.save(id, patch);
    readingRevision++;
    notifyListeners();
  }

  final LocalDataRepository repository;
  final RustBridge rustBridge;
  final GenerationProvider llmProvider;
  late final PluginManager pluginManager;
  final ThemeManager themeManager = ThemeManager();
  final Uuid _uuid = const Uuid();

  bool _initialized = false;
  bool _isLoading = false;
  String? _lastError;

  // Settings & Mode
  Map<String, dynamic> _settings = {};
  AppMode _appMode = AppMode.local;
  String _selfHostedUrl = '';
  String _selfHostedToken = '';

  // Discover state
  String _discoverViewMode = 'xingye'; // 'xingye' | 'maobox'
  String _discoverCategory = '全部';
  String _discoverQuery = '';

  // Domain Collections
  List<LunaCharacter> _characters = [];
  List<WorldInfoBook> _worldBooks = [];
  List<ChatCompletionPreset> _presets = [];
  List<Persona> _personas = [];
  List<ChatSession> _sessions = [];
  List<StoryMemoryEntry> _memories = [];
  List<RegexScript> _regexScripts = [];
  List<ConnectionProfile> _profiles = [];
  List<ExternalPluginPackage> _externalPlugins = [];

  Map<String, CharacterOverlay> _characterOverlays = {};

  // Active Selection & Chat State
  String? _activeCharacterId;
  String? _activeSessionId;
  String? _activePresetId;
  String? _activePersonaId;
  String? _activeProfileId;
  String? _auxiliaryProfileId;
  bool _worldInfoPrefixCacheFriendly = true;
  List<ChatMessage> _story = [];
  List<ChatMessage> get _activeMessages => _story;
  set _activeMessages(List<ChatMessage> value) {
    // Every edit, swipe and branch replaces the list, even for the same message ID.
    _invalidateSuggestions();
    _story = value;
  }

  // Streaming & Inspiration State
  final _replies = <String, _Reply>{};
  _Reply? get _reply => _replies[_activeSessionId];
  int _selection = 0;
  List<String> _replySuggestions = [];
  bool _isGeneratingSuggestions = false;

  AppState({
    LocalDataRepository? repository,
    RustBridge? rustBridge,
    GenerationProvider? llmProvider,
  }) : rustBridge = rustBridge ?? RustBridge.instance,
       repository =
           repository ??
           LocalDataRepository(rustBridge: rustBridge ?? RustBridge.instance),
       llmProvider = llmProvider ?? LlmProvider() {
    pluginManager = PluginManager(
      onPersistConfig: (record) => this.repository.savePluginConfig(record),
    );
  }

  // =========================================================================
  // Getters
  // =========================================================================

  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  bool get isRustLoaded => rustBridge.isRustLoaded;
  String get engineVersion => rustBridge.engineVersion;

  AppMode get appMode => _appMode;
  String get selfHostedUrl => _selfHostedUrl;
  String get selfHostedToken => _selfHostedToken;

  ThemePack get activeTheme => themeManager.activeTheme;
  ThemePack get themePack => themeManager.activeTheme;
  List<ThemePack> get allThemes => themeManager.allThemes;

  String get discoverViewMode => _discoverViewMode;
  String get discoverCategory => _discoverCategory;
  String get discoverQuery => _discoverQuery;

  List<String> get allCategories {
    final set = <String>{'全部', ...kSeedCategories};
    for (final c in _characters) {
      if (c.category != null && c.category!.trim().isNotEmpty) {
        set.add(c.category!.trim());
      }
    }
    return set.toList();
  }

  List<LunaCharacter> get characters => List.unmodifiable(_characters);

  List<LunaCharacter> get filteredCharacters {
    return _characters.where((c) {
      if (retired(c)) return false;
      if (_discoverCategory != '全部' &&
          (c.category ?? '') != _discoverCategory) {
        return false;
      }
      if (_discoverQuery.trim().isNotEmpty) {
        final q = _discoverQuery.trim().toLowerCase();
        final inName = c.name.toLowerCase().contains(q);
        final inTagline = (c.tagline ?? '').toLowerCase().contains(q);
        final inDesc = c.description.toLowerCase().contains(q);
        final inTags = c.tags.any((t) => t.toLowerCase().contains(q));
        return inName || inTagline || inDesc || inTags;
      }
      return true;
    }).toList();
  }

  List<WorldInfoBook> get worldBooks => List.unmodifiable(_worldBooks);
  List<ChatCompletionPreset> get presets => List.unmodifiable(_presets);
  List<Persona> get personas => List.unmodifiable(_personas);
  List<ChatSession> get sessions => List.unmodifiable(_sessions);
  List<StoryMemoryEntry> get memories => List.unmodifiable(_memories);
  List<RegexScript> get regexScripts => List.unmodifiable(_regexScripts);
  List<ConnectionProfile> get profiles => List.unmodifiable(_profiles);
  List<ExternalPluginPackage> get externalPlugins =>
      List.unmodifiable(_externalPlugins);
  List<PluginInfoSnapshot> get plugins => pluginManager.listPlugins();

  List<ProviderPreset> get allProviderPresets => [
    ...kProviderPresets,
    ...pluginManager.customProviderPresets,
  ];

  LunaCharacter? get activeCharacter {
    if (_activeCharacterId == null) {
      return _characters.where((c) => !retired(c)).firstOrNull;
    }
    for (final c in _characters) {
      if (c.id == _activeCharacterId) return c;
    }
    return _characters.where((c) => !retired(c)).firstOrNull;
  }

  ChatSession? get activeSession {
    if (_activeSessionId == null) return null;
    for (final s in _sessions) {
      if (s.id == _activeSessionId) return s;
    }
    return null;
  }

  List<ChatMessage> get activeMessages => List.unmodifiable(_activeMessages);

  ChatCompletionPreset? _presetById(String? id) =>
      id == null ? null : _presets.where((p) => p.id == id).firstOrNull;

  ChatCompletionPreset get globalPreset =>
      _presetById(_activePresetId) ?? _presets.firstOrNull ?? defaultChatPreset;

  ChatCompletionPreset get activePreset =>
      _presetById(activeSession?.presetId) ?? globalPreset;

  int presetUsageCount(String id) {
    final fallback = globalPreset.id;
    final ids = _presets.map((p) => p.id).toSet();
    return _sessions
        .where((s) => (ids.contains(s.presetId) ? s.presetId : fallback) == id)
        .length;
  }

  Persona get activePersona => _personaFor(activeSession);

  Persona _personaFor(ChatSession? session) {
    final targetId = session?.personaId ?? _activePersonaId;
    if (targetId != null) {
      for (final p in _personas) {
        if (p.id == targetId) return p;
      }
    }
    for (final p in _personas) {
      if (p.isDefault) return p;
    }
    return _personas.isNotEmpty ? _personas.first : kDefaultPersona;
  }

  ConnectionProfile? get activeProfile {
    if (_activeProfileId != null) {
      for (final p in _profiles) {
        if (p.id == _activeProfileId) return p;
      }
    }
    for (final p in _profiles) {
      if (p.isDefault) return p;
    }
    return _profiles.isNotEmpty ? _profiles.first : null;
  }

  String? get auxiliaryProfileId => _auxiliaryProfileId;

  /// Explicitly bound auxiliary profile (null when following the primary model).
  ConnectionProfile? get auxiliaryProfile {
    if (_auxiliaryProfileId == null || _auxiliaryProfileId!.isEmpty) {
      return null;
    }
    for (final p in _profiles) {
      if (p.id == _auxiliaryProfileId) return p;
    }
    return null;
  }

  /// Profile used for lightweight background tasks (memory summary, event bonds, reply suggestions, Chat Break).
  /// Falls back cleanly to [activeProfile] if no auxiliary profile is bound or it lacks an API key.
  ConnectionProfile? get effectiveAuxiliaryProfile {
    final aux = auxiliaryProfile;
    if (aux != null && aux.hasApiKey) return aux;
    return activeProfile;
  }

  bool get isUsingAuxiliaryProfile {
    final aux = auxiliaryProfile;
    return aux != null && aux.hasApiKey && aux.id != activeProfile?.id;
  }

  bool get worldInfoPrefixCacheFriendly => _worldInfoPrefixCacheFriendly;

  bool get isStreaming => _reply != null;
  String get streamingContent => _reply?.content ?? '';
  String get streamingReasoning => _reply?.reasoning ?? '';
  String? get regeneratingMessageId => _reply?.replacing;
  List<String> get replySuggestions => List.unmodifiable(_replySuggestions);
  bool get isGeneratingSuggestions => _isGeneratingSuggestions;

  List<ChatSession> sessionsForCharacter(String characterId) =>
      _sessions.where((s) => s.characterId == characterId).toList();

  List<StoryMemoryEntry> memoriesForCharacter(String characterId) =>
      _memories.where((m) => m.characterId == characterId).toList();

  /// Returns global character memories (`sessionId == null`) plus memories scoped to [sessionId].
  List<StoryMemoryEntry> memoriesForSession(
    String characterId,
    String? sessionId,
  ) => _memories
      .where(
        (m) =>
            m.characterId == characterId &&
            (m.isGlobal || (sessionId != null && m.sessionId == sessionId)),
      )
      .toList();

  CharacterOverlay overlayForCharacter(String characterId) =>
      _characterOverlays[characterId] ?? const CharacterOverlay();

  String? activeOverlayTextForCharacter(String characterId) {
    final overlay = _characterOverlays[characterId];
    if (overlay == null || !overlay.isActive) return null;
    return overlay.text.trim();
  }

  Future<void> saveCharacterOverlay(
    String characterId, {
    required String text,
    required bool enabled,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _characterOverlays.remove(characterId);
    } else {
      _characterOverlays[characterId] = CharacterOverlay(
        text: trimmed,
        enabled: enabled,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );
    }
    await _persistSettings();
    notifyListeners();
  }

  List<PluginSlotRegistration> getSlots(PluginSlotName slot) =>
      pluginManager.getSlots(slot);

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  // =========================================================================
  // Initialization
  // =========================================================================

  Future<void> initialize() async {
    if (_initialized) return;
    _isLoading = true;
    notifyListeners();

    try {
      await repository.initialize();
      await reading.load();
      await _reloadAllCollections();

      // Hydrate plugin configs & register built-in + external plugins
      final pluginConfigs = await repository.listPluginConfigs();
      pluginManager.hydrateConfigs(pluginConfigs);
      for (final plugin in createBuiltinPlugins(rustBridge: rustBridge)) {
        await pluginManager.register(plugin);
      }
      for (final ext in _externalPlugins) {
        await pluginManager.registerExternalPackage(ext);
      }

      // Hydrate ThemeManager
      final customThemes = await repository.listCustomThemes();
      themeManager.hydrate(
        customThemes: customThemes,
        pluginThemes: pluginManager.pluginThemes,
        activeThemeId: _settings['activeThemeId']?.toString(),
      );

      _initialized = true;
    } catch (e) {
      _lastError = '初始化失败: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadAllCollections() async {
    _settings = await repository.loadSettings();
    _appMode = AppMode.fromRaw(_settings['activeMode']);
    _selfHostedUrl = (_settings['selfHostedUrl'] ?? '').toString();
    _selfHostedToken = (_settings['selfHostedToken'] ?? '').toString();
    _discoverViewMode = (_settings['discoverViewMode'] ?? 'xingye').toString();
    _activePresetId = _settings['activePresetId']?.toString();
    _activePersonaId = _settings['activePersonaId']?.toString();
    _activeProfileId = _settings['activeProfileId']?.toString();
    final rawAuxId = _settings['auxiliaryProfileId']?.toString();
    _auxiliaryProfileId = (rawAuxId != null && rawAuxId.isNotEmpty)
        ? rawAuxId
        : null;
    _worldInfoPrefixCacheFriendly =
        _settings['worldInfoPrefixCacheFriendly'] != false;
    final rawOverlays = _settings['characterOverlays'];
    _characterOverlays = {};
    if (rawOverlays is Map) {
      for (final entry in rawOverlays.entries) {
        if (entry.value is Map) {
          _characterOverlays[entry.key.toString()] = CharacterOverlay.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }

    _characters = await repository.listCharacters();
    _worldBooks = await repository.listWorldBooks();
    _presets = await repository.listPresets();
    if (_presets.isEmpty) {
      await repository.savePreset(defaultChatPreset);
      _presets = [defaultChatPreset];
    }
    if (_presetById(_activePresetId) == null) {
      _activePresetId = _presets.first.id;
      _settings['activePresetId'] = _activePresetId;
      await repository.saveSettings(_settings);
    }
    _personas = await repository.listPersonas();
    _sessions = await repository.listSessions();
    _memories = await repository.listMemories();
    _regexScripts = await repository.listRegexScripts();
    _profiles = await repository.listProfiles();
    _externalPlugins = await repository.listExternalPlugins();
  }

  Future<void> _persistSettings() async {
    _settings['activeMode'] = _appMode.value;
    _settings['selfHostedUrl'] = _selfHostedUrl;
    _settings['selfHostedToken'] = _selfHostedToken;
    _settings['discoverViewMode'] = _discoverViewMode;
    _settings['activeThemeId'] = themeManager.activeThemeId;
    if (_activePresetId != null) _settings['activePresetId'] = _activePresetId;
    if (_activePersonaId != null) {
      _settings['activePersonaId'] = _activePersonaId;
    }
    if (_activeProfileId != null) {
      _settings['activeProfileId'] = _activeProfileId;
    }
    if (_auxiliaryProfileId != null && _auxiliaryProfileId!.isNotEmpty) {
      _settings['auxiliaryProfileId'] = _auxiliaryProfileId;
    } else {
      _settings.remove('auxiliaryProfileId');
    }
    _settings['worldInfoPrefixCacheFriendly'] = _worldInfoPrefixCacheFriendly;
    _settings['characterOverlays'] = {
      for (final entry in _characterOverlays.entries)
        entry.key: entry.value.toJson(),
    };
    await repository.saveSettings(_settings);
  }

  // =========================================================================
  // Mode & Discover Controls
  // =========================================================================

  Future<void> setAppMode(AppMode mode) async {
    _appMode = mode;
    await _persistSettings();
    pluginManager.events.emit(LunaEvents.modeChanged, {'mode': mode.value});
    notifyListeners();
  }

  Future<void> setSelfHostedConfig({
    required String url,
    String token = '',
  }) async {
    _selfHostedUrl = url.trim();
    _selfHostedToken = token.trim();
    await _persistSettings();
    notifyListeners();
  }

  Future<void> setDiscoverViewMode(String mode) async {
    if (mode != 'xingye' && mode != 'maobox') return;
    _discoverViewMode = mode;
    await _persistSettings();
    notifyListeners();
  }

  void setDiscoverCategory(String category) {
    _discoverCategory = category;
    notifyListeners();
  }

  void setDiscoverQuery(String query) {
    _discoverQuery = query;
    notifyListeners();
  }

  // =========================================================================
  // Theme Management
  // =========================================================================

  Future<void> setActiveTheme(String themeId) async {
    themeManager.setActive(themeId);
    await _persistSettings();
    pluginManager.events.emit(LunaEvents.themeChanged, {'themeId': themeId});
    notifyListeners();
  }

  Future<ThemePack> importThemePackJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('主题包 JSON 必须是一个对象');
    }
    final pack = ThemePack.fromJson(Map<String, dynamic>.from(decoded));
    await repository.saveCustomTheme(pack);
    themeManager.upsertCustom(pack);
    await setActiveTheme(pack.id);
    return pack;
  }

  Future<void> deleteCustomTheme(String themeId) async {
    await repository.deleteCustomTheme(themeId);
    themeManager.removeCustom(themeId);
    await _persistSettings();
    notifyListeners();
  }

  // =========================================================================
  // Chat Sessions, Messaging, Streaming, Swipes & Branching
  // =========================================================================

  Future<ChatSession> openCharacterChat(
    String characterId, {
    bool createNew = false,
  }) async {
    final char = _characters.firstWhere((c) => c.id == characterId);
    pluginManager.events.emit(LunaEvents.characterLoaded, {
      'characterId': char.id,
      'name': char.name,
    });

    final existing = sessionsForCharacter(characterId);
    if (!createNew && existing.isNotEmpty) {
      await selectSession(existing.first.id);
      return existing.first;
    }
    return createNewSession(characterId);
  }

  Future<ChatSession> createNewSession(
    String characterId, {
    int greetingIndex = 0,
    String? title,
  }) async {
    final selection = ++_selection;
    final char = _characters.firstWhere((c) => c.id == characterId);
    if (retired(char)) throw StateError("该角色仅支持继续已有篇章");
    final now = DateTime.now().millisecondsSinceEpoch;
    final sessionId = 'chat_${_uuid.v4()}';
    final greetings = char.allGreetings;
    final messages = <ChatMessage>[];

    if (greetings.isNotEmpty) {
      final idx = greetingIndex.clamp(0, greetings.length - 1);
      final greetingText = greetings[idx];
      messages.add(
        ChatMessage(
          id: 'msg_${_uuid.v4()}',
          sessionId: sessionId,
          role: 'assistant',
          content: greetingText,
          swipes: List<String>.from(greetings),
          swipeId: idx,
          timestamp: now,
          extra: const {'isGreeting': true},
        ),
      );
    }

    final session = ChatSession(
      id: sessionId,
      characterId: char.id,
      personaId: activePersona.id,
      title: title ?? '${char.name} · 新篇章',
      worldBookIds: List<String>.from(char.worldBookIds),
      createdAt: now,
      updatedAt: now,
      lastMessagePreview: messages.isNotEmpty
          ? _previewText(messages.first.activeContent)
          : null,
      extra: {'messageCount': messages.length},
    );

    await repository.saveSession(session);
    await repository.saveMessages(sessionId, messages);
    _sessions = await repository.listSessions();
    if (selection != _selection) return session;
    _activeCharacterId = char.id;
    _activeSessionId = session.id;
    _activeMessages = messages;
    pluginManager.events.emit(LunaEvents.chatChanged, {
      'sessionId': session.id,
      'characterId': char.id,
    });
    notifyListeners();
    return session;
  }

  Future<void> selectSession(String sessionId) async {
    final target = _sessions.firstWhere((s) => s.id == sessionId);
    final selection = ++_selection;
    _invalidateSuggestions();
    final pending = _replies[sessionId];
    final messages =
        pending?.messages ?? await repository.loadMessages(sessionId);
    if (selection != _selection) return;
    _activeCharacterId = target.characterId;
    _activeSessionId = target.id;
    _activeMessages = _replies[sessionId]?.messages ?? messages;
    pluginManager.events.emit(LunaEvents.chatChanged, {
      'sessionId': target.id,
      'characterId': target.characterId,
    });
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    _replies.remove(sessionId)?.token.cancel();
    await repository.deleteSession(sessionId);
    _sessions = await repository.listSessions();
    if (_activeSessionId == sessionId) {
      _activeSessionId = null;
      _activeMessages = [];
    }
    notifyListeners();
  }

  Future<void> setWordRange(String sessionId, WordRange? range) async {
    final session = _sessions.firstWhere((s) => s.id == sessionId);
    await repository.saveSession(session.withWordRange(range));
    _sessions = await repository.listSessions();
    notifyListeners();
  }

  Future<void> setBracketStyle(String sessionId, String style) async {
    final session = _sessions.firstWhere((s) => s.id == sessionId);
    await repository.saveSession(session.withBracketStyle(style));
    _sessions = await repository.listSessions();
    notifyListeners();
  }

  Future<void> renameSession(String sessionId, String newTitle) async {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final updated = _sessions[idx].copyWith(
      title: newTitle.trim().isEmpty ? _sessions[idx].title : newTitle.trim(),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await repository.saveSession(updated);
    _sessions = await repository.listSessions();
    notifyListeners();
  }

  Future<void> switchGreeting(int greetingIndex) async {
    if (_activeMessages.isEmpty || _activeSessionId == null) return;
    final first = _activeMessages.first;
    if (first.role != 'assistant' || first.swipes.isEmpty) return;
    final idx = greetingIndex.clamp(0, first.swipes.length - 1);
    final updated = first.copyWith(swipeId: idx, content: first.swipes[idx]);
    _activeMessages = [updated, ..._activeMessages.skip(1)];
    await _saveActiveSessionMessages(
      preview: _activeMessages.last.activeContent,
    );
    notifyListeners();
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || isStreaming) return;
    final char = activeCharacter;
    if (char == null) return;

    final session = activeSession ?? await createNewSession(char.id);
    await _generateAssistantReply(char: char, session: session, input: text);
  }

  /// Inserts a centered scene narration beat (`/旁白`) and optionally prompts the character to respond.
  Future<void> sendNarration(String rawText, {bool triggerReply = true}) async {
    final text = rawText.trim();
    if (text.isEmpty || isStreaming) return;
    final char = activeCharacter;
    if (char == null) return;

    final session = activeSession ?? await createNewSession(char.id);
    final narrationMsg = ChatMessage(
      id: 'msg_${_uuid.v4()}',
      sessionId: session.id,
      role: 'system',
      content: text,
      swipes: [text],
      parentMessageId: _activeMessages.lastOrNull?.id,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      extra: const {'isNarration': true},
    );
    _activeMessages = [..._activeMessages, narrationMsg];
    await _saveActiveSessionMessages(preview: '【旁白】$text');
    notifyListeners();

    if (triggerReply && (activeProfile?.hasApiKey ?? false)) {
      await _generateAssistantReply(char: char, session: session);
    }
  }

  /// Continues the story naturally from the latest turn without adding a user bubble.
  Future<void> continueLastResponse() async {
    if (isStreaming || _activeSessionId == null || _activeMessages.isEmpty) {
      return;
    }
    final char = activeCharacter;
    final session = activeSession;
    if (char == null || session == null) return;

    await _generateAssistantReply(
      char: char,
      session: session,
      continuePrompt: '[继续演绎：请紧承上一条剧情自然往下续写，不要重复已写过的内容。]',
    );
  }

  void cancelGeneration() {
    _reply?.token.cancel();
  }

  Future<void> regenerateLastResponse({String? directive}) async {
    if (isStreaming || _activeSessionId == null || _activeMessages.isEmpty) {
      return;
    }
    final char = activeCharacter;
    final session = activeSession;
    if (char == null || session == null) return;

    final last = _activeMessages.last;
    if (last.role == 'assistant' && last.extra['isGreeting'] != true) {
      await _generateAssistantReply(
        char: char,
        session: session,
        appendSwipeToMessageId: last.id,
        rerollDirective: directive,
      );
    } else {
      await _generateAssistantReply(
        char: char,
        session: session,
        rerollDirective: directive,
      );
    }
  }

  Future<void> swipeMessage(String messageId, int delta) async {
    if (_activeSessionId == null) return;
    final idx = _activeMessages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final msg = _activeMessages[idx];
    if (msg.swipes.isEmpty) return;

    final targetIndex = msg.swipeId + delta;
    // Swiping right past the last swipe on the latest assistant message generates a fresh swipe!
    if (targetIndex >= msg.swipes.length &&
        idx == _activeMessages.length - 1 &&
        msg.role == 'assistant' &&
        msg.extra['isGreeting'] != true &&
        !isStreaming) {
      await regenerateLastResponse();
      return;
    }

    final clamped = targetIndex.clamp(0, msg.swipes.length - 1);
    if (clamped == msg.swipeId) return;
    final updated = msg.copyWith(
      swipeId: clamped,
      content: msg.swipes[clamped],
    );
    final next = List<ChatMessage>.from(_activeMessages);
    next[idx] = updated;
    _activeMessages = next;
    await _saveActiveSessionMessages(
      preview: _activeMessages.last.activeContent,
    );
    pluginManager.events.emit(LunaEvents.swipeChanged, {
      'sessionId': _activeSessionId,
      'messageId': messageId,
      'swipeId': clamped,
    });
    notifyListeners();
  }

  Future<void> editMessage(String messageId, String newContent) async {
    if (_activeSessionId == null) return;
    final idx = _activeMessages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final msg = _activeMessages[idx];
    final swipes = List<String>.from(
      msg.swipes.isEmpty ? [msg.content] : msg.swipes,
    );
    final swipeIdx = msg.swipeId.clamp(0, swipes.length - 1);
    swipes[swipeIdx] = newContent;

    final next = List<ChatMessage>.from(_activeMessages);
    final changed = newContent != msg.activeContent;
    next[idx] = msg.copyWith(
      content: newContent,
      swipes: swipes,
      extra: changed ? {...msg.extra, 'edited': true} : msg.extra,
    );
    _activeMessages = next;
    await _saveActiveSessionMessages(
      preview: _activeMessages.last.activeContent,
    );
    notifyListeners();
  }

  Future<void> deleteMessage(String messageId) async {
    if (_activeSessionId == null) return;
    _activeMessages = _activeMessages.where((m) => m.id != messageId).toList();
    await _saveActiveSessionMessages(
      preview: _activeMessages.isNotEmpty
          ? _activeMessages.last.activeContent
          : null,
    );
    notifyListeners();
  }

  Future<void> rewindToMessage(String messageId) async {
    if (_activeSessionId == null) return;
    final idx = _activeMessages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    _activeMessages = _activeMessages.sublist(0, idx + 1);
    await _saveActiveSessionMessages(
      preview: _activeMessages.last.activeContent,
    );
    notifyListeners();
  }

  Future<ChatSession?> branchFromMessage(
    String messageId, {
    String? title,
    String? note,
    bool switchToNew = true,
    bool inheritSessionMemories = true,
  }) async {
    final current = activeSession;
    final char = activeCharacter;
    if (current == null || char == null) return null;
    final idx = _activeMessages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return null;

    final now = DateTime.now().millisecondsSinceEpoch;
    final selection = switchToNew ? ++_selection : _selection;
    final newSessionId = 'chat_${_uuid.v4()}';
    final branchId = 'branch_${_uuid.v4().substring(0, 8)}';
    final clonedMsgs = _activeMessages
        .sublist(0, idx + 1)
        .map((m) => m.copyWith(sessionId: newSessionId, branchId: branchId))
        .toList();
    final trimmedNote = note?.trim();

    final branched = ChatSession(
      id: newSessionId,
      characterId: char.id,
      personaId: current.personaId,
      presetId: current.presetId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : '${char.name} · 平行存档',
      worldBookIds: List<String>.from(current.worldBookIds),
      activeBranchId: branchId,
      createdAt: now,
      updatedAt: now,
      lastMessagePreview: clonedMsgs.isNotEmpty
          ? _previewText(clonedMsgs.last.activeContent)
          : null,
      extra: {
        'parentSessionId': current.id,
        'branchedFromMessageId': messageId,
        'messageCount': clonedMsgs.length,
        'inheritSessionMemories': inheritSessionMemories,
        if (current.wordRange != null) 'wordRange': current.wordRange!.toJson(),
        if (current.bracketStyle != 'default')
          'bracketStyle': current.bracketStyle,
        if (trimmedNote != null && trimmedNote.isNotEmpty)
          'slotNote': trimmedNote,
        'actionOptions': current.actionsEnabled,
      },
    );

    await repository.saveSession(branched);
    await repository.saveMessages(newSessionId, clonedMsgs);
    if (inheritSessionMemories) {
      final parentScoped = _memories
          .where((m) => m.characterId == char.id && m.sessionId == current.id)
          .toList();
      for (final mem in parentScoped) {
        await repository.saveMemory(
          mem.copyWith(
            id: 'mem_${_uuid.v4()}',
            sessionId: newSessionId,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      if (parentScoped.isNotEmpty) {
        _memories = await repository.listMemories();
      }
    }
    _sessions = await repository.listSessions();
    if (!switchToNew || selection != _selection) {
      notifyListeners();
      return branched;
    }
    _activeSessionId = branched.id;
    _activeMessages = clonedMsgs;
    pluginManager.events.emit(LunaEvents.chatBranched, {
      'parentSessionId': current.id,
      'newSessionId': branched.id,
    });
    notifyListeners();
    return branched;
  }

  /// Snapshots the entire current session into a named parallel save slot (`ChatSlot`).
  Future<ChatSession?> saveCurrentAsSlot({
    required String title,
    String? note,
    bool switchToNew = false,
    bool inheritSessionMemories = true,
  }) async {
    if (_activeMessages.isEmpty) return null;
    return branchFromMessage(
      _activeMessages.last.id,
      title: title,
      note: note,
      switchToNew: switchToNew,
      inheritSessionMemories: inheritSessionMemories,
    );
  }

  /// Soft-resets a drifting/repetitive conversation into a fresh chapter (`Chat Break`):
  /// archives the current session untouched, optionally summarizes it via the auxiliary model
  /// into a global character memory, and opens a clean session carrying memories & preferences.
  Future<({ChatSession session, StoryMemoryEntry? summaryMemory})?>
  softResetToNewChapter({
    required String characterId,
    bool summarizeBeforeReset = true,
    String? customOpening,
    String? title,
    int greetingIndex = 0,
  }) async {
    final char = _characters.where((c) => c.id == characterId).firstOrNull;
    if (char == null || retired(char)) return null;
    final previousSession = activeSession?.characterId == characterId
        ? activeSession
        : null;
    final previousMessages = previousSession != null
        ? List<ChatMessage>.of(_activeMessages)
        : const <ChatMessage>[];

    StoryMemoryEntry? summaryMemory;
    final hasSubstantiveChat = previousMessages.any(
      (m) =>
          m.role == 'user' ||
          (m.role == 'assistant' && m.extra['isGreeting'] != true),
    );
    final auxProfile = effectiveAuxiliaryProfile;
    if (summarizeBeforeReset &&
        hasSubstantiveChat &&
        auxProfile != null &&
        auxProfile.hasApiKey) {
      try {
        final summary = await StoryMemoryPlugin.summarizeStory(
          provider: llmProvider,
          profile: auxProfile,
          character: storyCharacter(char),
          messages: storyHistory(previousMessages),
          persona: _personaFor(previousSession),
        );
        if (summary.trim().isNotEmpty) {
          final now = DateTime.now().millisecondsSinceEpoch;
          summaryMemory = StoryMemoryEntry(
            id: 'mem_${_uuid.v4()}',
            characterId: char.id,
            sessionId:
                null, // Global so the new chapter inherits it automatically
            title: '${previousSession?.title ?? char.name} · 终章摘要',
            content: summary.trim(),
            tags: const ['终章摘要', '软重置'],
            enabled: true,
            importance: 9,
            createdAt: now,
            updatedAt: now,
          );
          await saveMemory(summaryMemory);
        }
      } catch (e) {
        _lastError = '软重置前总结失败（已跳过并继续开启新篇章）: $e';
      }
    }

    final selection = ++_selection;
    final now = DateTime.now().millisecondsSinceEpoch;
    final sessionId = 'chat_${_uuid.v4()}';
    final greetings = char.allGreetings;
    final messages = <ChatMessage>[];
    final trimmedCustom = customOpening?.trim() ?? '';

    if (trimmedCustom.isNotEmpty) {
      messages.add(
        ChatMessage(
          id: 'msg_${_uuid.v4()}',
          sessionId: sessionId,
          role: 'assistant',
          content: trimmedCustom,
          swipes: [trimmedCustom, ...greetings],
          swipeId: 0,
          timestamp: now,
          extra: const {'isGreeting': true, 'isChatBreakOpening': true},
        ),
      );
    } else if (greetings.isNotEmpty) {
      final idx = greetingIndex.clamp(0, greetings.length - 1);
      messages.add(
        ChatMessage(
          id: 'msg_${_uuid.v4()}',
          sessionId: sessionId,
          role: 'assistant',
          content: greetings[idx],
          swipes: List<String>.from(greetings),
          swipeId: idx,
          timestamp: now,
          extra: const {'isGreeting': true},
        ),
      );
    }

    final chapterCount = sessionsForCharacter(char.id).length + 1;
    final freshSession = ChatSession(
      id: sessionId,
      characterId: char.id,
      personaId: previousSession?.personaId ?? activePersona.id,
      presetId: previousSession?.presetId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : '${char.name} · 新篇章 #$chapterCount',
      worldBookIds: List<String>.from(
        previousSession?.worldBookIds ?? char.worldBookIds,
      ),
      createdAt: now,
      updatedAt: now,
      lastMessagePreview: messages.isNotEmpty
          ? _previewText(messages.first.activeContent)
          : null,
      extra: {
        'messageCount': messages.length,
        if (previousSession != null)
          'chatBreakFromSessionId': previousSession.id,
        if (previousSession?.wordRange != null)
          'wordRange': previousSession!.wordRange!.toJson(),
        if (previousSession != null &&
            previousSession.bracketStyle != 'default')
          'bracketStyle': previousSession.bracketStyle,
        if (previousSession != null)
          'actionOptions': previousSession.actionsEnabled,
      },
    );

    await repository.saveSession(freshSession);
    await repository.saveMessages(sessionId, messages);
    _sessions = await repository.listSessions();
    if (selection != _selection) {
      return (session: freshSession, summaryMemory: summaryMemory);
    }
    _activeCharacterId = char.id;
    _activeSessionId = freshSession.id;
    _activeMessages = messages;
    pluginManager.events.emit(LunaEvents.chatChanged, {
      'sessionId': freshSession.id,
      'characterId': char.id,
    });
    notifyListeners();
    return (session: freshSession, summaryMemory: summaryMemory);
  }

  Future<ChatMessage> _prepareInput(
    LunaCharacter char,
    ChatSession session,
    List<ChatMessage> history,
    String text,
  ) async {
    final payload = await pluginManager.runBeforeSend(
      MessageHookPayload(
        role: 'user',
        text: text,
        character: char,
        sessionId: session.id,
        depth: 0,
        macroContext: _buildMacroContext(
          char,
          history: history,
          persona: _personaFor(session),
        ),
        regexScripts: _regexScripts,
      ),
    );
    return ChatMessage(
      id: 'msg_${_uuid.v4()}',
      sessionId: session.id,
      role: 'user',
      content: payload.text,
      swipes: [payload.text],
      parentMessageId: history.lastOrNull?.id,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Builds a draft against a snapshot without selecting the chat or sending it.
  Future<PromptBuildResult> previewPreset(
    ChatCompletionPreset preset,
    ChatSession session, {
    String draftText = '',
  }) async {
    final char = _characters.firstWhere((c) => c.id == session.characterId);
    final history = session.id == _activeSessionId
        ? List<ChatMessage>.of(_activeMessages)
        : await repository.loadMessages(session.id);
    if (draftText.trim().isNotEmpty) {
      history.add(
        await _prepareInput(char, session, history, draftText.trim()),
      );
    }
    return _assemblePrompt(char, session, preset, history);
  }

  Future<PromptBuildResult> _assemblePrompt(
    LunaCharacter char,
    ChatSession session,
    ChatCompletionPreset preset,
    List<ChatMessage> history, {
    String? continuePrompt,
    String? rerollDirective,
  }) async {
    char = storyCharacter(char);
    history = storyHistory(history);
    final linked = {...char.worldBookIds, ...session.worldBookIds};
    final persona = _personaFor(session);
    final before = BeforePromptBuildContext(
      character: char,
      persona: persona,
      preset: preset,
      messages: history,
      worldBooks: _worldBooks.where((b) => linked.contains(b.id)).toList(),
      storyMemories: memoriesForSession(char.id, session.id),
      regexScripts: List.of(_regexScripts),
      customMacros: pluginManager.resolveCustomMacros(
        _buildMacroContext(char, history: history, persona: persona),
      ),
      extraInjections: [
        if (continuePrompt != null && continuePrompt.trim().isNotEmpty)
          PromptInjectionItem(
            role: 'user',
            position: 'end',
            identifier: 'luna:continue',
            content: continuePrompt.trim(),
          ),
      ],
    );
    await pluginManager.runBeforePromptBuild(before);
    final built = rustBridge.buildPrompt(
      character: char,
      persona: persona,
      preset: preset,
      messages: before.messages,
      worldBooks: before.worldBooks,
      storyMemories: before.storyMemories,
      regexScripts: before.regexScripts,
      wordRange: session.wordRange ?? preset.defaultRange,
      customOverlay: activeOverlayTextForCharacter(char.id),
      bracketStyle: session.bracketStyle,
      rerollDirective: rerollDirective,
      prefixCacheFriendly: _worldInfoPrefixCacheFriendly,
      extraInjections: before.extraInjections.map((e) => e.toJson()).toList(),
      customMacros: before.customMacros,
    );
    final after = AfterPromptBuildContext(
      character: char,
      persona: persona,
      preset: preset,
      promptMessages: built.messages,
      estimatedTokens: built.estimatedTokens,
    );
    await pluginManager.runAfterPromptBuild(after);
    return PromptBuildResult(
      messages: after.promptMessages,
      estimatedTokens: after.estimatedTokens,
      trimmedHistoryCount: built.trimmedHistoryCount,
      activatedWorldInfo: built.activatedWorldInfo,
    );
  }

  Future<void> _generateAssistantReply({
    required LunaCharacter char,
    required ChatSession session,
    String? appendSwipeToMessageId,
    String? input,
    String? continuePrompt,
    String? rerollDirective,
  }) async {
    final profile = activeProfile;
    if (profile == null) {
      _lastError = '请先在「设置 -> 模型连接」中配置 API Key';
      notifyListeners();
      return;
    }
    if (_replies.containsKey(session.id) || session.id != _activeSessionId) {
      return;
    }
    final reply = _Reply(_activeMessages, appendSwipeToMessageId);
    final preset = _presetById(session.presetId) ?? globalPreset;
    _invalidateSuggestions();
    _replies[session.id] = reply;
    _lastError = null;
    notifyListeners();
    try {
      if (input != null) {
        final userMsg = await _prepareInput(
          char,
          session,
          reply.messages,
          input,
        );
        if (_replies[session.id] != reply) return;
        pluginManager.events.emit(LunaEvents.messageSending, {
          'sessionId': session.id,
          'text': userMsg.content,
        });
        reply.messages = [...reply.messages, userMsg];
        if (_activeSessionId == session.id) _activeMessages = reply.messages;
        await _saveMessages(
          session.id,
          reply.messages,
          preview: userMsg.content,
        );
        pluginManager.events.emit(LunaEvents.messageSent, {
          'sessionId': session.id,
          'messageId': userMsg.id,
        });
        notifyListeners();
      }
      if (reply.token.isCancelled) return;
      final history = reply.messages
          .where((m) => m.id != appendSwipeToMessageId)
          .toList();
      final prompt = await _assemblePrompt(
        char,
        session,
        preset,
        history,
        continuePrompt: continuePrompt,
        rerollDirective: rerollDirective,
      );
      if (reply.token.isCancelled) return;
      await _consumeReply(reply, char, session, profile, preset, prompt);
    } finally {
      if (_replies[session.id] == reply) _replies.remove(session.id);
      notifyListeners();
    }
  }

  Future<void> _consumeReply(
    _Reply reply,
    LunaCharacter char,
    ChatSession session,
    ConnectionProfile profile,
    ChatCompletionPreset preset,
    PromptBuildResult prompt,
  ) async {
    final appendSwipeToMessageId = reply.replacing;
    final cancelToken = reply.token;
    final contentBuf = StringBuffer();
    final reasoningBuf = StringBuffer();
    String? streamError;

    try {
      await for (final chunk in llmProvider.streamChat(
        profile: profile,
        messages: prompt.messages,
        preset: preset,
        cancelToken: cancelToken,
      )) {
        if (chunk.error != null) {
          streamError = chunk.error;
          break;
        }
        if (chunk.reasoningDelta.isNotEmpty) {
          reasoningBuf.write(chunk.reasoningDelta);
          reply.reasoning = reasoningBuf.toString();
          if (_activeSessionId == session.id) notifyListeners();
        }
        if (chunk.contentDelta.isNotEmpty) {
          contentBuf.write(chunk.contentDelta);
          reply.content = contentBuf.toString();
          if (_activeSessionId == session.id) notifyListeners();
        }
      }
    } catch (e) {
      streamError = e.toString();
    }

    if (_replies[session.id] != reply) return;
    if (contentBuf.isEmpty ||
        (appendSwipeToMessageId != null &&
            (cancelToken.isCancelled || streamError != null))) {
      if (_activeSessionId == session.id) _lastError = streamError;
      return;
    }

    // Run onAfterReceive plugin hooks (e.g. ReasoningFoldPlugin)
    final received = await pluginManager.runAfterReceive(
      MessageHookPayload(
        role: 'assistant',
        text: contentBuf.toString(),
        reasoning: reasoningBuf.isEmpty ? null : reasoningBuf.toString(),
        character: char,
        sessionId: session.id,
        depth: 0,
        macroContext: _buildMacroContext(
          char,
          history: reply.messages,
          persona: _personaFor(session),
        ),
        regexScripts: _regexScripts,
      ),
    );

    if (_replies[session.id] != reply ||
        (appendSwipeToMessageId != null && cancelToken.isCancelled)) {
      return;
    }
    final finalText = received.text.trim().isNotEmpty
        ? received.text
        : contentBuf.toString();
    final finalReasoning = received.reasoning;

    if (appendSwipeToMessageId != null) {
      final idx = reply.messages.indexWhere(
        (m) => m.id == appendSwipeToMessageId,
      );
      if (idx >= 0) {
        final orig = reply.messages[idx];
        final swipes = [
          ...(orig.swipes.isEmpty ? [orig.content] : orig.swipes),
          finalText,
        ];
        final rSwipes = List<String?>.from(orig.reasoningSwipes);
        while (rSwipes.length < swipes.length - 1) {
          rSwipes.add(null);
        }
        rSwipes.add(finalReasoning);
        final next = List<ChatMessage>.from(reply.messages);
        next[idx] = orig.copyWith(
          content: finalText,
          swipes: swipes,
          swipeId: swipes.length - 1,
          reasoningSwipes: rSwipes,
        );
        reply.messages = next;
      }
    } else {
      final aiMsg = ChatMessage(
        id: 'msg_${_uuid.v4()}',
        sessionId: session.id,
        role: 'assistant',
        content: finalText,
        swipes: [finalText],
        swipeId: 0,
        reasoningSwipes: [finalReasoning],
        parentMessageId: reply.messages.isNotEmpty
            ? reply.messages.last.id
            : null,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      reply.messages = [...reply.messages, aiMsg];
    }

    await _saveMessages(session.id, reply.messages, preview: finalText);
    if (_activeSessionId == session.id) _activeMessages = reply.messages;
    pluginManager.events.emit(LunaEvents.messageReceived, {
      'sessionId': session.id,
      'characterId': char.id,
    });
  }

  /// Synchronously processes a message for display (macros, reasoning fold, regex, story text).
  ProcessedMessageDisplay processMessageForDisplay(
    ChatMessage message, {
    int depth = 0,
  }) {
    final char = activeCharacter;
    final macroCtx = char != null
        ? _buildMacroContext(char)
        : const <String, dynamic>{};
    var text = rustBridge.applyMacros(message.activeContent, macroCtx);
    String? reasoning = message.activeReasoning;
    bool closed = true;

    // 1. Reasoning fold plugin
    if (message.role == 'assistant' &&
        pluginManager.isEnabled('luna.reasoning-fold')) {
      final res = rustBridge.extractReasoning(text);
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

    // 2. Regex processor plugin
    final displayScripts = [
      if (pluginManager.isEnabled('luna.regex-processor')) ..._regexScripts,
      ...activePreset.regexScripts.where(
        (s) => s.appliesToDisplay && !s.unsupportedDisplay,
      ),
    ];
    if (displayScripts.isNotEmpty) {
      text = rustBridge.applyRegex(
        text: text,
        scripts: displayScripts,
        placement: message.role == 'user' ? 1 : 2,
        isDisplay: true,
        depth: depth,
        macroContext: macroCtx,
        characterId: char?.id,
      );
    }

    if (message.role == 'assistant') text = storyText(text);

    return ProcessedMessageDisplay(
      text: text,
      reasoning: reasoning,
      reasoningClosed: closed,
    );
  }

  Future<void> _saveActiveSessionMessages({String? preview}) async {
    if (_activeSessionId == null) return;
    final reply = _reply;
    if (reply != null) reply.messages = _activeMessages;
    await _saveMessages(_activeSessionId!, _activeMessages, preview: preview);
  }

  Future<void> _saveMessages(
    String id,
    List<ChatMessage> messages, {
    String? preview,
  }) async {
    await repository.saveMessages(id, messages);
    final idx = _sessions.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      final updated = _sessions[idx].copyWith(
        updatedAt: DateTime.now().millisecondsSinceEpoch,
        lastMessagePreview: preview != null
            ? _previewText(preview)
            : _sessions[idx].lastMessagePreview,
        extra: {..._sessions[idx].extra, 'messageCount': messages.length},
      );
      await repository.saveSession(updated);
      _sessions = await repository.listSessions();
    }
  }

  // =========================================================================
  // Story Memory & Reply Inspiration
  // =========================================================================

  Future<void> saveMemory(StoryMemoryEntry entry) async {
    await repository.saveMemory(entry);
    _memories = await repository.listMemories();
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    await repository.deleteMemory(id);
    _memories = await repository.listMemories();
    notifyListeners();
  }

  Future<void> toggleMemory(String id) async {
    final idx = _memories.indexWhere((m) => m.id == id);
    if (idx < 0) return;
    final updated = _memories[idx].copyWith(
      enabled: !_memories[idx].enabled,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await saveMemory(updated);
  }

  /// Toggles a memory entry between character-global scope (`sessionId == null`)
  /// and current-session scope (`sessionId == targetSessionId`).
  Future<void> setMemoryGlobalScope(
    String id, {
    required bool isGlobal,
    String? sessionId,
  }) async {
    final idx = _memories.indexWhere((m) => m.id == id);
    if (idx < 0) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final targetSession = sessionId ?? _activeSessionId;
    final updated = isGlobal || targetSession == null
        ? _memories[idx].copyWith(clearSessionId: true, updatedAt: now)
        : _memories[idx].copyWith(sessionId: targetSession, updatedAt: now);
    await saveMemory(updated);
  }

  Future<StoryMemoryEntry?> summarizeActiveChatToMemory({
    bool isGlobal = true,
  }) async {
    final char = activeCharacter;
    final session = activeSession;
    final profile = effectiveAuxiliaryProfile;
    if (char == null ||
        session == null ||
        profile == null ||
        _activeMessages.isEmpty) {
      _lastError = '请先配置可用的模型连接并开始对话后再生成剧情记忆';
      notifyListeners();
      return null;
    }

    try {
      final summary = await StoryMemoryPlugin.summarizeStory(
        provider: llmProvider,
        profile: profile,
        character: storyCharacter(char),
        messages: storyHistory(_activeMessages),
        persona: activePersona,
      );
      final now = DateTime.now().millisecondsSinceEpoch;
      final entry = StoryMemoryEntry(
        id: 'mem_${_uuid.v4()}',
        characterId: char.id,
        sessionId: isGlobal ? null : session.id,
        title: '${char.name} · 剧情摘要 (${_activeMessages.length}轮)',
        content: summary.trim(),
        tags: const ['AI摘要'],
        enabled: true,
        importance: 8,
        createdAt: now,
        updatedAt: now,
      );
      await saveMemory(entry);
      return entry;
    } catch (e) {
      _lastError = '生成剧情记忆失败: $e';
      notifyListeners();
      return null;
    }
  }

  /// Uses the auxiliary (or fallback primary) LLM to distill selected turns into a crisp Event Bond.
  Future<({String title, String content, List<String> keywords})?>
  distillEventBond(List<ChatMessage> selectedMessages) async {
    final char = activeCharacter;
    final profile = effectiveAuxiliaryProfile;
    if (char == null ||
        profile == null ||
        !profile.hasApiKey ||
        selectedMessages.isEmpty) {
      _lastError = '请先配置可用的 API Key 并选择至少一条对话消息';
      notifyListeners();
      return null;
    }
    try {
      return await StoryMemoryPlugin.distillEventBond(
        provider: llmProvider,
        profile: profile,
        character: storyCharacter(char),
        selectedMessages: storyHistory(selectedMessages),
        persona: activePersona,
      );
    } catch (e) {
      _lastError = '提炼事件羁绊失败: $e';
      notifyListeners();
      return null;
    }
  }

  /// Saves an Event Bond into Story Memory and optionally syncs it into the character's World Info book.
  Future<StoryMemoryEntry> addEventBond({
    required String characterId,
    required String title,
    required String content,
    List<String> keywords = const [],
    bool alsoSaveToWorldInfo = false,
    bool isGlobal = true,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final entry = StoryMemoryEntry(
      id: 'mem_${_uuid.v4()}',
      characterId: characterId,
      sessionId: isGlobal ? null : _activeSessionId,
      title: title.trim().isEmpty ? '事件羁绊' : title.trim(),
      content: content.trim(),
      tags: ['事件羁绊', ...keywords.take(3)],
      enabled: true,
      importance: 9,
      createdAt: now,
      updatedAt: now,
    );
    await saveMemory(entry);
    if (alsoSaveToWorldInfo) {
      await promoteMemoryToWorldInfo(entry, keywords: keywords);
    }
    return entry;
  }

  /// Promotes a Story Memory entry into a SillyTavern WorldInfo entry bound to the character.
  Future<WorldInfoBook> promoteMemoryToWorldInfo(
    StoryMemoryEntry memory, {
    List<String>? keywords,
  }) async {
    final char = _characters
        .where((c) => c.id == memory.characterId)
        .firstOrNull;
    final charName = char?.name ?? '角色';
    final bookId = 'wb_bonds_${memory.characterId}';
    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanedKeys = (keywords ?? const <String>[])
        .map((k) => k.trim())
        .where((k) => k.isNotEmpty)
        .toList();

    final newEntry = WorldInfoEntry(
      id: 'wi_${_uuid.v4()}',
      keys: cleanedKeys,
      content: memory.content.trim(),
      comment: memory.title.trim(),
      enabled: true,
      constant: cleanedKeys.isEmpty,
      selective: false,
      order: 120,
      position: WorldInfoPosition.afterChar,
    );

    final existing = _worldBooks.where((b) => b.id == bookId).firstOrNull;
    final book = existing != null
        ? existing.copyWith(
            entries: [...existing.entries, newEntry],
            updatedAt: now,
          )
        : WorldInfoBook(
            id: bookId,
            name: '$charName · 事件羁绊书',
            description: '由对话中沉淀的永久事件羁绊自动归档（支持 SillyTavern 世界书导出）',
            entries: [newEntry],
            createdAt: now,
            updatedAt: now,
          );
    await saveWorldBook(book);

    if (char != null && !char.worldBookIds.contains(book.id)) {
      await saveCharacter(
        char.copyWith(worldBookIds: [...char.worldBookIds, book.id]),
      );
    }
    return book;
  }

  int _suggestionRevision = 0;
  String? _suggestionError;
  int get suggestionRevision => _suggestionRevision;
  String? get suggestionError => _suggestionError;
  bool get actionsEnabled =>
      activeSession?.actionsEnabled == true &&
      pluginManager.isEnabled('luna.reply-inspiration');

  Future<void> setActionOptions(String sessionId, bool enabled) async {
    final session = _sessions.firstWhere((s) => s.id == sessionId);
    if (enabled && !pluginManager.isEnabled('luna.reply-inspiration')) return;
    await repository.saveSession(
      session.copyWith(extra: {...session.extra, 'actionOptions': enabled}),
    );
    _sessions = await repository.listSessions();
    if (_activeSessionId == sessionId) _invalidateSuggestions();
    notifyListeners();
  }

  void _invalidateSuggestions() {
    _suggestionRevision++;
    _suggestionError = null;
    _replySuggestions = [];
    _isGeneratingSuggestions = false;
  }

  @override
  void dispose() {
    _invalidateSuggestions();
    super.dispose();
  }

  void leaveSuggestions(String? sessionId) {
    if (sessionId == _activeSessionId) _invalidateSuggestions();
  }

  Future<List<String>> generateReplySuggestions() async {
    final char = activeCharacter;
    final profile = effectiveAuxiliaryProfile;
    final sessionId = _activeSessionId;
    if (!actionsEnabled ||
        char == null ||
        isStreaming ||
        isGeneratingSuggestions) {
      return const [];
    }
    _invalidateSuggestions();
    if (profile == null || !profile.hasApiKey) {
      _suggestionError = '请先在模型连接中配置可用的 API Key';
      notifyListeners();
      return const [];
    }
    final revision = _suggestionRevision;
    bool current() =>
        revision == _suggestionRevision &&
        sessionId == _activeSessionId &&
        actionsEnabled;
    _isGeneratingSuggestions = true;
    notifyListeners();
    try {
      final result = await ReplyInspirationPlugin.generateSuggestions(
        provider: llmProvider,
        profile: profile,
        character: storyCharacter(char),
        messages: storyHistory(_activeMessages),
        persona: activePersona,
      );
      if (!current()) return const [];
      if (result.length != 3) {
        _suggestionError = '没有收到三条有效建议，请重试';
        return const [];
      }
      _replySuggestions = result;
      return result;
    } catch (_) {
      if (current()) _suggestionError = '获取建议失败，请检查模型连接';
      return const [];
    } finally {
      if (current()) {
        _isGeneratingSuggestions = false;
        notifyListeners();
      }
    }
  }

  void clearReplySuggestions() {
    _invalidateSuggestions();
    notifyListeners();
  }

  // =========================================================================
  // Character CRUD, AI Creation Wizard, BYOK Image Gen, V2 Import/Export
  // =========================================================================

  Future<void> saveCharacter(LunaCharacter character) async {
    final updated = character.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await repository.saveCharacter(updated);
    _characters = await repository.listCharacters();
    notifyListeners();
  }

  Future<void> deleteCharacter(String id) async {
    await repository.deleteCharacter(id);
    _characters = await repository.listCharacters();
    if (_activeCharacterId == id) _activeCharacterId = null;
    notifyListeners();
  }

  Future<void> togglePinCharacter(String id) async {
    final idx = _characters.indexWhere((c) => c.id == id);
    if (idx < 0) return;
    await saveCharacter(
      _characters[idx].copyWith(pinned: !_characters[idx].pinned),
    );
  }

  /// Imports a SillyTavern V2/V3 PNG character card, saves its PNG image locally as avatar,
  /// and extracts any embedded `characterBook` if present.
  Future<LunaCharacter> importCharacterPngBytes(Uint8List pngBytes) async {
    final parsed = rustBridge.parseCharacterPngBytes(pngBytes);
    final savedAvatar = await repository.saveMediaBytes(
      pngBytes,
      extension: 'png',
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    final char = parsed.copyWith(
      id: 'char_${_uuid.v4()}',
      avatar: savedAvatar,
      cover: savedAvatar,
      createdAt: now,
      updatedAt: now,
      isBuiltin: false,
    );
    await saveCharacter(char);
    return char;
  }

  Future<LunaCharacter> importCharacterJson(String rawJson) async {
    final parsed = rustBridge.parseCharacterJson(rawJson);
    final now = DateTime.now().millisecondsSinceEpoch;
    final char = parsed.copyWith(
      id: 'char_${_uuid.v4()}',
      createdAt: now,
      updatedAt: now,
      isBuiltin: false,
    );
    await saveCharacter(char);
    return char;
  }

  Uint8List exportCharacterPngBytes(
    LunaCharacter character, {
    Uint8List? avatarPngBytes,
  }) {
    return repository.exportCharacterToPng(
      character,
      avatarPngBytes: avatarPngBytes,
    );
  }

  /// AI 1-click character card generator from a short user idea.
  Future<LunaCharacter> generateCharacterDraft(String idea) async {
    final profile = activeProfile;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (profile == null || !profile.hasApiKey) {
      throw Exception('请先在「设置 -> 模型连接」中填写 API Key 再使用 AI 一键生成角色');
    }

    final raw = await llmProvider.completeChat(
      profile: profile,
      messages: [
        const ChatMessageInput(
          role: 'system',
          content: '你是专业互动故事角色卡设计师。根据用户的灵感，生成一张高质量中文 SillyTavern V2 角色卡 JSON，严格只输出纯 JSON 对象（不要 markdown 代码块），包含字段：name, category (从 古风/科幻/都市/奇幻/校园/悬疑 中选一), tagline, tags (字符串数组), description, personality, scenario, first_mes, alternate_greetings (2条字符串数组), system_prompt, mes_example, image_prompt (英文绘画面向立绘提示词)。开场与示例使用普通叙述、（动作）和“对白”，不要生成状态面板或标签。',
        ),
        ChatMessageInput(role: 'user', content: '角色灵感：$idea'),
      ],
      preset: defaultChatPreset.copyWith(temperature: 0.85, maxTokens: 1600),
    );

    final cleaned = _extractJsonObject(raw);
    final decoded = jsonDecode(cleaned) as Map<String, dynamic>;
    return LunaCharacter.fromJson({
      ...decoded,
      'id': 'char_${_uuid.v4()}',
      'creator': 'AI 灵感工坊',
      'createdAt': now,
      'updatedAt': now,
      'extensions': {
        if (decoded['image_prompt'] != null)
          'luna_image_prompt': decoded['image_prompt'],
      },
    });
  }

  /// Generates a portrait image via the active profile's BYOK image endpoint and saves it locally.
  Future<ImageGenResult> generateCharacterImage(
    String prompt, {
    String aspectRatio = '3:4',
  }) async {
    final profile = activeProfile;
    if (profile == null) {
      throw Exception('请先配置支持生图的模型连接（如硅基流动 Flux 或 OpenAI）');
    }
    return llmProvider.generateImage(
      profile,
      prompt: prompt,
      aspectRatio: aspectRatio,
      saveDirectory: repository.mediaDirectory.path,
    );
  }

  // =========================================================================
  // World Info, Presets, Personas, Regex, Profiles, Plugins, Backup
  // =========================================================================

  Future<void> saveWorldBook(WorldInfoBook book) async {
    await repository.saveWorldBook(
      book.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch),
    );
    _worldBooks = await repository.listWorldBooks();
    notifyListeners();
  }

  Future<void> deleteWorldBook(String id) async {
    await repository.deleteWorldBook(id);
    _worldBooks = await repository.listWorldBooks();
    notifyListeners();
  }

  Future<WorldInfoBook> importWorldInfoJson(
    String rawJson, {
    String? name,
  }) async {
    final book = rustBridge.importWorldInfoJson(rawJson, name: name);
    await saveWorldBook(book);
    return book;
  }

  String exportWorldInfoJson(WorldInfoBook book) =>
      const JsonEncoder.withIndent('  ').convert(book.toSTJson());

  Future<void> setActivePreset(String id) async {
    if (_presetById(id) == null) throw ArgumentError.value(id, 'id');
    await repository.saveSettings({..._settings, 'activePresetId': id});
    _settings['activePresetId'] = _activePresetId = id;
    notifyListeners();
  }

  Future<void> setSessionPreset(String? id) async {
    final session = activeSession;
    if (session == null) throw StateError('未选择聊天');
    if (id != null && _presetById(id) == null) {
      throw ArgumentError.value(id, 'id');
    }
    await repository.saveSession(
      session.copyWith(presetId: id, followDefault: id == null),
    );
    _sessions = await repository.listSessions();
    notifyListeners();
  }

  Future<void> savePreset(ChatCompletionPreset preset) async {
    await repository.savePreset(
      preset.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch),
    );
    _presets = await repository.listPresets();
    notifyListeners();
  }

  Future<void> deletePreset(String id, {String? replacementId}) async {
    if (_presets.length <= 1) throw StateError('至少保留一份预设');
    if (globalPreset.id == id) {
      if (replacementId == null || replacementId == id) {
        throw StateError('请选择新的默认预设');
      }
      await setActivePreset(replacementId);
    }
    if (_sessions.any((s) => s.presetId == id)) {
      await repository.unpinPreset(id);
      _sessions = await repository.listSessions();
    }
    await repository.deletePreset(id);
    _presets = await repository.listPresets();
    notifyListeners();
  }

  Future<ChatCompletionPreset> importPresetJson(
    String rawJson, {
    String? name,
  }) async {
    final source = rustBridge.importPresetJson(rawJson, name: name);
    final now = DateTime.now().millisecondsSinceEpoch;
    final base = source.name.trim().isEmpty ? '导入的预设' : source.name.trim();
    final names = _presets.map((p) => p.name).toSet();
    var unique = base;
    for (var i = 2; names.contains(unique); i++) {
      unique = '$base ($i)';
    }
    final preset = source.copyWith(
      id: 'preset_${_uuid.v4()}',
      name: unique,
      createdAt: now,
      updatedAt: now,
    );
    await savePreset(preset);
    return preset;
  }

  String exportPresetJson(ChatCompletionPreset preset) =>
      const JsonEncoder.withIndent('  ').convert(preset.toSTJson());

  Future<void> setActivePersona(String id) async {
    _activePersonaId = id;
    await _persistSettings();
    notifyListeners();
  }

  Future<void> savePersona(Persona persona) async {
    await repository.savePersona(
      persona.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch),
    );
    _personas = await repository.listPersonas();
    notifyListeners();
  }

  Future<void> deletePersona(String id) async {
    await repository.deletePersona(id);
    _personas = await repository.listPersonas();
    notifyListeners();
  }

  Future<void> saveRegexScript(RegexScript script) async {
    await repository.saveRegexScript(script);
    _regexScripts = await repository.listRegexScripts();
    notifyListeners();
  }

  Future<void> deleteRegexScript(String id) async {
    await repository.deleteRegexScript(id);
    _regexScripts = await repository.listRegexScripts();
    notifyListeners();
  }

  Future<List<RegexScript>> importRegexScriptsJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    final imported = <RegexScript>[];
    if (decoded is List) {
      for (final item in decoded.whereType<Map>()) {
        imported.add(RegexScript.fromJson(Map<String, dynamic>.from(item)));
      }
    } else if (decoded is Map) {
      imported.add(RegexScript.fromJson(Map<String, dynamic>.from(decoded)));
    }
    for (final s in imported) {
      await repository.saveRegexScript(s);
    }
    _regexScripts = await repository.listRegexScripts();
    notifyListeners();
    return imported;
  }

  Future<void> setActiveProfile(String id) async {
    _activeProfileId = id;
    await _persistSettings();
    notifyListeners();
  }

  Future<void> setAuxiliaryProfile(String? id) async {
    _auxiliaryProfileId = (id != null && id.trim().isNotEmpty)
        ? id.trim()
        : null;
    await _persistSettings();
    notifyListeners();
  }

  Future<void> setWorldInfoPrefixCacheFriendly(bool enabled) async {
    _worldInfoPrefixCacheFriendly = enabled;
    await _persistSettings();
    notifyListeners();
  }

  Future<void> saveProfile(ConnectionProfile profile) async {
    await repository.saveProfile(
      profile.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch),
    );
    _profiles = await repository.listProfiles();
    _activeProfileId ??= profile.id;
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    await repository.deleteProfile(id);
    _profiles = await repository.listProfiles();
    bool settingsChanged = false;
    if (_activeProfileId == id) {
      _activeProfileId = _profiles.isNotEmpty ? _profiles.first.id : null;
      settingsChanged = true;
    }
    if (_auxiliaryProfileId == id) {
      _auxiliaryProfileId = null;
      settingsChanged = true;
    }
    if (settingsChanged) {
      await _persistSettings();
    }
    notifyListeners();
  }

  Future<List<String>> fetchModelsForProfile(ConnectionProfile profile) =>
      llmProvider.listModels(profile);

  Future<ConnectionTestResult> testProfileConnection(
    ConnectionProfile profile,
  ) => llmProvider.testConnection(profile);

  Future<void> togglePlugin(String pluginId, bool enabled) async {
    await pluginManager.setEnabled(pluginId, enabled);
    if (pluginId == 'luna.reply-inspiration' && !enabled) {
      _invalidateSuggestions();
    }
    themeManager.syncPluginThemes(pluginManager.pluginThemes);
    notifyListeners();
  }

  Future<void> setPluginSetting(
    String pluginId,
    String key,
    dynamic value,
  ) async {
    await pluginManager.setPluginConfigValue(pluginId, key, value);
    notifyListeners();
  }

  Future<ExternalPluginPackage> importExternalPluginJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('插件包 JSON 必须是一个对象');
    }
    final pkg = ExternalPluginPackage.fromJson(
      Map<String, dynamic>.from(decoded),
    );
    await repository.saveExternalPlugin(pkg);
    await pluginManager.registerExternalPackage(pkg);
    _externalPlugins = await repository.listExternalPlugins();
    themeManager.syncPluginThemes(pluginManager.pluginThemes);
    notifyListeners();
    return pkg;
  }

  Future<void> deleteExternalPlugin(String pluginId) async {
    await pluginManager.unregister(pluginId);
    await repository.deleteExternalPlugin(pluginId);
    _externalPlugins = await repository.listExternalPlugins();
    themeManager.syncPluginThemes(pluginManager.pluginThemes);
    notifyListeners();
  }

  Future<String> exportBackupJson({bool includeApiKeys = true}) async {
    final payload = await repository.exportBackup();
    final json = payload.toJson();
    if (!includeApiKeys && json['profiles'] is List) {
      json['profiles'] = (json['profiles'] as List).map((item) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          map['apiKey'] = '';
          if (map['imageGen'] is Map) {
            final img = Map<String, dynamic>.from(map['imageGen'] as Map);
            img['apiKey'] = '';
            map['imageGen'] = img;
          }
          return map;
        }
        return item;
      }).toList();
    }
    return const JsonEncoder.withIndent('  ').convert(json);
  }

  Future<void> importBackupJson(String rawJson, {bool merge = false}) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('无效的备份 JSON 文件');
    }
    final payload = LunaBackupPayload.fromJson(
      Map<String, dynamic>.from(decoded),
    );
    await repository.importBackup(payload, merge: merge);
    await _reloadAllCollections();
    final customThemes = await repository.listCustomThemes();
    themeManager.hydrate(
      customThemes: customThemes,
      pluginThemes: pluginManager.pluginThemes,
      activeThemeId: _settings['activeThemeId']?.toString(),
    );
    notifyListeners();
  }

  Future<String?> exportActiveChatJsonl() async {
    final session = activeSession;
    final char = activeCharacter;
    if (session == null || char == null) return null;
    return repository.exportChatToJsonl(
      session: session,
      character: char,
      persona: activePersona,
    );
  }

  Future<String?> exportActiveChatTxt() async {
    final session = activeSession;
    final char = activeCharacter;
    if (session == null || char == null) return null;
    return repository.exportChatToTxt(
      session: session,
      character: char,
      persona: activePersona,
    );
  }

  // =========================================================================
  // Internal Helpers
  // =========================================================================

  Map<String, dynamic> _buildMacroContext(
    LunaCharacter char, {
    List<ChatMessage>? history,
    Persona? persona,
  }) {
    persona ??= activePersona;
    String lastMsg = '';
    String lastUser = '';
    String lastChar = '';
    for (final m in (history ?? _activeMessages).reversed) {
      final t = m.role == 'assistant'
          ? storyText(m.activeContent)
          : m.activeContent;
      if (lastMsg.isEmpty && t.isNotEmpty) lastMsg = t;
      if (m.role == 'user' && lastUser.isEmpty && t.isNotEmpty) lastUser = t;
      if (m.role == 'assistant' && lastChar.isEmpty && t.isNotEmpty) {
        lastChar = t;
      }
      if (lastUser.isNotEmpty && lastChar.isNotEmpty) break;
    }
    return {
      'char': char.name,
      'user': persona.name,
      'persona': persona.description,
      'description': char.description,
      'personality': char.personality,
      'scenario': char.scenario,
      'lastMessage': lastMsg,
      'lastUserMessage': lastUser,
      'lastCharMessage': lastChar,
    };
  }

  String _previewText(String raw) {
    final singleLine = storyText(raw)
        .replaceAll(RegExp(r'```[\s\S]*?```'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return singleLine.length > 60
        ? '${singleLine.substring(0, 60)}...'
        : singleLine;
  }

  String _extractJsonObject(String raw) {
    final trimmed = raw.trim();
    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return trimmed.substring(start, end + 1);
    }
    return trimmed;
  }
}
