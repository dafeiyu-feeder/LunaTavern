import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import '../../data/catalog.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/seed_characters.dart';
import '../../models/models.dart';
import '../contracts/modes.dart';
import '../rust_bridge.dart';

/// Mode 1 (Pure Local) atomic JSON file storage repository.
///
/// Stores each collection in its own JSON file under `<appDocs>/luna_tavern/`
/// and each chat session's messages under `<appDocs>/luna_tavern/chats/<sessionId>.json`,
/// using write-to-temp + rename for atomic crash-safe persistence.
class LocalDataRepository implements DataRepository {
  final Directory? _overrideBaseDir;
  final RustBridge _bridge;

  Directory? _rootDir;
  Directory? _chatsDir;
  Directory? _mediaDir;
  bool _initialized = false;

  LocalDataRepository({
    Directory? baseDirectory,
    RustBridge? rustBridge,
  })  : _overrideBaseDir = baseDirectory,
        _bridge = rustBridge ?? RustBridge.instance;

  Directory get rootDirectory {
    if (_rootDir == null) {
      throw StateError('LocalDataRepository has not been initialized');
    }
    return _rootDir!;
  }

  Directory get mediaDirectory {
    if (_mediaDir == null) {
      throw StateError('LocalDataRepository has not been initialized');
    }
    return _mediaDir!;
  }

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    final base = _overrideBaseDir ?? await getApplicationDocumentsDirectory();
    _rootDir = Directory('${base.path}/luna_tavern');
    _chatsDir = Directory('${_rootDir!.path}/chats');
    _mediaDir = Directory('${_rootDir!.path}/media');

    await _rootDir!.create(recursive: true);
    await _chatsDir!.create(recursive: true);
    await _mediaDir!.create(recursive: true);

    await _seedIfFirstLaunch();
    await _installPreset();
    _initialized = true;
  }

  Future<void> _seedIfFirstLaunch() async {
    final settings = await loadSettings();
    if (settings['seeded_v1'] == true) return;

    final existingChars = await _readListFile('characters.json', LunaCharacter.fromJson);
    if (existingChars.isEmpty && !await _file('characters.json').exists()) {
      await _writeJsonAtomic('characters.json', kSeedCharacters.map((e) => e.toJson()).toList());
    }

    final existingBooks = await _readListFile('world_books.json', WorldInfoBook.fromJson);
    if (existingBooks.isEmpty) {
      await _writeJsonAtomic('world_books.json', kSeedWorldBooks.map((e) => e.toJson()).toList());
    }

    final existingPresets = await _readListFile('presets.json', ChatCompletionPreset.fromJson);
    if (existingPresets.isEmpty) {
      await _writeJsonAtomic('presets.json', [defaultChatPreset.toJson()]);
    }

    final existingPersonas = await _readListFile('personas.json', Persona.fromJson);
    if (existingPersonas.isEmpty) {
      await _writeJsonAtomic('personas.json', [kDefaultPersona.toJson()]);
    }

    final existingProfiles = await _readListFile('profiles.json', ConnectionProfile.fromJson);
    if (existingProfiles.isEmpty) {
      await _writeJsonAtomic('profiles.json', kStarterProfiles.map((e) => e.toJson()).toList());
    }

    settings['seeded_v1'] = true;
    settings.putIfAbsent('activeThemeId', () => kBuiltinDarkTheme.id);
    settings.putIfAbsent('activeMode', () => AppMode.local.value);
    settings.putIfAbsent('discoverViewMode', () => 'xingye');
    settings.putIfAbsent('activePresetId', () => defaultChatPreset.id);
    settings.putIfAbsent('activePersonaId', () => kDefaultPersona.id);
    settings.putIfAbsent('activeProfileId', () => kStarterProfiles.first.id);
    await saveSettings(settings);
  }

  Future<void> _installPreset() async {
    final settings = await loadSettings();
    if (settings['hfeilong_v1'] == true) return;
    const id = 'luna.hfeilong.v1';
    // Append the new preset without normalizing a player's existing JSON.
    final file = _file('presets.json');
    final rows = await file.exists() ? jsonDecode(await file.readAsString()) : [];
    if (rows is! List || rows.any((row) => row is! Map)) {
      throw const FormatException('预设列表中有无效条目');
    }
    if (!rows.any((row) => row['id'] == id)) {
      final raw = await rootBundle.loadString('assets/presets/hfeilong.json');
      final preset = ChatCompletionPreset.fromJson(jsonDecode(raw)).copyWith(id: id);
      await _writeJsonAtomic('presets.json', [...rows, preset.toJson()]);
    }
    await saveSettings({...settings, 'hfeilong_v1': true});
  }

  File _file(String name) => File('${rootDirectory.path}/$name');
  File _chatFile(String sessionId) {
    final safeId = sessionId.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return File('${_chatsDir!.path}/$safeId.json');
  }

  Future<void> _writeJsonAtomic(String relativeFile, Object data) async {
    final target = _file(relativeFile);
    await _writeFileAtomic(target, jsonEncode(data));
  }

  Future<void> _writeFileAtomic(File target, String contents) async {
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp.${DateTime.now().microsecondsSinceEpoch}');
    await tmp.writeAsString(contents, flush: true);
    await tmp.rename(target.path);
  }

  Future<List<T>> _readListFile<T>(
    String filename,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final f = _file(filename);
    if (!await f.exists()) return [];
    try {
      final raw = await f.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Expected a JSON array');
      }
      if ((T == ChatCompletionPreset || T == LunaCharacter) &&
          decoded.any((item) => item is! Map)) {
        throw const FormatException('预设列表中有无效条目');
      }
      return decoded.whereType<Map>().map((m) => fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (_) {
      // Seeding an empty collection would overwrite a damaged preset library.
      if (T == ChatCompletionPreset || T == LunaCharacter) rethrow;
      return [];
    }
  }

  Future<void> _upsertInList<T>(
    String filename,
    T item,
    String Function(T) getId,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final list = await _readListFile(filename, fromJson);
    final id = getId(item);
    final idx = list.indexWhere((e) => getId(e) == id);
    if (idx >= 0) {
      list[idx] = item;
    } else {
      list.insert(0, item);
    }
    await _writeJsonAtomic(filename, list.map(toJson).toList());
  }

  Future<void> _deleteFromList<T>(
    String filename,
    String id,
    String Function(T) getId,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final list = await _readListFile(filename, fromJson);
    list.removeWhere((e) => getId(e) == id);
    await _writeJsonAtomic(filename, list.map(toJson).toList());
  }

  // --- Characters ---

  @override
  Future<List<LunaCharacter>> listCharacters() async {
    final chars = await _readListFile('characters.json', LunaCharacter.fromJson);
    chars.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return chars.map(catalogCharacter).toList();
  }

  @override
  Future<void> saveCharacter(LunaCharacter character) => _upsertInList(
        'characters.json',
        character,
        (c) => c.id,
        LunaCharacter.fromJson,
        (c) => c.toJson(),
      );

  @override
  Future<void> deleteCharacter(String id) => _deleteFromList(
        'characters.json',
        id,
        (c) => c.id,
        LunaCharacter.fromJson,
        (c) => c.toJson(),
      );

  // --- World Info Books ---

  @override
  Future<List<WorldInfoBook>> listWorldBooks() => _readListFile('world_books.json', WorldInfoBook.fromJson);

  @override
  Future<void> saveWorldBook(WorldInfoBook book) => _upsertInList(
        'world_books.json',
        book,
        (b) => b.id,
        WorldInfoBook.fromJson,
        (b) => b.toJson(),
      );

  @override
  Future<void> deleteWorldBook(String id) => _deleteFromList(
        'world_books.json',
        id,
        (b) => b.id,
        WorldInfoBook.fromJson,
        (b) => b.toJson(),
      );

  // --- Presets ---

  @override
  Future<List<ChatCompletionPreset>> listPresets() =>
      _readListFile('presets.json', ChatCompletionPreset.fromJson);

  @override
  Future<void> savePreset(ChatCompletionPreset preset) => _upsertInList(
        'presets.json',
        preset,
        (p) => p.id,
        ChatCompletionPreset.fromJson,
        (p) => p.toJson(),
      );

  @override
  Future<void> deletePreset(String id) => _deleteFromList(
        'presets.json',
        id,
        (p) => p.id,
        ChatCompletionPreset.fromJson,
        (p) => p.toJson(),
      );

  // --- Personas ---

  @override
  Future<List<Persona>> listPersonas() => _readListFile('personas.json', Persona.fromJson);

  @override
  Future<void> savePersona(Persona persona) => _upsertInList(
        'personas.json',
        persona,
        (p) => p.id,
        Persona.fromJson,
        (p) => p.toJson(),
      );

  @override
  Future<void> deletePersona(String id) => _deleteFromList(
        'personas.json',
        id,
        (p) => p.id,
        Persona.fromJson,
        (p) => p.toJson(),
      );

  // --- Chat Sessions & Messages ---

  @override
  Future<List<ChatSession>> listSessions({String? characterId}) async {
    final sessions = await _readListFile('sessions.json', ChatSession.fromJson);
    final filtered = characterId == null
        ? sessions
        : sessions.where((s) => s.characterId == characterId).toList();
    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  /// Remove all bindings in one atomic write, without rewriting chat messages.
  Future<void> unpinPreset(String id) async {
    final rows = jsonDecode(await _file('sessions.json').readAsString()) as List;
    for (final row in rows.whereType<Map>()) {
      if (row['presetId'] == id) {
        row.remove('presetId');
        row.remove('presetPinned');
      }
    }
    await _writeJsonAtomic('sessions.json', rows);
  }

  // Concurrent replies share one read-modify-write session index.
  Future<void> _indexTail = Future.value();

  Future<void> _updateIndex(Future<void> Function() update) {
    final result = _indexTail.then((_) => update());
    _indexTail = result.catchError((Object _) {});
    return result;
  }

  @override
  Future<void> saveSession(ChatSession session) => _updateIndex(() => _upsertInList(
        'sessions.json',
        session,
        (s) => s.id,
        ChatSession.fromJson,
        (s) => s.toJson(),
      ));

  @override
  Future<void> deleteSession(String sessionId) async {
    await _updateIndex(() => _deleteFromList(
      'sessions.json',
      sessionId,
      (s) => s.id,
      ChatSession.fromJson,
      (s) => s.toJson(),
    ));
    final f = _chatFile(sessionId);
    if (await f.exists()) {
      await f.delete();
    }
  }

  @override
  Future<List<ChatMessage>> loadMessages(String sessionId) async {
    final f = _chatFile(sessionId);
    if (!await f.exists()) return [];
    try {
      final bytes = await f.readAsBytes();
      if (bytes.length < 64 * 1024) return _decodeMessages(bytes);
      return await Isolate.run(() => _decodeMessages(bytes));
    } catch (_) {
      return [];
    }
  }

  static List<ChatMessage> _decodeMessages(Uint8List bytes) {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! List) return [];
    return decoded.whereType<Map<String, dynamic>>().map(ChatMessage.fromJson).toList();
  }

  @override
  Future<void> saveMessages(String sessionId, List<ChatMessage> messages) async {
    await _writeFileAtomic(
      _chatFile(sessionId),
      jsonEncode(messages.map((m) => m.toJson()).toList()),
    );
  }

  // --- Story Memories ---

  @override
  Future<List<StoryMemoryEntry>> listMemories({String? characterId}) async {
    final list = await _readListFile('memories.json', StoryMemoryEntry.fromJson);
    final filtered = characterId == null
        ? list
        : list.where((m) => m.characterId == characterId).toList();
    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }

  @override
  Future<void> saveMemory(StoryMemoryEntry memory) => _upsertInList(
        'memories.json',
        memory,
        (m) => m.id,
        StoryMemoryEntry.fromJson,
        (m) => m.toJson(),
      );

  @override
  Future<void> deleteMemory(String id) => _deleteFromList(
        'memories.json',
        id,
        (m) => m.id,
        StoryMemoryEntry.fromJson,
        (m) => m.toJson(),
      );

  // --- Regex Scripts ---

  @override
  Future<List<RegexScript>> listRegexScripts() => _readListFile('regex_scripts.json', RegexScript.fromJson);

  @override
  Future<void> saveRegexScript(RegexScript script) => _upsertInList(
        'regex_scripts.json',
        script,
        (s) => s.id,
        RegexScript.fromJson,
        (s) => s.toJson(),
      );

  @override
  Future<void> deleteRegexScript(String id) => _deleteFromList(
        'regex_scripts.json',
        id,
        (s) => s.id,
        RegexScript.fromJson,
        (s) => s.toJson(),
      );

  // --- Connection Profiles ---

  @override
  Future<List<ConnectionProfile>> listProfiles() =>
      _readListFile('profiles.json', ConnectionProfile.fromJson);

  @override
  Future<void> saveProfile(ConnectionProfile profile) => _upsertInList(
        'profiles.json',
        profile,
        (p) => p.id,
        ConnectionProfile.fromJson,
        (p) => p.toJson(),
      );

  @override
  Future<void> deleteProfile(String id) => _deleteFromList(
        'profiles.json',
        id,
        (p) => p.id,
        ConnectionProfile.fromJson,
        (p) => p.toJson(),
      );

  // --- Themes & Plugins ---

  @override
  Future<List<ThemePack>> listCustomThemes() => _readListFile('themes.json', ThemePack.fromJson);

  @override
  Future<void> saveCustomTheme(ThemePack theme) => _upsertInList(
        'themes.json',
        theme,
        (t) => t.id,
        ThemePack.fromJson,
        (t) => t.toJson(),
      );

  @override
  Future<void> deleteCustomTheme(String id) => _deleteFromList(
        'themes.json',
        id,
        (t) => t.id,
        ThemePack.fromJson,
        (t) => t.toJson(),
      );

  @override
  Future<List<PluginConfigRecord>> listPluginConfigs() =>
      _readListFile('plugin_configs.json', PluginConfigRecord.fromJson);

  @override
  Future<void> savePluginConfig(PluginConfigRecord config) => _upsertInList(
        'plugin_configs.json',
        config,
        (c) => c.pluginId,
        PluginConfigRecord.fromJson,
        (c) => c.toJson(),
      );

  @override
  Future<List<ExternalPluginPackage>> listExternalPlugins() =>
      _readListFile('external_plugins.json', ExternalPluginPackage.fromJson);

  @override
  Future<void> saveExternalPlugin(ExternalPluginPackage pkg) => _upsertInList(
        'external_plugins.json',
        pkg,
        (p) => p.id,
        ExternalPluginPackage.fromJson,
        (p) => p.toJson(),
      );

  @override
  Future<void> deleteExternalPlugin(String id) => _deleteFromList(
        'external_plugins.json',
        id,
        (p) => p.id,
        ExternalPluginPackage.fromJson,
        (p) => p.toJson(),
      );

  // --- App Settings ---

  @override
  Future<Map<String, dynamic>> loadSettings() async {
    final f = _file('settings.json');
    if (!await f.exists()) return {};
    try {
      final raw = await f.readAsString();
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _writeJsonAtomic('settings.json', settings);
  }

  // --- Full Backup & Restore ---

  @override
  Future<LunaBackupPayload> exportBackup() async {
    final sessions = await listSessions();
    final msgMap = <String, List<ChatMessage>>{};
    for (final s in sessions) {
      msgMap[s.id] = await loadMessages(s.id);
    }

    return LunaBackupPayload(
      schemaVersion: 1,
      exportedAt: DateTime.now().millisecondsSinceEpoch,
      characters: await listCharacters(),
      worldBooks: await listWorldBooks(),
      presets: await listPresets(),
      personas: await listPersonas(),
      sessions: sessions,
      messagesBySession: msgMap,
      memories: await listMemories(),
      regexScripts: await listRegexScripts(),
      profiles: await listProfiles(),
      customThemes: await listCustomThemes(),
      pluginConfigs: await listPluginConfigs(),
      externalPlugins: await listExternalPlugins(),
      appSettings: await loadSettings(),
    );
  }

  @override
  Future<void> importBackup(LunaBackupPayload payload, {bool merge = false}) async {
    if (!merge) {
      await _writeJsonAtomic('characters.json', payload.characters.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('world_books.json', payload.worldBooks.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('presets.json', payload.presets.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('personas.json', payload.personas.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('sessions.json', payload.sessions.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('memories.json', payload.memories.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('regex_scripts.json', payload.regexScripts.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('profiles.json', payload.profiles.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('themes.json', payload.customThemes.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('plugin_configs.json', payload.pluginConfigs.map((e) => e.toJson()).toList());
      await _writeJsonAtomic('external_plugins.json', payload.externalPlugins.map((e) => e.toJson()).toList());
      for (final entry in payload.messagesBySession.entries) {
        await saveMessages(entry.key, entry.value);
      }
      await saveSettings({...payload.appSettings, 'seeded_v1': true});
      await _installPreset();
      return;
    }

    for (final c in payload.characters) {
      await saveCharacter(c);
    }
    for (final b in payload.worldBooks) {
      await saveWorldBook(b);
    }
    for (final p in payload.presets) {
      await savePreset(p);
    }
    for (final per in payload.personas) {
      await savePersona(per);
    }
    for (final s in payload.sessions) {
      await saveSession(s);
    }
    for (final entry in payload.messagesBySession.entries) {
      await saveMessages(entry.key, entry.value);
    }
    for (final m in payload.memories) {
      await saveMemory(m);
    }
    for (final r in payload.regexScripts) {
      await saveRegexScript(r);
    }
    for (final prof in payload.profiles) {
      await saveProfile(prof);
    }
    for (final th in payload.customThemes) {
      await saveCustomTheme(th);
    }
    for (final pc in payload.pluginConfigs) {
      await savePluginConfig(pc);
    }
    for (final ep in payload.externalPlugins) {
      await saveExternalPlugin(ep);
    }
  }

  // --- Single-item Export Helpers ---

  /// Exports a single character to a SillyTavern V2 PNG byte array via [RustBridge].
  Uint8List exportCharacterToPng(LunaCharacter character, {Uint8List? avatarPngBytes}) {
    return _bridge.exportCharacterPngBytes(character, basePngBytes: avatarPngBytes);
  }

  /// Exports a single chat session to SillyTavern-compatible JSONL format.
  Future<String> exportChatToJsonl({
    required ChatSession session,
    required LunaCharacter character,
    Persona? persona,
  }) async {
    final messages = await loadMessages(session.id);
    final lines = <String>[
      jsonEncode({
        'user_name': persona?.name ?? '旅人',
        'character_name': character.name,
        'create_date': DateTime.fromMillisecondsSinceEpoch(session.createdAt).toIso8601String(),
        'chat_metadata': {'luna_session_id': session.id, 'title': session.title},
      }),
    ];
    for (final m in messages) {
      lines.add(jsonEncode({
        'name': m.role == 'user' ? (persona?.name ?? '旅人') : character.name,
        'is_user': m.role == 'user',
        'is_system': m.role == 'system',
        'send_date': DateTime.fromMillisecondsSinceEpoch(m.timestamp).toIso8601String(),
        'mes': m.activeContent,
        'swipes': m.swipes.isEmpty ? [m.content] : m.swipes,
        'swipe_id': m.swipeId,
        if (m.reasoningSwipes.isNotEmpty) 'reasoning_swipes': m.reasoningSwipes,
      }));
    }
    return lines.join('\n');
  }

  /// Exports a single chat session to human-readable TXT transcript.
  Future<String> exportChatToTxt({
    required ChatSession session,
    required LunaCharacter character,
    Persona? persona,
  }) async {
    final messages = await loadMessages(session.id);
    final buf = StringBuffer()
      ..writeln('=== ${session.title} (${character.name}) ===')
      ..writeln();
    for (final m in messages) {
      final speaker = m.role == 'user'
          ? (persona?.name ?? '旅人')
          : (m.role == 'assistant' ? character.name : '系统');
      buf
        ..writeln('[$speaker]')
        ..writeln(m.activeContent)
        ..writeln();
    }
    return buf.toString();
  }

  /// Saves binary image bytes into `<root>/media/` and returns the local file path.
  Future<String> saveMediaBytes(Uint8List bytes, {String extension = 'png'}) async {
    final filename = 'img_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final f = File('${mediaDirectory.path}/$filename');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  }
}
