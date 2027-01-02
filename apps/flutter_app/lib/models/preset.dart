import '../core/brand.dart';
import 'chat.dart';

/// SillyTavern's global (character_id 100001) prompt_order group id.
const int _globalCharacterId = 100001;

/// Local-only key storing the active order group's metadata (toJson).
const String _localOrderGroupExtrasKey = 'luna_order_group_extras';

/// Local-only key storing the non-active order groups (toJson).
const String _localOtherOrderGroupsKey = 'luna_other_order_groups';

/// Row-key prefix reserved by [ChatCompletionPreset.promptKeys] /
/// [ChatCompletionPreset.orderKeys]; identifiers matching it are re-keyed so
/// generated keys can never collide with real identifiers.
final RegExp _generatedRowKey = RegExp(r'^row_\d+$');

/// Keys dropped from unknown JSON fields: credentials, proxies, request
/// overrides and connection settings. Nothing here is ever stored, re-exported
/// or sent to the inference API.
const Set<String> _sensitiveKeys = {
  // Credentials & secrets.
  'apikey', 'key', 'keys', 'password', 'passwd', 'secret', 'secrets',
  'token', 'accesstoken', 'auth', 'authorization', 'credential',
  'credentials', 'bearer',
  // Connection endpoints & proxies.
  'proxy', 'proxies', 'reverseproxy', 'customurl', 'baseurl', 'endpoint',
  'url', 'urls', 'server', 'host', 'hostname', 'requesturl',
  // Request overrides.
  'header', 'headers', 'requestheaders', 'customheaders', 'body',
  'custombody', 'requestbody', 'payload', 'request', 'customrequest',
  'customincludebody', 'customexcludebody', 'customincludeheaders',
  // Connection settings.
  'model', 'models', 'openaimodel', 'modelname', 'chatcompletionsource',
  'connection', 'connectionid', 'connectionprofile', 'profile', 'profileid',
};

/// Key suffixes (after normalization) that also mark a field sensitive, so
/// provider-specific `*_model`, `*_api_key`, `*_password`, `*_secret`,
/// `*_token`, `*_credential`, `*_body` and `*_headers` variants are dropped.
const Set<String> _sensitiveKeySuffixes = {
  'model',
  'apikey',
  'password',
  'secret',
  'token',
  'credential',
  'body',
  'headers',
};

/// Prompt block inside a SillyTavern Chat Completion preset.
class PromptItem {
  final String identifier;
  final String name;
  final String role; // 'system' | 'user' | 'assistant'
  final String content;
  final bool? systemPrompt;
  final bool? marker;
  final bool? enabled;
  final int? injectionPosition;
  final int? injectionDepth;
  final bool? forbidOverrides;

  /// Unknown non-sensitive fields kept from the source JSON. They round-trip
  /// on save and export, and never reach the inference request.
  final Map<String, dynamic> extra;

  const PromptItem({
    required this.identifier,
    required this.name,
    this.role = 'system',
    this.content = '',
    this.systemPrompt,
    this.marker,
    this.enabled,
    this.injectionPosition,
    this.injectionDepth,
    this.forbidOverrides,
    this.extra = const {},
  });

  static const Set<String> _knownKeys = {
    'identifier',
    'name',
    'role',
    'content',
    'system_prompt',
    'systemPrompt',
    'marker',
    'enabled',
    'injection_position',
    'injectionPosition',
    'injection_depth',
    'injectionDepth',
    'forbid_overrides',
    'forbidOverrides',
  };

  factory PromptItem.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final roleRaw = json['role']?.toString();
    final role =
        (roleRaw == 'user' || roleRaw == 'assistant' || roleRaw == 'system')
        ? roleRaw!
        : 'system';
    return PromptItem(
      identifier: (json['identifier'] ?? 'prompt_$index').toString(),
      name: (json['name'] ?? 'Prompt ${index + 1}').toString(),
      role: role,
      content: (json['content'] ?? '').toString(),
      systemPrompt: _asBool(json['system_prompt'] ?? json['systemPrompt']),
      marker: _asBool(json['marker']),
      enabled: _asBool(json['enabled']),
      injectionPosition: _toIntOrNull(
        json['injection_position'] ?? json['injectionPosition'],
      ),
      injectionDepth: _toIntOrNull(
        json['injection_depth'] ?? json['injectionDepth'],
      ),
      forbidOverrides: _asBool(
        json['forbid_overrides'] ?? json['forbidOverrides'],
      ),
      extra: _collectExtras(json, _knownKeys),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'identifier': identifier,
      'name': name,
      'role': role,
      'content': content,
      if (systemPrompt != null) 'system_prompt': systemPrompt,
      if (marker != null) 'marker': marker,
      if (enabled != null) 'enabled': enabled,
      if (injectionPosition != null) 'injection_position': injectionPosition,
      if (injectionDepth != null) 'injection_depth': injectionDepth,
      if (forbidOverrides != null) 'forbid_overrides': forbidOverrides,
    };
    _mergeExtras(map, extra);
    return map;
  }

  PromptItem copyWith({
    String? identifier,
    String? name,
    String? role,
    String? content,
    bool? systemPrompt,
    bool? marker,
    bool? enabled,
    int? injectionPosition,
    int? injectionDepth,
    bool? forbidOverrides,
    Map<String, dynamic>? extra,
  }) {
    return PromptItem(
      identifier: identifier ?? this.identifier,
      name: name ?? this.name,
      role: role ?? this.role,
      content: content ?? this.content,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      marker: marker ?? this.marker,
      enabled: enabled ?? this.enabled,
      injectionPosition: injectionPosition ?? this.injectionPosition,
      injectionDepth: injectionDepth ?? this.injectionDepth,
      forbidOverrides: forbidOverrides ?? this.forbidOverrides,
      extra: extra ?? this.extra,
    );
  }
}

/// Ordering & toggle entry in a Chat Completion preset.
class PromptOrderEntry {
  final String identifier;
  final bool enabled;

  /// Unknown non-sensitive fields kept from the source entry.
  final Map<String, dynamic> extra;

  const PromptOrderEntry({
    required this.identifier,
    this.enabled = true,
    this.extra = const {},
  });

  static const Set<String> _knownKeys = {'identifier', 'enabled'};

  factory PromptOrderEntry.fromJson(Map<String, dynamic> json) {
    return PromptOrderEntry(
      identifier: (json['identifier'] ?? '').toString(),
      enabled: _asBool(json['enabled']) ?? true,
      extra: _collectExtras(json, _knownKeys),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'identifier': identifier, 'enabled': enabled};
    _mergeExtras(map, extra);
    return map;
  }

  PromptOrderEntry copyWith({
    String? identifier,
    bool? enabled,
    Map<String, dynamic>? extra,
  }) {
    return PromptOrderEntry(
      identifier: identifier ?? this.identifier,
      enabled: enabled ?? this.enabled,
      extra: extra ?? this.extra,
    );
  }
}

/// SillyTavern-compatible Chat Completion Preset.
class ChatCompletionPreset {
  final String id;
  final String name;
  final double temperature;
  final double topP;
  final int? topK;
  final int maxTokens;
  final int maxContext;
  final double frequencyPenalty;
  final double presencePenalty;
  final double? repetitionPenalty;
  final bool stream;
  final List<PromptItem> prompts;
  final List<PromptOrderEntry> promptOrder;
  final int createdAt;
  final int updatedAt;

  /// Unknown non-sensitive top-level fields kept from the source JSON,
  /// re-emitted by [toJson] and [toSTJson].
  final Map<String, dynamic> extraFields;
  static const lengthId = 'hfeilong_length_v1';
  static const readingId = 'hfeilong_reading_v1';
  bool _active(String id) =>
      promptOrder.any((e) => e.enabled && e.identifier == id) &&
      prompts.any((p) => p.identifier == id);
  bool get isHfeilong => prompts.any((p) => p.identifier == lengthId);
  bool get enhancesReading => isHfeilong && _active(readingId);

  WordRange? get defaultRange {
    if (!_active(lengthId)) return null;
    final content = prompts.firstWhere((p) => p.identifier == lengthId).content;
    final match = RegExp(r'^本次正文目标约 \d+ 字，常规范围 (\d+)～(\d+) 字。')
        .firstMatch(content);
    if (match == null) return null;
    final range = WordRange.parse({
      'min': int.tryParse(match[1]!),
      'max': int.tryParse(match[2]!),
    });
    return WordRange.choices
            .where((e) => e.min == range?.min && e.max == range?.max)
            .firstOrNull ??
        range;
  }

  Map get _extensions => extraFields['extensions'] is Map
      ? extraFields['extensions'] as Map
      : const {};
  bool get hasHelper => _extensions.containsKey('tavern_helper');
  List get _scripts {
    final raw = _extensions['regex_scripts'];
    return raw is List ? raw : (raw is Map ? [raw] : const []);
  }

  List<RegexScript> get regexScripts => _scripts
      .whereType<Map>()
      .map((s) => RegexScript.fromJson(Map<String, dynamic>.from(s)))
      .toList();

  ChatCompletionPreset toggleScript(int index, bool enabled) {
    final rows = List.of(_scripts);
    final offset = rows.indexed.where((e) => e.$2 is Map).elementAt(index).$1;
    rows[offset] = {...rows[offset] as Map, 'disabled': !enabled};
    return copyWith(
      extraFields: {
        ...extraFields,
        'extensions': {..._extensions, 'regex_scripts': rows},
      },
    );
  }

  /// Metadata of the active prompt_order group: its character_id plus any
  /// other keys it carried besides the order list.
  final Map<String, dynamic> orderGroupExtras;

  /// Non-active prompt_order groups, kept complete (raw) for re-export.
  final List<Map<String, dynamic>> otherOrderGroups;

  const ChatCompletionPreset({
    required this.id,
    required this.name,
    this.temperature = 0.85,
    this.topP = 0.92,
    this.topK,
    this.maxTokens = 1024,
    this.maxContext = 16384,
    this.frequencyPenalty = 0.1,
    this.presencePenalty = 0.1,
    this.repetitionPenalty,
    this.stream = true,
    required this.prompts,
    required this.promptOrder,
    required this.createdAt,
    required this.updatedAt,
    this.extraFields = const {},
    this.orderGroupExtras = const {'character_id': _globalCharacterId},
    this.otherOrderGroups = const [],
  });

  /// Keys consumed by [fromJson] / emitted by [toJson] / [toSTJson]; anything
  /// else is treated as an unknown field.
  static const Set<String> _knownTopLevelKeys = {
    'id',
    'name',
    'prompts',
    'prompt_order',
    'promptOrder',
    'temperature',
    'temp',
    'top_p',
    'topP',
    'top_k',
    'topK',
    'max_tokens',
    'maxTokens',
    'openai_max_tokens',
    'max_context',
    'maxContext',
    'openai_max_context',
    'frequency_penalty',
    'frequencyPenalty',
    'freq_pen',
    'presence_penalty',
    'presencePenalty',
    'pres_pen',
    'repetition_penalty',
    'repetitionPenalty',
    'rep_pen',
    'stream',
    'stream_openai',
    'createdAt',
    'created_at',
    'updatedAt',
    'updated_at',
    _localOrderGroupExtrasKey,
    _localOtherOrderGroupsKey,
  };

  factory ChatCompletionPreset.fromJson(
    Map<String, dynamic> json, {
    String? fallbackName,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawPrompts = json['prompts'];
    final promptsExplicit = rawPrompts is List;
    final parsedPrompts = <PromptItem>[];
    if (promptsExplicit) {
      for (var i = 0; i < rawPrompts.length; i++) {
        final item = rawPrompts[i];
        if (item is Map) {
          parsedPrompts.add(
            PromptItem.fromJson(Map<String, dynamic>.from(item), index: i),
          );
        }
      }
    }

    // prompt_order accepts ST group format and the old local flat format.
    // The global group (character_id 100001) wins; otherwise the first group
    // with an order list is used. Other groups are kept complete. Local saves
    // store a flat list (the Rust side reads Vec<PromptOrderEntry>) plus the
    // group metadata under local-only keys (see toJson).
    final rawOrder = json['prompt_order'] ?? json['promptOrder'];
    final parsedOrder = <PromptOrderEntry>[];
    final otherGroups = <Map<String, dynamic>>[];
    var groupExtras = const <String, dynamic>{
      'character_id': _globalCharacterId,
    };
    var hasExplicitOrder = false;
    var parsedFromGroups = false;
    if (rawOrder is List && rawOrder.isNotEmpty) {
      final groups = <Map<String, dynamic>>[
        for (final g in rawOrder)
          if (g is Map) Map<String, dynamic>.from(g),
      ];
      if (groups.any((g) => g['order'] is List)) {
        parsedFromGroups = true;
        final selected = groups.firstWhere(
          (g) => g['character_id'] == _globalCharacterId && g['order'] is List,
          orElse: () => groups.firstWhere((g) => g['order'] is List),
        );
        // An explicit (possibly empty) order list is preserved as-is.
        hasExplicitOrder = true;
        for (final e in selected['order'] as List) {
          if (e is Map && (e['identifier'] ?? '').toString().isNotEmpty) {
            parsedOrder.add(
              PromptOrderEntry.fromJson(Map<String, dynamic>.from(e)),
            );
          }
        }
        groupExtras = {
          for (final entry in selected.entries)
            if (entry.key != 'order' && !_isSensitiveKey(entry.key))
              entry.key: _sanitizeValue(entry.value),
        };
        groupExtras.putIfAbsent('character_id', () => _globalCharacterId);
        for (final g in groups) {
          if (!identical(g, selected)) otherGroups.add(_sanitizeMap(g));
        }
      } else {
        // Old local format: a flat list of {identifier, enabled} entries.
        for (final e in rawOrder) {
          if (e is Map && (e['identifier'] ?? '').toString().isNotEmpty) {
            parsedOrder.add(
              PromptOrderEntry.fromJson(Map<String, dynamic>.from(e)),
            );
          }
        }
        hasExplicitOrder = true;
      }
    } else if (rawOrder is List) {
      // An explicitly empty flat order stays empty instead of being derived.
      hasExplicitOrder = true;
    }
    if (!parsedFromGroups) {
      // Restore local-only group metadata written by toJson.
      final localExtras = json[_localOrderGroupExtrasKey];
      if (localExtras is Map) {
        final restored = _sanitizeMap(Map<String, dynamic>.from(localExtras));
        if (restored.isNotEmpty) groupExtras = restored;
      }
      final localGroups = json[_localOtherOrderGroupsKey];
      if (localGroups is List) {
        for (final g in localGroups) {
          if (g is Map) {
            otherGroups.add(_sanitizeMap(Map<String, dynamic>.from(g)));
          }
        }
      }
    }

    // An explicitly present (even empty) prompts list is kept as-is.
    final finalPrompts = promptsExplicit
        ? parsedPrompts
        : defaultChatPreset.prompts;
    final finalOrder = (hasExplicitOrder || parsedOrder.isNotEmpty)
        ? parsedOrder
        : finalPrompts
              .map(
                (p) => PromptOrderEntry(
                  identifier: p.identifier,
                  enabled: p.enabled != false,
                ),
              )
              .toList();

    return ChatCompletionPreset(
      id: (json['id'] ?? 'preset_$now').toString(),
      name: (fallbackName ?? json['name'] ?? 'Imported Preset').toString(),
      temperature: _toDouble(json['temperature'] ?? json['temp'], 0.85),
      topP: _toDouble(json['top_p'] ?? json['topP'], 0.92),
      topK: _toIntOrNull(json['top_k'] ?? json['topK']),
      maxTokens: _toInt(
        json['max_tokens'] ?? json['maxTokens'] ?? json['openai_max_tokens'],
        1024,
      ),
      maxContext: _toInt(
        json['max_context'] ?? json['maxContext'] ?? json['openai_max_context'],
        16384,
      ),
      frequencyPenalty: _toDouble(
        json['frequency_penalty'] ??
            json['frequencyPenalty'] ??
            json['freq_pen'],
        0.0,
      ),
      presencePenalty: _toDouble(
        json['presence_penalty'] ?? json['presencePenalty'] ?? json['pres_pen'],
        0.0,
      ),
      repetitionPenalty: _toDoubleOrNull(
        json['repetition_penalty'] ??
            json['repetitionPenalty'] ??
            json['rep_pen'],
      ),
      stream: _asBool(json['stream']) ?? _asBool(json['stream_openai']) ?? true,
      prompts: finalPrompts,
      promptOrder: finalOrder,
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
      extraFields: _collectExtras(json, _knownTopLevelKeys),
      orderGroupExtras: groupExtras,
      otherOrderGroups: otherGroups,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'name': name,
      'temperature': temperature,
      'top_p': topP,
      if (topK != null) 'top_k': topK,
      'max_tokens': maxTokens,
      'max_context': maxContext,
      'frequency_penalty': frequencyPenalty,
      'presence_penalty': presencePenalty,
      if (repetitionPenalty != null) 'repetition_penalty': repetitionPenalty,
      'stream': stream,
      'prompts': prompts.map((p) => p.toJson()).toList(),
      // Flat list: the Rust side deserializes Vec<PromptOrderEntry>. Group
      // metadata and extra groups are stored under local-only keys instead.
      'prompt_order': promptOrder.map((o) => o.toJson()).toList(),
      _localOrderGroupExtrasKey: orderGroupExtras,
      if (otherOrderGroups.isNotEmpty)
        _localOtherOrderGroupsKey: otherOrderGroups,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
    _mergeExtras(map, extraFields);
    return map;
  }

  /// Export in standard SillyTavern Chat Completion preset format.
  Map<String, dynamic> toSTJson() {
    final map = <String, dynamic>{
      'name': name,
      'temperature': temperature,
      'top_p': topP,
      if (topK != null) 'top_k': topK,
      'openai_max_tokens': maxTokens,
      'openai_max_context': maxContext,
      'frequency_penalty': frequencyPenalty,
      'presence_penalty': presencePenalty,
      if (repetitionPenalty != null) 'repetition_penalty': repetitionPenalty,
      'stream_openai': stream,
      'prompts': prompts.map((p) => p.toJson()).toList(),
      'prompt_order': [
        {
          ...orderGroupExtras,
          'order': promptOrder.map((o) => o.toJson()).toList(),
        },
        ...otherOrderGroups,
      ],
    };
    _mergeExtras(map, extraFields);
    return map;
  }

  ChatCompletionPreset copyWith({
    String? id,
    String? name,
    double? temperature,
    double? topP,
    int? topK,
    int? maxTokens,
    int? maxContext,
    double? frequencyPenalty,
    double? presencePenalty,
    double? repetitionPenalty,
    bool? stream,
    List<PromptItem>? prompts,
    List<PromptOrderEntry>? promptOrder,
    int? createdAt,
    int? updatedAt,
    Map<String, dynamic>? extraFields,
    Map<String, dynamic>? orderGroupExtras,
    List<Map<String, dynamic>>? otherOrderGroups,
    bool clearTopK = false,
    bool clearRepetitionPenalty = false,
  }) {
    return ChatCompletionPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      topK: clearTopK ? null : (topK ?? this.topK),
      maxTokens: maxTokens ?? this.maxTokens,
      maxContext: maxContext ?? this.maxContext,
      frequencyPenalty: frequencyPenalty ?? this.frequencyPenalty,
      presencePenalty: presencePenalty ?? this.presencePenalty,
      repetitionPenalty: clearRepetitionPenalty
          ? null
          : (repetitionPenalty ?? this.repetitionPenalty),
      stream: stream ?? this.stream,
      prompts: prompts ?? this.prompts,
      promptOrder: promptOrder ?? this.promptOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      extraFields: extraFields ?? this.extraFields,
      orderGroupExtras: orderGroupExtras ?? this.orderGroupExtras,
      otherOrderGroups: otherOrderGroups ?? this.otherOrderGroups,
    );
  }

  /// Dotted paths of unknown fields kept after import, for display only.
  /// Covers top-level, per-prompt and per-order-entry extras; sensitive keys
  /// are filtered before they ever get here, so only retained paths show up.
  Iterable<String> get unsupportedFields {
    final paths = <String>[];
    _appendFieldPaths(extraFields, '', paths);
    paths.remove('extensions.regex_scripts');
    for (var i = 0; i < prompts.length; i++) {
      _appendFieldPaths(prompts[i].extra, 'prompts[$i]', paths);
    }
    for (var i = 0; i < promptOrder.length; i++) {
      _appendFieldPaths(promptOrder[i].extra, 'prompt_order[$i]', paths);
    }
    return paths;
  }

  /// Whether [identifier] appears in a non-active prompt_order group, so the
  /// UI can warn before deleting a shared prompt block.
  bool referencedByOtherOrder(String identifier) {
    for (final group in otherOrderGroups) {
      final order = group['order'];
      if (order is! List) continue;
      for (final entry in order) {
        if (entry is Map && entry['identifier'] == identifier) return true;
      }
    }
    return false;
  }

  /// Unique keys for the prompts editor list rows: a valid, unique
  /// identifier is used as-is; duplicates, empty or reserved-looking
  /// identifiers fall back to positional keys.
  List<String> get promptKeys =>
      _uniqueRowKeys(prompts.map((p) => p.identifier));

  /// Unique keys for the prompt order editor list rows.
  List<String> get orderKeys =>
      _uniqueRowKeys(promptOrder.map((o) => o.identifier));
}

/// High-craft default bilingual roleplay preset.
final ChatCompletionPreset defaultChatPreset = ChatCompletionPreset(
  id: 'luna-default-rp',
  name: '${AppBrand.appName} 沉浸角色扮演 (默认)',
  temperature: 0.85,
  topP: 0.92,
  topK: 40,
  maxTokens: 1024,
  maxContext: 16384,
  frequencyPenalty: 0.1,
  presencePenalty: 0.1,
  repetitionPenalty: 1.05,
  stream: true,
  createdAt: 1767000000000,
  updatedAt: 1767000000000,
  prompts: const [
    PromptItem(
      identifier: 'main',
      name: 'Main System Prompt',
      role: 'system',
      systemPrompt: true,
      content:
          '你将扮演 {{char}} 与 {{user}} 进行沉浸式、细腻且富有画面感的互动故事演绎。\n'
          '- 严格贴合 {{char}} 的性格、语气、动机与世界观设定，保持角色一致性。\n'
          '- 用自然生动的动作、神态、环境细节与对话推进剧情，避免替 {{user}} 做决定或代写 {{user}} 的言行。\n'
          '- 优先使用与 {{user}} 相同的语言回复（默认简体中文），文风自然流畅，避免机械重复和说教。',
    ),
    PromptItem(
      identifier: 'worldInfoBefore',
      name: 'World Info (before)',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'personaDescription',
      name: 'Persona Description',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'charDescription',
      name: 'Char Description',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'charPersonality',
      name: 'Char Personality',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'scenario',
      name: 'Scenario',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'worldInfoAfter',
      name: 'World Info (after)',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'dialogueExamples',
      name: 'Chat Examples',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'chatHistory',
      name: 'Chat History',
      role: 'system',
      marker: true,
    ),
    PromptItem(
      identifier: 'jailbreak',
      name: 'Post-History Instructions',
      role: 'system',
      content: '[写作提醒：紧承上一轮情境，以 {{char}} 的视角自然回应 {{user}}，保持情绪张力与细节质感。]',
    ),
  ],
  promptOrder: const [
    PromptOrderEntry(identifier: 'main', enabled: true),
    PromptOrderEntry(identifier: 'worldInfoBefore', enabled: true),
    PromptOrderEntry(identifier: 'personaDescription', enabled: true),
    PromptOrderEntry(identifier: 'charDescription', enabled: true),
    PromptOrderEntry(identifier: 'charPersonality', enabled: true),
    PromptOrderEntry(identifier: 'scenario', enabled: true),
    PromptOrderEntry(identifier: 'worldInfoAfter', enabled: true),
    PromptOrderEntry(identifier: 'dialogueExamples', enabled: true),
    PromptOrderEntry(identifier: 'chatHistory', enabled: true),
    PromptOrderEntry(identifier: 'jailbreak', enabled: true),
  ],
);

double _toDouble(Object? value, double fallback) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

double? _toDoubleOrNull(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int _toInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _toIntOrNull(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool? _asBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    switch (value.toLowerCase()) {
      case 'true':
        return true;
      case 'false':
        return false;
    }
  }
  return null;
}

bool _isSensitiveKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  if (_sensitiveKeys.contains(normalized)) return true;
  for (final suffix in _sensitiveKeySuffixes) {
    if (normalized.endsWith(suffix)) return true;
  }
  return false;
}

/// Recursively drops sensitive keys from an unknown value; nulls are kept so
/// unknown fields round-trip without data loss.
dynamic _sanitizeValue(Object? value) {
  if (value is Map) {
    return {
      for (final e in value.entries)
        if (!_isSensitiveKey(e.key)) e.key.toString(): _sanitizeValue(e.value),
    };
  }
  if (value is List) {
    return [for (final v in value) _sanitizeValue(v)];
  }
  return value;
}

Map<String, dynamic> _sanitizeMap(Map<String, dynamic> map) =>
    Map<String, dynamic>.from(_sanitizeValue(map) as Map);

/// Keeps unknown, non-sensitive fields of [json] (recursively sanitized).
Map<String, dynamic> _collectExtras(
  Map<String, dynamic> json,
  Set<String> knownKeys,
) {
  final extras = <String, dynamic>{};
  for (final e in json.entries) {
    if (knownKeys.contains(e.key) || _isSensitiveKey(e.key)) continue;
    extras[e.key] = _sanitizeValue(e.value);
  }
  return extras;
}

/// Adds [extras] into [target] without overwriting modelled keys.
void _mergeExtras(Map<String, dynamic> target, Map<String, dynamic> extras) {
  for (final e in extras.entries) {
    if (!target.containsKey(e.key)) target[e.key] = e.value;
  }
}

void _appendFieldPaths(
  Map<String, dynamic> fields,
  String prefix,
  List<String> out,
) {
  for (final e in fields.entries) {
    final path = prefix.isEmpty ? e.key : '$prefix.${e.key}';
    final value = e.value;
    if (value is Map && value.isNotEmpty) {
      _appendFieldPaths(Map<String, dynamic>.from(value), path, out);
    } else {
      out.add(path);
    }
  }
}

List<String> _uniqueRowKeys(Iterable<String> identifiers) {
  final ids = identifiers.toList();
  final counts = <String, int>{};
  for (final id in ids) {
    if (id.isNotEmpty) counts[id] = (counts[id] ?? 0) + 1;
  }
  return [
    for (var i = 0; i < ids.length; i++)
      (ids[i].isNotEmpty &&
              counts[ids[i]] == 1 &&
              !_generatedRowKey.hasMatch(ids[i]))
          ? ids[i]
          : 'row_$i',
  ];
}
