import 'character.dart';
import 'chat.dart';
import 'connection.dart';
import 'preset.dart';
import 'theme_pack.dart';
import 'world_info.dart';

/// Persisted enable/config record for a plugin.
class PluginConfigRecord {
  final String pluginId;
  final bool enabled;
  final Map<String, dynamic> settings;
  final int updatedAt;

  const PluginConfigRecord({
    required this.pluginId,
    required this.enabled,
    this.settings = const {},
    required this.updatedAt,
  });

  factory PluginConfigRecord.fromJson(Map<String, dynamic> json) {
    return PluginConfigRecord(
      pluginId: (json['pluginId'] ?? json['plugin_id'] ?? '').toString(),
      enabled: json['enabled'] != false,
      settings: json['settings'] is Map ? Map<String, dynamic>.from(json['settings'] as Map) : const {},
      updatedAt: (json['updatedAt'] is num)
          ? (json['updatedAt'] as num).toInt()
          : DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toJson() => {
        'pluginId': pluginId,
        'enabled': enabled,
        'settings': settings,
        'updatedAt': updatedAt,
      };
}

/// Declarative external plugin package imported at runtime via JSON.
/// Supports prompt injection rules, regex rules, custom macros, quick-prompt toolbar actions,
/// custom provider presets, and bundled ThemePacks.
class ExternalPluginPackage {
  final String id;
  final String name;
  final String version;
  final String description;
  final String author;
  final List<Map<String, dynamic>> promptInjections;
  final List<RegexScript> regexScripts;
  final Map<String, String> macros;
  final List<Map<String, dynamic>> quickPrompts;
  final List<ProviderPreset> providerPresets;
  final List<ThemePack> themes;
  final Map<String, dynamic> defaultSettings;
  final int installedAt;

  const ExternalPluginPackage({
    required this.id,
    required this.name,
    this.version = '1.0.0',
    this.description = '',
    this.author = 'Community',
    this.promptInjections = const [],
    this.regexScripts = const [],
    this.macros = const {},
    this.quickPrompts = const [],
    this.providerPresets = const [],
    this.themes = const [],
    this.defaultSettings = const {},
    required this.installedAt,
  });

  factory ExternalPluginPackage.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawInjections = json['promptInjections'] ?? json['prompt_injections'];
    final rawRegex = json['regexScripts'] ?? json['regex_scripts'];
    final rawMacros = json['macros'];
    final rawQuick = json['quickPrompts'] ?? json['quick_prompts'];
    final rawProviders = json['providerPresets'] ?? json['provider_presets'];
    final rawThemes = json['themes'];

    return ExternalPluginPackage(
      id: (json['id'] ?? 'ext.plugin.$now').toString(),
      name: (json['name'] ?? '外部扩展插件').toString(),
      version: (json['version'] ?? '1.0.0').toString(),
      description: (json['description'] ?? '').toString(),
      author: (json['author'] ?? 'Community').toString(),
      promptInjections: rawInjections is List
          ? rawInjections.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const [],
      regexScripts: rawRegex is List
          ? rawRegex.whereType<Map>().map((e) => RegexScript.fromJson(Map<String, dynamic>.from(e))).toList()
          : const [],
      macros: rawMacros is Map
          ? rawMacros.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
      quickPrompts: rawQuick is List
          ? rawQuick.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const [],
      providerPresets: rawProviders is List
          ? rawProviders.whereType<Map>().map((e) => ProviderPreset.fromJson(Map<String, dynamic>.from(e))).toList()
          : const [],
      themes: rawThemes is List
          ? rawThemes.whereType<Map>().map((e) => ThemePack.fromJson(Map<String, dynamic>.from(e))).toList()
          : const [],
      defaultSettings: json['defaultSettings'] is Map
          ? Map<String, dynamic>.from(json['defaultSettings'] as Map)
          : const {},
      installedAt: (json['installedAt'] is num) ? (json['installedAt'] as num).toInt() : now,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'description': description,
        'author': author,
        'promptInjections': promptInjections,
        'regexScripts': regexScripts.map((r) => r.toJson()).toList(),
        'macros': macros,
        'quickPrompts': quickPrompts,
        'providerPresets': providerPresets
            .map((p) => {
                  'key': p.key,
                  'name': p.name,
                  'provider': p.provider.value,
                  'baseUrl': p.baseUrl,
                  'defaultModel': p.defaultModel,
                  'suggestedModels': p.suggestedModels,
                  'supportsImageGen': p.supportsImageGen,
                  if (p.defaultImageModel != null) 'defaultImageModel': p.defaultImageModel,
                  'apiKeyPlaceholder': p.apiKeyPlaceholder,
                  if (p.docsUrl != null) 'docsUrl': p.docsUrl,
                })
            .toList(),
        'themes': themes.map((t) => t.toJson()).toList(),
        'defaultSettings': defaultSettings,
        'installedAt': installedAt,
      };
}

/// Full local backup archive payload for one-click export & restore.
class LunaBackupPayload {
  final int schemaVersion;
  final int exportedAt;
  final List<LunaCharacter> characters;
  final List<WorldInfoBook> worldBooks;
  final List<ChatCompletionPreset> presets;
  final List<Persona> personas;
  final List<ChatSession> sessions;
  final Map<String, List<ChatMessage>> messagesBySession;
  final List<StoryMemoryEntry> memories;
  final List<RegexScript> regexScripts;
  final List<ConnectionProfile> profiles;
  final List<ThemePack> customThemes;
  final List<PluginConfigRecord> pluginConfigs;
  final List<ExternalPluginPackage> externalPlugins;
  final Map<String, dynamic> appSettings;

  const LunaBackupPayload({
    this.schemaVersion = 1,
    required this.exportedAt,
    this.characters = const [],
    this.worldBooks = const [],
    this.presets = const [],
    this.personas = const [],
    this.sessions = const [],
    this.messagesBySession = const {},
    this.memories = const [],
    this.regexScripts = const [],
    this.profiles = const [],
    this.customThemes = const [],
    this.pluginConfigs = const [],
    this.externalPlugins = const [],
    this.appSettings = const {},
  });

  factory LunaBackupPayload.fromJson(Map<String, dynamic> json) {
    final msgMap = <String, List<ChatMessage>>{};
    final rawMsgs = json['messagesBySession'];
    if (rawMsgs is Map) {
      rawMsgs.forEach((k, v) {
        if (v is List) {
          msgMap[k.toString()] = v
              .whereType<Map>()
              .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      });
    }

    return LunaBackupPayload(
      schemaVersion: (json['schemaVersion'] is num) ? (json['schemaVersion'] as num).toInt() : 1,
      exportedAt: (json['exportedAt'] is num)
          ? (json['exportedAt'] as num).toInt()
          : DateTime.now().millisecondsSinceEpoch,
      characters: _decodeList(json['characters'], LunaCharacter.fromJson),
      worldBooks: _decodeList(json['worldBooks'], WorldInfoBook.fromJson),
      presets: _decodeList(json['presets'], ChatCompletionPreset.fromJson),
      personas: _decodeList(json['personas'], Persona.fromJson),
      sessions: _decodeList(json['sessions'], ChatSession.fromJson),
      messagesBySession: msgMap,
      memories: _decodeList(json['memories'], StoryMemoryEntry.fromJson),
      regexScripts: _decodeList(json['regexScripts'], RegexScript.fromJson),
      profiles: _decodeList(json['profiles'], ConnectionProfile.fromJson),
      customThemes: _decodeList(json['customThemes'], ThemePack.fromJson),
      pluginConfigs: _decodeList(json['pluginConfigs'], PluginConfigRecord.fromJson),
      externalPlugins: _decodeList(json['externalPlugins'], ExternalPluginPackage.fromJson),
      appSettings: json['appSettings'] is Map ? Map<String, dynamic>.from(json['appSettings'] as Map) : const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'exportedAt': exportedAt,
        'characters': characters.map((e) => e.toJson()).toList(),
        'worldBooks': worldBooks.map((e) => e.toJson()).toList(),
        'presets': presets.map((e) => e.toJson()).toList(),
        'personas': personas.map((e) => e.toJson()).toList(),
        'sessions': sessions.map((e) => e.toJson()).toList(),
        'messagesBySession': messagesBySession.map(
          (k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()),
        ),
        'memories': memories.map((e) => e.toJson()).toList(),
        'regexScripts': regexScripts.map((e) => e.toJson()).toList(),
        'profiles': profiles.map((e) => e.toJson()).toList(),
        'customThemes': customThemes.map((e) => e.toJson()).toList(),
        'pluginConfigs': pluginConfigs.map((e) => e.toJson()).toList(),
        'externalPlugins': externalPlugins.map((e) => e.toJson()).toList(),
        'appSettings': appSettings,
      };
}

List<T> _decodeList<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((m) => fromJson(Map<String, dynamic>.from(m))).toList();
}
