/// World Info entry insertion positions compatible with SillyTavern.
enum WorldInfoPosition {
  beforeChar('before_char'),
  afterChar('after_char'),
  beforeAn('before_an'),
  afterAn('after_an'),
  atDepth('at_depth');

  final String value;
  const WorldInfoPosition(this.value);

  static WorldInfoPosition fromRaw(Object? raw) {
    if (raw is WorldInfoPosition) return raw;
    if (raw is String) {
      for (final p in WorldInfoPosition.values) {
        if (p.value == raw) return p;
      }
    }
    if (raw is num) {
      switch (raw.toInt()) {
        case 0:
          return WorldInfoPosition.beforeChar;
        case 1:
          return WorldInfoPosition.afterChar;
        case 2:
          return WorldInfoPosition.beforeAn;
        case 3:
          return WorldInfoPosition.afterAn;
        case 4:
          return WorldInfoPosition.atDepth;
      }
    }
    return WorldInfoPosition.afterChar;
  }
}

/// SillyTavern World Info Entry.
/// selectiveLogic: 0=AND_ANY, 1=NOT_ALL, 2=NOT_ANY, 3=AND_ALL.
class WorldInfoEntry {
  final String id;
  final int? uid;
  final List<String> keys;
  final List<String> secondaryKeys;
  final String content;
  final String comment;
  final bool enabled;
  final bool constant;
  final bool selective;
  final int selectiveLogic;
  final int order;
  final WorldInfoPosition position;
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
  final Map<String, dynamic> extensions;

  const WorldInfoEntry({
    required this.id,
    this.uid,
    required this.keys,
    this.secondaryKeys = const [],
    required this.content,
    this.comment = '',
    this.enabled = true,
    this.constant = false,
    this.selective = false,
    this.selectiveLogic = 0,
    this.order = 100,
    this.position = WorldInfoPosition.afterChar,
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
    this.extensions = const {},
  });

  factory WorldInfoEntry.fromJson(
    Map<String, dynamic> json, {
    String? fallbackId,
  }) {
    final rawKeys = json['keys'] ?? json['key'];
    final rawSec =
        json['secondary_keys'] ?? json['secondaryKeys'] ?? json['keysecondary'];
    final ext = json['extensions'] is Map
        ? Map<String, dynamic>.from(json['extensions'] as Map)
        : const <String, dynamic>{};
    int? positiveOptInt(Object? primary, Object? fallback) {
      final raw = primary ?? fallback;
      if (raw is num && raw.toInt() > 0) return raw.toInt();
      if (raw is String) {
        final parsed = int.tryParse(raw.trim());
        if (parsed != null && parsed > 0) return parsed;
      }
      return null;
    }

    return WorldInfoEntry(
      id:
          (json['id'] ??
                  json['uid'] ??
                  fallbackId ??
                  'wi_${DateTime.now().microsecondsSinceEpoch}')
              .toString(),
      uid: json['uid'] is num ? (json['uid'] as num).toInt() : null,
      keys: _parseKeyList(rawKeys),
      secondaryKeys: _parseKeyList(rawSec),
      content: (json['content'] ?? '').toString(),
      comment: (json['comment'] ?? json['name'] ?? '').toString(),
      enabled: json['enabled'] != false && json['disable'] != true,
      constant: json['constant'] == true,
      selective: json['selective'] == true,
      selectiveLogic: _toInt(
        json['selectiveLogic'] ?? json['selective_logic'],
        0,
      ),
      order: _toInt(
        json['order'] ?? json['insertion_order'] ?? json['insertionOrder'],
        100,
      ),
      position: WorldInfoPosition.fromRaw(json['position']),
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
      scanDepth: (json['scan_depth'] ?? json['scanDepth']) is num
          ? ((json['scan_depth'] ?? json['scanDepth']) as num).toInt()
          : null,
      sticky: positiveOptInt(json['sticky'], ext['sticky']),
      cooldown: positiveOptInt(json['cooldown'], ext['cooldown']),
      delay: positiveOptInt(json['delay'], ext['delay']),
      extensions: ext,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    if (uid != null) 'uid': uid,
    'keys': keys,
    'secondary_keys': secondaryKeys,
    'content': content,
    'comment': comment,
    'enabled': enabled,
    'constant': constant,
    'selective': selective,
    'selectiveLogic': selectiveLogic,
    'order': order,
    'position': position.value,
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
    if (extensions.isNotEmpty) 'extensions': extensions,
  };

  /// Export in standard SillyTavern World Info entry format.
  Map<String, dynamic> toSTJson(int index) => {
    'uid': uid ?? index,
    'key': keys,
    'keysecondary': secondaryKeys,
    'comment': comment,
    'content': content,
    'constant': constant,
    'selective': selective,
    'selectiveLogic': selectiveLogic,
    'order': order,
    'position': WorldInfoPosition.values.indexOf(position),
    'disable': !enabled,
    'depth': depth,
    'role': role == 'user' ? 1 : (role == 'assistant' ? 2 : 0),
    'probability': probability,
    'caseSensitive': caseSensitive,
    'matchWholeWords': matchWholeWords,
    'preventRecursion': preventRecursion ?? false,
    'excludeRecursion': excludeRecursion ?? false,
    if (scanDepth != null) 'scanDepth': scanDepth,
    'sticky': sticky ?? 0,
    'cooldown': cooldown ?? 0,
    'delay': delay ?? 0,
  };

  WorldInfoEntry copyWith({
    String? id,
    int? uid,
    List<String>? keys,
    List<String>? secondaryKeys,
    String? content,
    String? comment,
    bool? enabled,
    bool? constant,
    bool? selective,
    int? selectiveLogic,
    int? order,
    WorldInfoPosition? position,
    int? depth,
    String? role,
    int? probability,
    bool? caseSensitive,
    bool? matchWholeWords,
    bool? preventRecursion,
    bool? excludeRecursion,
    int? scanDepth,
    int? sticky,
    bool clearSticky = false,
    int? cooldown,
    bool clearCooldown = false,
    int? delay,
    bool clearDelay = false,
    Map<String, dynamic>? extensions,
  }) {
    return WorldInfoEntry(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      keys: keys ?? this.keys,
      secondaryKeys: secondaryKeys ?? this.secondaryKeys,
      content: content ?? this.content,
      comment: comment ?? this.comment,
      enabled: enabled ?? this.enabled,
      constant: constant ?? this.constant,
      selective: selective ?? this.selective,
      selectiveLogic: selectiveLogic ?? this.selectiveLogic,
      order: order ?? this.order,
      position: position ?? this.position,
      depth: depth ?? this.depth,
      role: role ?? this.role,
      probability: probability ?? this.probability,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      matchWholeWords: matchWholeWords ?? this.matchWholeWords,
      preventRecursion: preventRecursion ?? this.preventRecursion,
      excludeRecursion: excludeRecursion ?? this.excludeRecursion,
      scanDepth: scanDepth ?? this.scanDepth,
      sticky: clearSticky ? null : (sticky ?? this.sticky),
      cooldown: clearCooldown ? null : (cooldown ?? this.cooldown),
      delay: clearDelay ? null : (delay ?? this.delay),
      extensions: extensions ?? this.extensions,
    );
  }
}

/// Standalone or character-linked World Info / Lorebook.
class WorldInfoBook {
  final String id;
  final String name;
  final String description;
  final int scanDepth;
  final int tokenBudget;
  final bool recursiveScanning;
  final List<WorldInfoEntry> entries;
  final Map<String, dynamic> extensions;
  final int createdAt;
  final int updatedAt;

  const WorldInfoBook({
    required this.id,
    required this.name,
    this.description = '',
    this.scanDepth = 6,
    this.tokenBudget = 1200,
    this.recursiveScanning = true,
    this.entries = const [],
    this.extensions = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory WorldInfoBook.fromJson(
    Map<String, dynamic> json, {
    String? fallbackName,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final entries = <WorldInfoEntry>[];
    final rawEntries = json['entries'];
    if (rawEntries is List) {
      for (var i = 0; i < rawEntries.length; i++) {
        final item = rawEntries[i];
        if (item is Map) {
          entries.add(
            WorldInfoEntry.fromJson(
              Map<String, dynamic>.from(item),
              fallbackId: 'entry_$i',
            ),
          );
        }
      }
    } else if (rawEntries is Map) {
      rawEntries.forEach((key, value) {
        if (value is Map) {
          entries.add(
            WorldInfoEntry.fromJson(
              Map<String, dynamic>.from(value),
              fallbackId: 'entry_$key',
            ),
          );
        }
      });
    }

    return WorldInfoBook(
      id: (json['id'] ?? 'wb_$now').toString(),
      name: (json['name'] ?? fallbackName ?? '未命名世界书').toString(),
      description: (json['description'] ?? '').toString(),
      scanDepth: _toInt(json['scan_depth'] ?? json['scanDepth'], 6),
      tokenBudget: _toInt(json['tokenBudget'] ?? json['token_budget'], 1200),
      recursiveScanning:
          json['recursive_scanning'] == true ||
          json['recursiveScanning'] == true,
      entries: entries,
      extensions: json['extensions'] is Map
          ? Map<String, dynamic>.from(json['extensions'] as Map)
          : const {},
      createdAt: _toInt(json['createdAt'] ?? json['created_at'], now),
      updatedAt: _toInt(json['updatedAt'] ?? json['updated_at'], now),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'scan_depth': scanDepth,
    'tokenBudget': tokenBudget,
    'recursive_scanning': recursiveScanning,
    'entries': entries.map((e) => e.toJson()).toList(),
    if (extensions.isNotEmpty) 'extensions': extensions,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  /// Export in SillyTavern `{ entries: { "0": {...} } }` lorebook format.
  Map<String, dynamic> toSTJson() {
    final map = <String, dynamic>{};
    for (var i = 0; i < entries.length; i++) {
      map['$i'] = entries[i].toSTJson(i);
    }
    return {
      'name': name,
      'description': description,
      'scan_depth': scanDepth,
      'token_budget': tokenBudget,
      'recursive_scanning': recursiveScanning,
      'entries': map,
    };
  }

  WorldInfoBook copyWith({
    String? id,
    String? name,
    String? description,
    int? scanDepth,
    int? tokenBudget,
    bool? recursiveScanning,
    List<WorldInfoEntry>? entries,
    Map<String, dynamic>? extensions,
    int? createdAt,
    int? updatedAt,
  }) {
    return WorldInfoBook(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      scanDepth: scanDepth ?? this.scanDepth,
      tokenBudget: tokenBudget ?? this.tokenBudget,
      recursiveScanning: recursiveScanning ?? this.recursiveScanning,
      entries: entries ?? this.entries,
      extensions: extensions ?? this.extensions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

List<String> _parseKeyList(Object? value) {
  if (value is List) {
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  if (value is String) {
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

String _normalizeRole(Object? role) {
  if (role is String &&
      (role == 'system' || role == 'user' || role == 'assistant')) {
    return role;
  }
  if (role is num) {
    if (role.toInt() == 1) return 'user';
    if (role.toInt() == 2) return 'assistant';
  }
  return 'system';
}
