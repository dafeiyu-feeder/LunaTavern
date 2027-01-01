/// User identity / Persona profile.
class Persona {
  final String id;
  final String name;
  final String? avatar;
  final String description;
  final bool isDefault;
  final int createdAt;
  final int updatedAt;

  const Persona({
    required this.id,
    required this.name,
    this.avatar,
    this.description = '',
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Persona.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return Persona(
      id: (json['id'] ?? 'persona_$now').toString(),
      name: (json['name'] ?? '旅人').toString(),
      avatar: json['avatar']?.toString(),
      description: (json['description'] ?? '').toString(),
      isDefault: json['isDefault'] == true || json['is_default'] == true,
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (avatar != null) 'avatar': avatar,
    'description': description,
    'isDefault': isDefault,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Persona copyWith({
    String? id,
    String? name,
    String? avatar,
    String? description,
    bool? isDefault,
    int? createdAt,
    int? updatedAt,
  }) {
    return Persona(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Chat message with swipes, reasoning swipes, and branching support.
class ChatMessage {
  final String id;
  final String sessionId;
  final String role; // 'user' | 'assistant' | 'system'
  final String content;
  final List<String> swipes;
  final int swipeId;
  final List<String?> reasoningSwipes;
  final String? parentMessageId;
  final String? branchId;
  final int timestamp;
  final Map<String, dynamic> extra;

  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    this.swipes = const [],
    this.swipeId = 0,
    this.reasoningSwipes = const [],
    this.parentMessageId,
    this.branchId,
    required this.timestamp,
    this.extra = const {},
  });

  String get activeContent {
    if (swipes.isEmpty) return content;
    final idx = swipeId.clamp(0, swipes.length - 1);
    return swipes[idx];
  }

  String? get activeReasoning {
    if (reasoningSwipes.isEmpty) return null;
    if (swipeId < 0 || swipeId >= reasoningSwipes.length) return null;
    final val = reasoningSwipes[swipeId];
    return (val != null && val.trim().isNotEmpty) ? val : null;
  }

  /// Whether this message has been manually edited by the user.
  bool get isEdited => extra['edited'] == true;

  /// Whether this message is an explicit scene narration beat (`/旁白`).
  bool get isNarration => role == 'system' && extra['isNarration'] == true;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final content = (json['content'] ?? '').toString();
    final rawSwipes = json['swipes'];
    final swipes = rawSwipes is List && rawSwipes.isNotEmpty
        ? rawSwipes.map((e) => e.toString()).toList()
        : <String>[content];
    final rawReasoning = json['reasoningSwipes'] ?? json['reasoning_swipes'];
    final reasoningSwipes = rawReasoning is List
        ? rawReasoning.map((e) => e?.toString()).toList()
        : <String?>[];
    final swipeId = _toInt(
      json['swipeId'] ?? json['swipe_id'],
      0,
    ).clamp(0, swipes.length - 1);

    return ChatMessage(
      id: (json['id'] ?? 'msg_${DateTime.now().microsecondsSinceEpoch}')
          .toString(),
      sessionId: (json['sessionId'] ?? json['session_id'] ?? '').toString(),
      role: (json['role'] ?? 'assistant').toString(),
      content: swipes[swipeId],
      swipes: swipes,
      swipeId: swipeId,
      reasoningSwipes: reasoningSwipes,
      parentMessageId: (json['parentMessageId'] ?? json['parent_message_id'])
          ?.toString(),
      branchId: (json['branchId'] ?? json['branch_id'])?.toString(),
      timestamp: _toInt(
        json['timestamp'],
        DateTime.now().millisecondsSinceEpoch,
      ),
      extra: json['extra'] is Map
          ? Map<String, dynamic>.from(json['extra'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sessionId': sessionId,
    'role': role,
    'content': content,
    'swipes': swipes.isEmpty ? [content] : swipes,
    'swipeId': swipeId,
    if (reasoningSwipes.isNotEmpty) 'reasoningSwipes': reasoningSwipes,
    if (parentMessageId != null) 'parentMessageId': parentMessageId,
    if (branchId != null) 'branchId': branchId,
    'timestamp': timestamp,
    if (extra.isNotEmpty) 'extra': extra,
  };

  ChatMessage copyWith({
    String? id,
    String? sessionId,
    String? role,
    String? content,
    List<String>? swipes,
    int? swipeId,
    List<String?>? reasoningSwipes,
    String? parentMessageId,
    String? branchId,
    int? timestamp,
    Map<String, dynamic>? extra,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      swipes: swipes ?? this.swipes,
      swipeId: swipeId ?? this.swipeId,
      reasoningSwipes: reasoningSwipes ?? this.reasoningSwipes,
      parentMessageId: parentMessageId ?? this.parentMessageId,
      branchId: branchId ?? this.branchId,
      timestamp: timestamp ?? this.timestamp,
      extra: extra ?? this.extra,
    );
  }
}

class WordRange {
  final int min;
  final int max;
  final String label;
  const WordRange(this.min, this.max, [this.label = '自定义']);
  static const choices = [
    WordRange(60, 120, '短'),
    WordRange(180, 320, '中'),
    WordRange(500, 800, '长'),
  ];
  static WordRange? parse(Object? value) {
    if (value is! Map) return null;
    final a = value['min'], b = value['max'];
    if (a is! int || b is! int || a <= 0 || b < a || b > 0xffffffff) {
      return null;
    }
    for (final choice in choices) {
      if (choice.label == value['label'] &&
          choice.min == a &&
          choice.max == b) {
        return choice;
      }
    }
    return WordRange(a, b);
  }

  Map<String, dynamic> toJson() => {'min': min, 'max': max, 'label': label};
  int get target => min + (max - min + 1) ~/ 2;
  int get styleIndex => target <= 170
      ? 0
      : target <= 450
      ? 1
      : 2;
  String get styleName => const ['即时互动', '沉浸互动', '深度叙事'][styleIndex];
  String get strategy => const [
    '即时互动：像聊天，先回应玩家，再用一句有辨识度的对白或一个动作交还话轮。',
    '沉浸互动：像视觉小说，用一个场景细节、一轮回应和一次情绪转折写成完整片段。',
    '深度叙事：像互动小说，围绕当前事件展开环境、动机与可见后果，不替玩家连续过场。',
  ][styleIndex];
  String get instruction => '本次正文目标约 $target 字，常规范围 $min～$max 字。篇幅要求以此为准。';
}

/// Chat session metadata.
class ChatSession {
  bool get actionsEnabled => extra['actionOptions'] == true;
  WordRange? get wordRange => WordRange.parse(extra['wordRange']);
  String get bracketStyle {
    final raw = (extra['bracketStyle'] ?? 'default').toString().trim();
    return raw == 'high' || raw == 'low' ? raw : 'default';
  }

  String? get slotNote {
    final raw = extra['slotNote']?.toString().trim();
    return raw != null && raw.isNotEmpty ? raw : null;
  }

  int? get messageCount => extra['messageCount'] is num
      ? (extra['messageCount'] as num).toInt()
      : null;

  ChatSession withWordRange(WordRange? range) {
    final data = Map<String, dynamic>.of(extra)..remove('wordRange');
    if (range != null) data['wordRange'] = range.toJson();
    return copyWith(extra: data);
  }

  ChatSession withBracketStyle(String style) {
    final normalized = style == 'high' || style == 'low' ? style : 'default';
    final data = Map<String, dynamic>.of(extra);
    if (normalized == 'default') {
      data.remove('bracketStyle');
    } else {
      data['bracketStyle'] = normalized;
    }
    return copyWith(extra: data);
  }

  final String id;
  final String characterId;
  final String? personaId;
  final String? presetId;
  final String title;
  final List<String> worldBookIds;
  final String? activeBranchId;
  final int createdAt;
  final int updatedAt;
  final String? lastMessagePreview;
  final Map<String, dynamic> extra;

  const ChatSession({
    required this.id,
    required this.characterId,
    this.personaId,
    this.presetId,
    required this.title,
    this.worldBookIds = const [],
    this.activeBranchId,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessagePreview,
    this.extra = const {},
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawBooks = json['worldBookIds'] ?? json['world_book_ids'];
    return ChatSession(
      id: (json['id'] ?? 'chat_$now').toString(),
      characterId: (json['characterId'] ?? json['character_id'] ?? '')
          .toString(),
      personaId: (json['personaId'] ?? json['persona_id'])?.toString(),
      // Pre-1.1 sessions stored an automatic snapshot, not a user's choice.
      presetId: json['presetPinned'] == true
          ? json['presetId']?.toString()
          : null,
      title: (json['title'] ?? '新对话').toString(),
      worldBookIds: rawBooks is List
          ? rawBooks.map((e) => e.toString()).toList()
          : const [],
      activeBranchId: (json['activeBranchId'] ?? json['active_branch_id'])
          ?.toString(),
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
      lastMessagePreview:
          (json['lastMessagePreview'] ?? json['last_message_preview'])
              ?.toString(),
      extra: json['extra'] is Map
          ? Map<String, dynamic>.from(json['extra'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'characterId': characterId,
    if (personaId != null) 'personaId': personaId,
    if (presetId != null) ...{'presetId': presetId, 'presetPinned': true},
    'title': title,
    'worldBookIds': worldBookIds,
    if (activeBranchId != null) 'activeBranchId': activeBranchId,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (lastMessagePreview != null) 'lastMessagePreview': lastMessagePreview,
    if (extra.isNotEmpty) 'extra': extra,
  };

  ChatSession copyWith({
    String? id,
    String? characterId,
    String? personaId,
    String? presetId,
    bool followDefault = false,
    String? title,
    List<String>? worldBookIds,
    String? activeBranchId,
    int? createdAt,
    int? updatedAt,
    String? lastMessagePreview,
    Map<String, dynamic>? extra,
  }) {
    return ChatSession(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      personaId: personaId ?? this.personaId,
      presetId: followDefault ? null : presetId ?? this.presetId,
      title: title ?? this.title,
      worldBookIds: worldBookIds ?? this.worldBookIds,
      activeBranchId: activeBranchId ?? this.activeBranchId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      extra: extra ?? this.extra,
    );
  }
}

/// Non-destructive per-character personal overlay stored separately from the V2 character card.
class CharacterOverlay {
  final String text;
  final bool enabled;
  final int updatedAt;

  const CharacterOverlay({
    this.text = '',
    this.enabled = true,
    this.updatedAt = 0,
  });

  bool get isActive => enabled && text.trim().isNotEmpty;

  factory CharacterOverlay.fromJson(Map<String, dynamic> json) {
    return CharacterOverlay(
      text: (json['text'] ?? '').toString(),
      enabled: json['enabled'] != false,
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], 0),
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'enabled': enabled,
    'updatedAt': updatedAt,
  };

  CharacterOverlay copyWith({String? text, bool? enabled, int? updatedAt}) {
    return CharacterOverlay(
      text: text ?? this.text,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Long-term story memory entry (Memory Book).
class StoryMemoryEntry {
  final String id;
  final String characterId;
  final String? sessionId;
  final String title;
  final String content;
  final List<String> tags;
  final bool enabled;
  final int importance;
  final int createdAt;
  final int updatedAt;

  const StoryMemoryEntry({
    required this.id,
    required this.characterId,
    this.sessionId,
    required this.title,
    required this.content,
    this.tags = const [],
    this.enabled = true,
    this.importance = 5,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StoryMemoryEntry.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawTags = json['tags'];
    return StoryMemoryEntry(
      id: (json['id'] ?? 'mem_$now').toString(),
      characterId: (json['characterId'] ?? json['character_id'] ?? '')
          .toString(),
      sessionId: (json['sessionId'] ?? json['session_id'])?.toString(),
      title: (json['title'] ?? '剧情记忆').toString(),
      content: (json['content'] ?? '').toString(),
      tags: rawTags is List
          ? rawTags.map((e) => e.toString()).toList()
          : const [],
      enabled: json['enabled'] != false,
      importance: _toInt(json['importance'], 5),
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'characterId': characterId,
    if (sessionId != null) 'sessionId': sessionId,
    'title': title,
    'content': content,
    'tags': tags,
    'enabled': enabled,
    'importance': importance,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  bool get isGlobal => sessionId == null || sessionId!.trim().isEmpty;

  StoryMemoryEntry copyWith({
    String? id,
    String? characterId,
    String? sessionId,
    bool clearSessionId = false,
    String? title,
    String? content,
    List<String>? tags,
    bool? enabled,
    int? importance,
    int? createdAt,
    int? updatedAt,
  }) {
    return StoryMemoryEntry(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      enabled: enabled ?? this.enabled,
      importance: importance ?? this.importance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// SillyTavern Regex Script schema.
/// placement: 1 = User Input, 2 = AI Output.
class RegexScript {
  static final _html = RegExp(r'</?[a-zA-Z][\w:-]*(?:\s[^>]*)?/?>');
  bool get appliesToDisplay => markdownOnly || !promptOnly;
  bool get unsupportedDisplay =>
      appliesToDisplay && _html.hasMatch(replaceString);

  final String id;
  final String scriptName;
  final String findRegex;
  final String replaceString;
  final List<String> trimStrings;
  final List<int> placement;
  final bool disabled;
  final bool markdownOnly;
  final bool promptOnly;
  final bool runOnEdit;
  final int substituteRegex; // 0 = NONE, 1 = RAW, 2 = ESCAPED
  final int? minDepth;
  final int? maxDepth;
  final String? scopedCharacterId;

  const RegexScript({
    required this.id,
    required this.scriptName,
    required this.findRegex,
    this.replaceString = '',
    this.trimStrings = const [],
    this.placement = const [2],
    this.disabled = false,
    this.markdownOnly = false,
    this.promptOnly = false,
    this.runOnEdit = false,
    this.substituteRegex = 0,
    this.minDepth,
    this.maxDepth,
    this.scopedCharacterId,
  });

  factory RegexScript.fromJson(Map<String, dynamic> json) {
    final rawTrim = json['trimStrings'] ?? json['trim_strings'];
    final rawPlacement = json['placement'];
    final placements = <int>[];
    if (rawPlacement is List) {
      for (final p in rawPlacement) {
        if (p is num) placements.add(p.toInt());
      }
    }
    return RegexScript(
      id: (json['id'] ?? 'rx_${DateTime.now().microsecondsSinceEpoch}')
          .toString(),
      scriptName: (json['scriptName'] ?? json['script_name'] ?? 'Regex Script')
          .toString(),
      findRegex: (json['findRegex'] ?? json['find_regex'] ?? '').toString(),
      replaceString: (json['replaceString'] ?? json['replace_string'] ?? '')
          .toString(),
      trimStrings: rawTrim is List
          ? rawTrim.map((e) => e.toString()).toList()
          : const [],
      placement: placements.isNotEmpty ? placements : const [2],
      disabled: json['disabled'] == true,
      markdownOnly:
          json['markdownOnly'] == true || json['markdown_only'] == true,
      promptOnly: json['promptOnly'] == true || json['prompt_only'] == true,
      runOnEdit: json['runOnEdit'] == true || json['run_on_edit'] == true,
      substituteRegex: _toInt(
        json['substituteRegex'] ?? json['substitute_regex'],
        0,
      ),
      minDepth: (json['minDepth'] ?? json['min_depth']) is num
          ? ((json['minDepth'] ?? json['min_depth']) as num).toInt()
          : null,
      maxDepth: (json['maxDepth'] ?? json['max_depth']) is num
          ? ((json['maxDepth'] ?? json['max_depth']) as num).toInt()
          : null,
      scopedCharacterId:
          (json['scopedCharacterId'] ?? json['scoped_character_id'])
              ?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'scriptName': scriptName,
    'findRegex': findRegex,
    'replaceString': replaceString,
    'trimStrings': trimStrings,
    'placement': placement,
    'disabled': disabled,
    'markdownOnly': markdownOnly,
    'promptOnly': promptOnly,
    'runOnEdit': runOnEdit,
    'substituteRegex': substituteRegex,
    if (minDepth != null) 'minDepth': minDepth,
    if (maxDepth != null) 'maxDepth': maxDepth,
    if (scopedCharacterId != null) 'scopedCharacterId': scopedCharacterId,
  };

  RegexScript copyWith({
    String? id,
    String? scriptName,
    String? findRegex,
    String? replaceString,
    List<String>? trimStrings,
    List<int>? placement,
    bool? disabled,
    bool? markdownOnly,
    bool? promptOnly,
    bool? runOnEdit,
    int? substituteRegex,
    int? minDepth,
    int? maxDepth,
    String? scopedCharacterId,
  }) {
    return RegexScript(
      id: id ?? this.id,
      scriptName: scriptName ?? this.scriptName,
      findRegex: findRegex ?? this.findRegex,
      replaceString: replaceString ?? this.replaceString,
      trimStrings: trimStrings ?? this.trimStrings,
      placement: placement ?? this.placement,
      disabled: disabled ?? this.disabled,
      markdownOnly: markdownOnly ?? this.markdownOnly,
      promptOnly: promptOnly ?? this.promptOnly,
      runOnEdit: runOnEdit ?? this.runOnEdit,
      substituteRegex: substituteRegex ?? this.substituteRegex,
      minDepth: minDepth ?? this.minDepth,
      maxDepth: maxDepth ?? this.maxDepth,
      scopedCharacterId: scopedCharacterId ?? this.scopedCharacterId,
    );
  }
}

int _toInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
