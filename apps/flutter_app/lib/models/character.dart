import 'dart:convert';

/// Embedded SillyTavern V2 character_book entry.
class CharacterBookEntry {
  final Object? id;
  final List<String> keys;
  final List<String> secondaryKeys;
  final String comment;
  final String content;
  final bool constant;
  final bool selective;
  final int selectiveLogic;
  final int insertionOrder;
  final bool enabled;
  final String position;
  final int depth;
  final String role;
  final int probability;
  final bool? caseSensitive;
  final bool? matchWholeWords;
  final bool? preventRecursion;
  final bool? excludeRecursion;
  final int? scanDepth;
  final int? sticky;
  final int? cooldown;
  final int? delay;
  final String? name;
  final int? priority;
  final Map<String, dynamic> extensions;

  const CharacterBookEntry({
    this.id,
    required this.keys,
    this.secondaryKeys = const [],
    this.comment = '',
    required this.content,
    this.constant = false,
    this.selective = false,
    this.selectiveLogic = 0,
    this.insertionOrder = 100,
    this.enabled = true,
    this.position = 'after_char',
    this.depth = 4,
    this.role = 'system',
    this.probability = 100,
    this.caseSensitive,
    this.matchWholeWords,
    this.preventRecursion,
    this.excludeRecursion,
    this.scanDepth,
    this.sticky,
    this.cooldown,
    this.delay,
    this.name,
    this.priority,
    this.extensions = const {},
  });

  factory CharacterBookEntry.fromJson(Map<String, dynamic> json) {
    final ext = json['extensions'] is Map
        ? Map<String, dynamic>.from(json['extensions'] as Map)
        : const <String, dynamic>{};
    int? positiveOptInt(Object? primary, Object? fallback) {
      final raw = primary ?? fallback;
      if (raw is num && raw.toInt() > 0) return raw.toInt();
      return null;
    }

    return CharacterBookEntry(
      id: json['id'],
      keys: _stringList(json['keys'] ?? json['key']),
      secondaryKeys: _stringList(
        json['secondary_keys'] ?? json['secondaryKeys'] ?? json['keysecondary'],
      ),
      comment: (json['comment'] ?? json['name'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      constant: json['constant'] == true,
      selective: json['selective'] == true,
      selectiveLogic: _toInt(
        json['selectiveLogic'] ?? json['selective_logic'],
        0,
      ),
      insertionOrder: _toInt(
        json['insertion_order'] ?? json['insertionOrder'] ?? json['order'],
        100,
      ),
      enabled: json['enabled'] != false && json['disable'] != true,
      position: _normalizePosition(json['position']),
      depth: _toInt(json['depth'], 4),
      role: _normalizeRole(json['role']),
      probability: _toInt(json['probability'], 100),
      caseSensitive:
          json['case_sensitive'] as bool? ?? json['caseSensitive'] as bool?,
      matchWholeWords:
          json['match_whole_words'] as bool? ??
          json['matchWholeWords'] as bool?,
      preventRecursion:
          json['prevent_recursion'] as bool? ??
          json['preventRecursion'] as bool?,
      excludeRecursion:
          json['exclude_recursion'] as bool? ??
          json['excludeRecursion'] as bool?,
      scanDepth: json['scan_depth'] is num
          ? (json['scan_depth'] as num).toInt()
          : null,
      sticky: positiveOptInt(json['sticky'], ext['sticky']),
      cooldown: positiveOptInt(json['cooldown'], ext['cooldown']),
      delay: positiveOptInt(json['delay'], ext['delay']),
      name: json['name']?.toString(),
      priority: json['priority'] is num
          ? (json['priority'] as num).toInt()
          : null,
      extensions: ext,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'keys': keys,
    'secondary_keys': secondaryKeys,
    'comment': comment,
    'content': content,
    'constant': constant,
    'selective': selective,
    'selectiveLogic': selectiveLogic,
    'insertion_order': insertionOrder,
    'enabled': enabled,
    'position': position,
    'depth': depth,
    'role': role,
    'probability': probability,
    if (caseSensitive != null) 'case_sensitive': caseSensitive,
    if (matchWholeWords != null) 'match_whole_words': matchWholeWords,
    if (preventRecursion != null) 'prevent_recursion': preventRecursion,
    if (excludeRecursion != null) 'exclude_recursion': excludeRecursion,
    if (scanDepth != null) 'scan_depth': scanDepth,
    if (sticky != null && sticky! > 0) 'sticky': sticky,
    if (cooldown != null && cooldown! > 0) 'cooldown': cooldown,
    if (delay != null && delay! > 0) 'delay': delay,
    if (name != null) 'name': name,
    if (priority != null) 'priority': priority,
    if (extensions.isNotEmpty) 'extensions': extensions,
  };
}

/// Embedded SillyTavern V2 Character Book structure.
class CharacterBookV2 {
  final String? name;
  final String? description;
  final int? scanDepth;
  final int? tokenBudget;
  final bool? recursiveScanning;
  final Map<String, dynamic> extensions;
  final List<CharacterBookEntry> entries;

  const CharacterBookV2({
    this.name,
    this.description,
    this.scanDepth,
    this.tokenBudget,
    this.recursiveScanning,
    this.extensions = const {},
    this.entries = const [],
  });

  factory CharacterBookV2.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    final list = <CharacterBookEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map) {
          list.add(
            CharacterBookEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    } else if (rawEntries is Map) {
      for (final item in rawEntries.values) {
        if (item is Map) {
          list.add(
            CharacterBookEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    return CharacterBookV2(
      name: json['name']?.toString(),
      description: json['description']?.toString(),
      scanDepth: (json['scan_depth'] ?? json['scanDepth']) is num
          ? ((json['scan_depth'] ?? json['scanDepth']) as num).toInt()
          : null,
      tokenBudget: (json['token_budget'] ?? json['tokenBudget']) is num
          ? ((json['token_budget'] ?? json['tokenBudget']) as num).toInt()
          : null,
      recursiveScanning:
          json['recursive_scanning'] as bool? ??
          json['recursiveScanning'] as bool?,
      extensions: json['extensions'] is Map
          ? Map<String, dynamic>.from(json['extensions'] as Map)
          : const {},
      entries: list,
    );
  }

  Map<String, dynamic> toJson() => {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (scanDepth != null) 'scan_depth': scanDepth,
    if (tokenBudget != null) 'token_budget': tokenBudget,
    if (recursiveScanning != null) 'recursive_scanning': recursiveScanning,
    if (extensions.isNotEmpty) 'extensions': extensions,
    'entries': entries.map((e) => e.toJson()).toList(),
  };
}

/// Complete Otherlane Character matching SillyTavern Character Card V2 + Otherlane UI metadata.
class LunaCharacter {
  final String id;
  final String name;
  final String description;
  final String personality;
  final String scenario;
  final String firstMes;
  final String mesExample;
  final String creatorNotes;
  final String systemPrompt;
  final String postHistoryInstructions;
  final List<String> alternateGreetings;
  final CharacterBookV2? characterBook;
  final List<String> tags;
  final String creator;
  final String characterVersion;
  final Map<String, dynamic> extensions;

  // Luna-specific UI & linking metadata
  final String avatar;
  final String? cover;
  final String? category;
  final String? tagline;
  final int createdAt;
  final int updatedAt;
  final bool isBuiltin;
  final bool pinned;
  final List<String> worldBookIds;

  const LunaCharacter({
    required this.id,
    required this.name,
    this.description = '',
    this.personality = '',
    this.scenario = '',
    this.firstMes = '',
    this.mesExample = '',
    this.creatorNotes = '',
    this.systemPrompt = '',
    this.postHistoryInstructions = '',
    this.alternateGreetings = const [],
    this.characterBook,
    this.tags = const [],
    this.creator = '',
    this.characterVersion = '1.0.0',
    this.extensions = const {},
    this.avatar = '',
    this.cover,
    this.category,
    this.tagline,
    required this.createdAt,
    required this.updatedAt,
    this.isBuiltin = false,
    this.pinned = false,
    this.worldBookIds = const [],
  });

  List<String> get allGreetings {
    final result = <String>[];
    if (firstMes.trim().isNotEmpty) {
      result.add(firstMes);
    }
    for (final g in alternateGreetings) {
      if (g.trim().isNotEmpty) {
        result.add(g);
      }
    }
    return result;
  }

  String get displayCover =>
      (cover != null && cover!.isNotEmpty) ? cover! : avatar;

  /// Optional display-only intro that is shown in UI cards/headers without being sent to the LLM.
  String get publicIntro =>
      (extensions['luna_public_intro'] ?? '').toString().trim();

  factory LunaCharacter.fromJson(Map<String, dynamic> json) {
    // Support both flat LunaCharacter JSON and V2 envelope { spec: 'chara_card_v2', data: {...} }
    final Map<String, dynamic> src =
        (json['data'] is Map &&
            (json['spec'] == 'chara_card_v2' ||
                json['spec'] == 'chara_card_v3'))
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final now = DateTime.now().millisecondsSinceEpoch;
    final rawBook = src['character_book'] ?? src['characterBook'];

    return LunaCharacter(
      id: (json['id'] ?? src['id'] ?? 'char_$now').toString(),
      name: (src['name'] ?? json['name'] ?? '未命名角色').toString(),
      description: (src['description'] ?? '').toString(),
      personality: (src['personality'] ?? '').toString(),
      scenario: (src['scenario'] ?? '').toString(),
      firstMes: (src['first_mes'] ?? src['firstMes'] ?? '').toString(),
      mesExample: (src['mes_example'] ?? src['mesExample'] ?? '').toString(),
      creatorNotes: (src['creator_notes'] ?? src['creatorNotes'] ?? '')
          .toString(),
      systemPrompt: (src['system_prompt'] ?? src['systemPrompt'] ?? '')
          .toString(),
      postHistoryInstructions:
          (src['post_history_instructions'] ??
                  src['postHistoryInstructions'] ??
                  '')
              .toString(),
      alternateGreetings: _stringList(
        src['alternate_greetings'] ?? src['alternateGreetings'],
      ),
      characterBook: rawBook is Map
          ? CharacterBookV2.fromJson(Map<String, dynamic>.from(rawBook))
          : null,
      tags: _stringList(src['tags']),
      creator: (src['creator'] ?? '').toString(),
      characterVersion:
          (src['character_version'] ?? src['characterVersion'] ?? '1.0.0')
              .toString(),
      extensions: src['extensions'] is Map
          ? Map<String, dynamic>.from(src['extensions'] as Map)
          : const {},
      avatar: (json['avatar'] ?? src['avatar'] ?? '').toString(),
      cover: (json['cover'] ?? src['cover'])?.toString(),
      category: (json['category'] ?? src['category'])?.toString(),
      tagline: (json['tagline'] ?? src['tagline'])?.toString(),
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
      isBuiltin: json['isBuiltin'] == true || json['is_builtin'] == true,
      pinned: json['pinned'] == true,
      worldBookIds: _stringList(json['worldBookIds'] ?? json['world_book_ids']),
    );
  }

  /// Standard SillyTavern Character Card V2 envelope JSON.
  Map<String, dynamic> toCardV2Json() => {
    'spec': 'chara_card_v2',
    'spec_version': '2.0',
    'data': {
      'name': name,
      'description': description,
      'personality': personality,
      'scenario': scenario,
      'first_mes': firstMes,
      'mes_example': mesExample,
      'creator_notes': creatorNotes,
      'system_prompt': systemPrompt,
      'post_history_instructions': postHistoryInstructions,
      'alternate_greetings': alternateGreetings,
      if (characterBook != null) 'character_book': characterBook!.toJson(),
      'tags': tags,
      'creator': creator,
      'character_version': characterVersion,
      'extensions': {
        ...extensions,
        if (category != null) 'luna_category': category,
        if (tagline != null) 'luna_tagline': tagline,
      },
    },
  };

  /// Persistence JSON compatible with both Dart and Rust FFI (`crates/luna-core`).
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'personality': personality,
    'scenario': scenario,
    'first_mes': firstMes,
    'mes_example': mesExample,
    'creator_notes': creatorNotes,
    'system_prompt': systemPrompt,
    'post_history_instructions': postHistoryInstructions,
    'alternate_greetings': alternateGreetings,
    if (characterBook != null) 'character_book': characterBook!.toJson(),
    'tags': tags,
    'creator': creator,
    'character_version': characterVersion,
    'extensions': extensions,
    'avatar': avatar,
    if (cover != null) 'cover': cover,
    if (category != null) 'category': category,
    if (tagline != null) 'tagline': tagline,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'isBuiltin': isBuiltin,
    'pinned': pinned,
    'worldBookIds': worldBookIds,
  };

  String toJsonString() => jsonEncode(toJson());

  LunaCharacter copyWith({
    String? id,
    String? name,
    String? description,
    String? personality,
    String? scenario,
    String? firstMes,
    String? mesExample,
    String? creatorNotes,
    String? systemPrompt,
    String? postHistoryInstructions,
    List<String>? alternateGreetings,
    CharacterBookV2? characterBook,
    bool clearCharacterBook = false,
    List<String>? tags,
    String? creator,
    String? characterVersion,
    Map<String, dynamic>? extensions,
    String? avatar,
    String? cover,
    String? category,
    String? tagline,
    int? createdAt,
    int? updatedAt,
    bool? isBuiltin,
    bool? pinned,
    List<String>? worldBookIds,
  }) {
    return LunaCharacter(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      personality: personality ?? this.personality,
      scenario: scenario ?? this.scenario,
      firstMes: firstMes ?? this.firstMes,
      mesExample: mesExample ?? this.mesExample,
      creatorNotes: creatorNotes ?? this.creatorNotes,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      postHistoryInstructions:
          postHistoryInstructions ?? this.postHistoryInstructions,
      alternateGreetings: alternateGreetings ?? this.alternateGreetings,
      characterBook: clearCharacterBook
          ? null
          : (characterBook ?? this.characterBook),
      tags: tags ?? this.tags,
      creator: creator ?? this.creator,
      characterVersion: characterVersion ?? this.characterVersion,
      extensions: extensions ?? this.extensions,
      avatar: avatar ?? this.avatar,
      cover: cover ?? this.cover,
      category: category ?? this.category,
      tagline: tagline ?? this.tagline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      pinned: pinned ?? this.pinned,
      worldBookIds: worldBookIds ?? this.worldBookIds,
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }
  if (value is String && value.trim().isNotEmpty) {
    return value
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

int _toInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

String _normalizePosition(Object? pos) {
  if (pos is String) {
    switch (pos) {
      case 'before_char':
      case 'after_char':
      case 'before_an':
      case 'after_an':
      case 'at_depth':
        return pos;
    }
  }
  if (pos is num) {
    switch (pos.toInt()) {
      case 0:
        return 'before_char';
      case 1:
        return 'after_char';
      case 2:
        return 'before_an';
      case 3:
        return 'after_an';
      case 4:
        return 'at_depth';
    }
  }
  return 'after_char';
}

String _normalizeRole(Object? role) {
  if (role is String) {
    if (role == 'user' || role == 'assistant' || role == 'system') return role;
  }
  if (role is num) {
    switch (role.toInt()) {
      case 1:
        return 'user';
      case 2:
        return 'assistant';
      default:
        return 'system';
    }
  }
  return 'system';
}
