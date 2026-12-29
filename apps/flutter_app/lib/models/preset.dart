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
  });

  factory PromptItem.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final roleRaw = json['role']?.toString();
    final role = (roleRaw == 'user' || roleRaw == 'assistant' || roleRaw == 'system')
        ? roleRaw!
        : 'system';
    return PromptItem(
      identifier: (json['identifier'] ?? 'prompt_$index').toString(),
      name: (json['name'] ?? 'Prompt ${index + 1}').toString(),
      role: role,
      content: (json['content'] ?? '').toString(),
      systemPrompt: json['system_prompt'] as bool? ?? json['systemPrompt'] as bool?,
      marker: json['marker'] as bool?,
      enabled: json['enabled'] as bool?,
      injectionPosition: (json['injection_position'] ?? json['injectionPosition']) is num
          ? ((json['injection_position'] ?? json['injectionPosition']) as num).toInt()
          : null,
      injectionDepth: (json['injection_depth'] ?? json['injectionDepth']) is num
          ? ((json['injection_depth'] ?? json['injectionDepth']) as num).toInt()
          : null,
      forbidOverrides: json['forbid_overrides'] as bool? ?? json['forbidOverrides'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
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
    );
  }
}

/// Ordering & toggle entry in a Chat Completion preset.
class PromptOrderEntry {
  final String identifier;
  final bool enabled;

  const PromptOrderEntry({
    required this.identifier,
    this.enabled = true,
  });

  factory PromptOrderEntry.fromJson(Map<String, dynamic> json) {
    return PromptOrderEntry(
      identifier: (json['identifier'] ?? '').toString(),
      enabled: json['enabled'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
        'identifier': identifier,
        'enabled': enabled,
      };

  PromptOrderEntry copyWith({String? identifier, bool? enabled}) {
    return PromptOrderEntry(
      identifier: identifier ?? this.identifier,
      enabled: enabled ?? this.enabled,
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
  });

  factory ChatCompletionPreset.fromJson(Map<String, dynamic> json, {String? fallbackName}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawPrompts = json['prompts'];
    final parsedPrompts = <PromptItem>[];
    if (rawPrompts is List) {
      for (var i = 0; i < rawPrompts.length; i++) {
        final item = rawPrompts[i];
        if (item is Map) {
          parsedPrompts.add(PromptItem.fromJson(Map<String, dynamic>.from(item), index: i));
        }
      }
    }

    final parsedOrder = <PromptOrderEntry>[];
    final rawOrder = json['prompt_order'] ?? json['promptOrder'];
    if (rawOrder is List && rawOrder.isNotEmpty) {
      final first = rawOrder.first;
      if (first is Map && first['order'] is List) {
        Map<String, dynamic>? globalGroup;
        for (final g in rawOrder) {
          if (g is Map && g['character_id'] == 100001) {
            globalGroup = Map<String, dynamic>.from(g);
            break;
          }
        }
        globalGroup ??= Map<String, dynamic>.from(first);
        final list = globalGroup['order'] as List? ?? const [];
        for (final e in list) {
          if (e is Map && (e['identifier'] ?? '').toString().isNotEmpty) {
            parsedOrder.add(PromptOrderEntry.fromJson(Map<String, dynamic>.from(e)));
          }
        }
      } else {
        for (final e in rawOrder) {
          if (e is Map && (e['identifier'] ?? '').toString().isNotEmpty) {
            parsedOrder.add(PromptOrderEntry.fromJson(Map<String, dynamic>.from(e)));
          }
        }
      }
    }

    final finalPrompts = parsedPrompts.isNotEmpty ? parsedPrompts : defaultChatPreset.prompts;
    final finalOrder = parsedOrder.isNotEmpty
        ? parsedOrder
        : finalPrompts
            .map((p) => PromptOrderEntry(identifier: p.identifier, enabled: p.enabled != false))
            .toList();

    return ChatCompletionPreset(
      id: (json['id'] ?? 'preset_$now').toString(),
      name: (fallbackName ?? json['name'] ?? 'Imported Preset').toString(),
      temperature: _toDouble(json['temperature'] ?? json['temp'], 0.85),
      topP: _toDouble(json['top_p'] ?? json['topP'], 0.92),
      topK: (json['top_k'] ?? json['topK']) is num ? ((json['top_k'] ?? json['topK']) as num).toInt() : null,
      maxTokens: _toInt(json['max_tokens'] ?? json['maxTokens'] ?? json['openai_max_tokens'], 1024),
      maxContext: _toInt(json['max_context'] ?? json['maxContext'] ?? json['openai_max_context'], 16384),
      frequencyPenalty: _toDouble(json['frequency_penalty'] ?? json['frequencyPenalty'] ?? json['freq_pen'], 0.0),
      presencePenalty: _toDouble(json['presence_penalty'] ?? json['presencePenalty'] ?? json['pres_pen'], 0.0),
      repetitionPenalty: (json['repetition_penalty'] ?? json['repetitionPenalty'] ?? json['rep_pen']) is num
          ? ((json['repetition_penalty'] ?? json['repetitionPenalty'] ?? json['rep_pen']) as num).toDouble()
          : null,
      stream: (json['stream'] as bool?) ?? (json['stream_openai'] as bool?) ?? true,
      prompts: finalPrompts,
      promptOrder: finalOrder,
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
    );
  }

  Map<String, dynamic> toJson() => {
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
        'prompt_order': promptOrder.map((o) => o.toJson()).toList(),
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  /// Export in standard SillyTavern Chat Completion preset format.
  Map<String, dynamic> toSTJson() => {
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
            'character_id': 100001,
            'order': promptOrder.map((o) => o.toJson()).toList(),
          },
        ],
      };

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
  }) {
    return ChatCompletionPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      topK: topK ?? this.topK,
      maxTokens: maxTokens ?? this.maxTokens,
      maxContext: maxContext ?? this.maxContext,
      frequencyPenalty: frequencyPenalty ?? this.frequencyPenalty,
      presencePenalty: presencePenalty ?? this.presencePenalty,
      repetitionPenalty: repetitionPenalty ?? this.repetitionPenalty,
      stream: stream ?? this.stream,
      prompts: prompts ?? this.prompts,
      promptOrder: promptOrder ?? this.promptOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// High-craft default bilingual roleplay preset.
final ChatCompletionPreset defaultChatPreset = ChatCompletionPreset(
  id: 'luna-default-rp',
  name: 'Luna 沉浸角色扮演 (默认)',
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
    PromptItem(identifier: 'worldInfoBefore', name: 'World Info (before)', role: 'system', marker: true),
    PromptItem(identifier: 'personaDescription', name: 'Persona Description', role: 'system', marker: true),
    PromptItem(identifier: 'charDescription', name: 'Char Description', role: 'system', marker: true),
    PromptItem(identifier: 'charPersonality', name: 'Char Personality', role: 'system', marker: true),
    PromptItem(identifier: 'scenario', name: 'Scenario', role: 'system', marker: true),
    PromptItem(identifier: 'worldInfoAfter', name: 'World Info (after)', role: 'system', marker: true),
    PromptItem(identifier: 'dialogueExamples', name: 'Chat Examples', role: 'system', marker: true),
    PromptItem(identifier: 'chatHistory', name: 'Chat History', role: 'system', marker: true),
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

int _toInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
