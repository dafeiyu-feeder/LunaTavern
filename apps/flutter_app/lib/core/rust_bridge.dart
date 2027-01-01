import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../models/models.dart';
import 'contracts/modes.dart';

// --- Native FFI typedefs matching crates/luna-ffi/src/lib.rs ---

typedef _LunaCoreVersionNative = ffi.Pointer<Utf8> Function();
typedef _LunaCoreVersionDart = ffi.Pointer<Utf8> Function();

typedef _LunaUnaryStrNative = ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>);
typedef _LunaUnaryStrDart = ffi.Pointer<Utf8> Function(ffi.Pointer<Utf8>);

typedef _LunaBinaryStrNative = ffi.Pointer<Utf8> Function(
  ffi.Pointer<Utf8>,
  ffi.Pointer<Utf8>,
);
typedef _LunaBinaryStrDart = ffi.Pointer<Utf8> Function(
  ffi.Pointer<Utf8>,
  ffi.Pointer<Utf8>,
);

typedef _LunaFreeStringNative = ffi.Void Function(ffi.Pointer<Utf8>);
typedef _LunaFreeStringDart = void Function(ffi.Pointer<Utf8>);

/// Extracted reasoning block (`<think>...</think>` etc.).
class ReasoningExtractionResult {
  final String? reasoning;
  final String content;
  final bool closed;

  const ReasoningExtractionResult({
    this.reasoning,
    required this.content,
    this.closed = true,
  });
}

/// Extracted HTML/CSS status blocks from a character message.
class HtmlStatusExtractionResult {
  final String cleanContent;
  final List<String> htmlBlocks;

  const HtmlStatusExtractionResult({
    required this.cleanContent,
    this.htmlBlocks = const [],
  });
}

/// Activated World Info entries grouped by SillyTavern insertion position.
class WorldInfoActivationResult {
  final List<WorldInfoEntry> activated;
  final List<WorldInfoEntry> beforeChar;
  final List<WorldInfoEntry> afterChar;
  final List<WorldInfoEntry> beforeAn;
  final List<WorldInfoEntry> afterAn;
  final List<WorldInfoEntry> atDepth;
  final int totalTokens;
  final int budgetTrimmedCount;

  const WorldInfoActivationResult({
    this.activated = const [],
    this.beforeChar = const [],
    this.afterChar = const [],
    this.beforeAn = const [],
    this.afterAn = const [],
    this.atDepth = const [],
    this.totalTokens = 0,
    this.budgetTrimmedCount = 0,
  });
}

/// Prompt assembly output.
class PromptBuildResult {
  final List<ChatMessageInput> messages;
  final WorldInfoActivationResult activatedWorldInfo;
  final int estimatedTokens;
  final int trimmedHistoryCount;

  const PromptBuildResult({
    required this.messages,
    required this.activatedWorldInfo,
    required this.estimatedTokens,
    this.trimmedHistoryCount = 0,
  });
}

/// Bridge to the shared Rust engine (`libluna_core.so`) via `dart:ffi`,
/// with a complete pure-Dart fallback so unit tests and non-FFI environments
/// always work seamlessly.
class RustBridge {
  static RustBridge? _instance;
  static RustBridge get instance => _instance ??= RustBridge();

  ffi.DynamicLibrary? _lib;
  bool _rustLoaded = false;
  String _engineVersion = 'LunaCore Dart-Fallback 1.0.0';

  _LunaCoreVersionDart? _fnCoreVersion;
  _LunaUnaryStrDart? _fnParseCharacterPngB64;
  _LunaBinaryStrDart? _fnExportCharacterPngB64;
  _LunaUnaryStrDart? _fnParseCharacterJson;
  _LunaBinaryStrDart? _fnImportWorldInfoJson;
  _LunaUnaryStrDart? _fnActivateWorldInfo;
  _LunaBinaryStrDart? _fnApplyMacros;
  _LunaUnaryStrDart? _fnApplyRegex;
  _LunaUnaryStrDart? _fnBuildPrompt;
  _LunaUnaryStrDart? _fnExtractReasoning;
  _LunaUnaryStrDart? _fnExtractHtmlStatus;
  _LunaFreeStringDart? _fnFreeString;

  RustBridge({String? explicitLibraryPath, bool forceFallback = false}) {
    if (!forceFallback) {
      _tryLoadLibrary(explicitLibraryPath: explicitLibraryPath);
    }
  }

  bool get isRustLoaded => _rustLoaded;
  String get engineVersion => _engineVersion;

  void _tryLoadLibrary({String? explicitLibraryPath}) {
    final candidates = <String>[
      if (explicitLibraryPath != null && explicitLibraryPath.isNotEmpty)
        explicitLibraryPath,
      if (Platform.isAndroid) 'libluna_core.so',
      if (Platform.isLinux) 'libluna_core.so',
      if (Platform.isMacOS) 'libluna_core.dylib',
      if (Platform.isWindows) 'luna_core.dll',
    ];

    for (final path in candidates) {
      try {
        final lib = ffi.DynamicLibrary.open(path);
        _fnCoreVersion = lib
            .lookupFunction<_LunaCoreVersionNative, _LunaCoreVersionDart>(
              'luna_core_version',
            );
        _fnParseCharacterPngB64 = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_parse_character_png_b64',
            );
        _fnExportCharacterPngB64 = lib
            .lookupFunction<_LunaBinaryStrNative, _LunaBinaryStrDart>(
              'luna_export_character_png_b64',
            );
        _fnParseCharacterJson = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_parse_character_json',
            );
        _fnImportWorldInfoJson = lib
            .lookupFunction<_LunaBinaryStrNative, _LunaBinaryStrDart>(
              'luna_import_world_info_json',
            );
        _fnActivateWorldInfo = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_activate_world_info',
            );
        _fnApplyMacros = lib
            .lookupFunction<_LunaBinaryStrNative, _LunaBinaryStrDart>(
              'luna_apply_macros',
            );
        _fnApplyRegex = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_apply_regex',
            );
        _fnBuildPrompt = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_build_prompt',
            );
        _fnExtractReasoning = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_extract_reasoning',
            );
        _fnExtractHtmlStatus = lib
            .lookupFunction<_LunaUnaryStrNative, _LunaUnaryStrDart>(
              'luna_extract_html_status',
            );
        _fnFreeString = lib
            .lookupFunction<_LunaFreeStringNative, _LunaFreeStringDart>(
              'luna_free_string',
            );

        _lib = lib;
        _rustLoaded = true;
        final ver = _callNullary(_fnCoreVersion!);
        if (ver != null && ver['ok'] == true && ver['data'] != null) {
          _engineVersion = 'Rust Core v${ver['data']}';
        } else {
          _engineVersion = 'Rust Core (FFI)';
        }
        return;
      } catch (_) {
        // Try next candidate or fall back cleanly to pure Dart.
      }
    }
    _lib = null;
    _rustLoaded = false;
  }

  Map<String, dynamic>? _callNullary(_LunaCoreVersionDart fn) {
    final ptr = fn();
    if (ptr == ffi.nullptr) return null;
    try {
      final raw = ptr.toDartString();
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } finally {
      _fnFreeString?.call(ptr);
    }
  }

  Map<String, dynamic>? _callUnary(_LunaUnaryStrDart fn, String arg1) {
    final p1 = arg1.toNativeUtf8();
    ffi.Pointer<Utf8> resPtr = ffi.nullptr;
    try {
      resPtr = fn(p1);
      if (resPtr == ffi.nullptr) return null;
      final decoded = jsonDecode(resPtr.toDartString());
      return decoded is Map<String, dynamic> ? decoded : null;
    } finally {
      calloc.free(p1);
      if (resPtr != ffi.nullptr) {
        _fnFreeString?.call(resPtr);
      }
    }
  }

  Map<String, dynamic>? _callBinary(
    _LunaBinaryStrDart fn,
    String arg1,
    String arg2,
  ) {
    final p1 = arg1.toNativeUtf8();
    final p2 = arg2.toNativeUtf8();
    ffi.Pointer<Utf8> resPtr = ffi.nullptr;
    try {
      resPtr = fn(p1, p2);
      if (resPtr == ffi.nullptr) return null;
      final decoded = jsonDecode(resPtr.toDartString());
      return decoded is Map<String, dynamic> ? decoded : null;
    } finally {
      calloc.free(p1);
      calloc.free(p2);
      if (resPtr != ffi.nullptr) {
        _fnFreeString?.call(resPtr);
      }
    }
  }

  // =========================================================================
  // 1. Character Card V2 PNG & JSON
  // =========================================================================

  LunaCharacter parseCharacterPngBytes(Uint8List pngBytes) {
    final b64 = base64Encode(pngBytes);
    if (_rustLoaded && _fnParseCharacterPngB64 != null) {
      final res = _callUnary(_fnParseCharacterPngB64!, b64);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        return LunaCharacter.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
        );
      }
      if (res != null && res['ok'] == false) {
        throw FormatException(
          res['error']?.toString() ?? 'Failed to parse PNG character card',
        );
      }
    }
    return _dartParseCharacterPng(pngBytes);
  }

  Uint8List exportCharacterPngBytes(
    LunaCharacter character, {
    Uint8List? basePngBytes,
  }) {
    final srcBytes = (basePngBytes != null && _isPng(basePngBytes))
        ? basePngBytes
        : _minimalPngBytes();
    if (_rustLoaded && _fnExportCharacterPngB64 != null) {
      final res = _callBinary(
        _fnExportCharacterPngB64!,
        base64Encode(srcBytes),
        jsonEncode(character.toCardV2Json()),
      );
      if (res != null && res['ok'] == true && res['data'] is String) {
        return base64Decode(res['data'] as String);
      }
    }
    return _dartExportCharacterPng(srcBytes, character);
  }

  LunaCharacter parseCharacterJson(String rawJson) {
    if (_rustLoaded && _fnParseCharacterJson != null) {
      final res = _callUnary(_fnParseCharacterJson!, rawJson);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        return LunaCharacter.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
        );
      }
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Invalid character JSON: expected an object');
    }
    return LunaCharacter.fromJson(Map<String, dynamic>.from(decoded));
  }

  // =========================================================================
  // 2. World Info Import & Activation
  // =========================================================================

  WorldInfoBook importWorldInfoJson(String rawJson, {String? name}) {
    if (_rustLoaded && _fnImportWorldInfoJson != null) {
      final res = _callBinary(_fnImportWorldInfoJson!, rawJson, name ?? '');
      if (res != null && res['ok'] == true && res['data'] is Map) {
        return WorldInfoBook.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
        );
      }
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is List) {
      return WorldInfoBook.fromJson({
        'entries': decoded,
      }, fallbackName: name ?? '导入世界书');
    }
    if (decoded is Map) {
      return WorldInfoBook.fromJson(
        Map<String, dynamic>.from(decoded),
        fallbackName: name,
      );
    }
    throw const FormatException('Invalid World Info JSON');
  }

  WorldInfoActivationResult activateWorldInfo({
    required List<WorldInfoBook> books,
    required List<ChatMessageInput> messages,
    int? maxBudgetTokens,
    int maxRecursionSteps = 3,
    int? defaultScanDepth,
    int? seed,
  }) {
    if (_rustLoaded && _fnActivateWorldInfo != null) {
      final payload = jsonEncode({
        'books': books.map((b) => b.toJson()).toList(),
        'messages': messages.map((m) => m.toJson()).toList(),
        'options': {
          'maxBudgetTokens': ?maxBudgetTokens,
          'maxRecursionSteps': maxRecursionSteps,
          'defaultScanDepth': ?defaultScanDepth,
          'seed': ?seed,
        },
      });
      final res = _callUnary(_fnActivateWorldInfo!, payload);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        return _parseWorldInfoActivationResult(
          Map<String, dynamic>.from(res['data'] as Map),
        );
      }
    }
    return _dartActivateWorldInfo(
      books: books,
      messages: messages,
      maxBudgetTokens: maxBudgetTokens,
      maxRecursionSteps: maxRecursionSteps,
      defaultScanDepth: defaultScanDepth,
      seed: seed,
    );
  }

  // =========================================================================
  // 3. Macros
  // =========================================================================

  String applyMacros(String text, Map<String, dynamic> context) {
    if (text.isEmpty || !text.contains('{{')) return text;
    if (_rustLoaded && _fnApplyMacros != null) {
      final res = _callBinary(_fnApplyMacros!, text, jsonEncode(context));
      if (res != null && res['ok'] == true && res['data'] is String) {
        return res['data'] as String;
      }
    }
    return _dartApplyMacros(text, context);
  }

  // =========================================================================
  // 4. Regex Engine
  // =========================================================================

  String applyRegex({
    required String text,
    required List<RegexScript> scripts,
    int placement = 2,
    bool isDisplay = false,
    bool isPrompt = false,
    int? depth,
    Map<String, dynamic>? macroContext,
    String? characterId,
  }) {
    if (text.isEmpty || scripts.isEmpty) return text;
    if (_rustLoaded && _fnApplyRegex != null) {
      final payload = jsonEncode({
        'text': text,
        'scripts': scripts.map((s) => s.toJson()).toList(),
        'options': {
          'placement': placement,
          'isDisplay': isDisplay,
          'isPrompt': isPrompt,
          'depth': ?depth,
          'macroContext': ?macroContext,
          'characterId': ?characterId,
        },
      });
      final res = _callUnary(_fnApplyRegex!, payload);
      if (res != null && res['ok'] == true && res['data'] is String) {
        return res['data'] as String;
      }
    }
    return _dartApplyRegex(
      text: text,
      scripts: scripts,
      placement: placement,
      isDisplay: isDisplay,
      isPrompt: isPrompt,
      depth: depth,
      macroContext: macroContext,
      characterId: characterId,
    );
  }

  // =========================================================================
  // 5. Preset Import & Prompt Builder
  // =========================================================================

  ChatCompletionPreset importPresetJson(String rawJson, {String? name}) {
    // The native runtime consumes one order, but exports need every group.
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Invalid preset JSON: expected an object');
    }
    final map = Map<String, dynamic>.from(decoded);
    final hasPrompts = map['prompts'] is List;
    final hasOrder = map['prompt_order'] is List || map['promptOrder'] is List;
    if (!hasPrompts && !hasOrder) {
      throw const FormatException(
        'Invalid preset JSON: not a Chat Completion preset object',
      );
    }
    return ChatCompletionPreset.fromJson(map, fallbackName: name);
  }

  PromptBuildResult buildPrompt({
    WordRange? wordRange,
    String? customOverlay,
    String? bracketStyle,
    String? rerollDirective,
    bool prefixCacheFriendly = false,
    required LunaCharacter character,
    Persona? persona,
    ChatCompletionPreset? preset,
    required List<ChatMessage> messages,
    List<WorldInfoBook> worldBooks = const [],
    List<StoryMemoryEntry> storyMemories = const [],
    List<RegexScript> regexScripts = const [],
    List<Map<String, dynamic>> extraInjections = const [],
    Map<String, String> customMacros = const {},
    String? authorsNote,
    int? authorsNoteDepth,
  }) {
    final activePreset = preset ?? defaultChatPreset;
    if (_rustLoaded && _fnBuildPrompt != null) {
      final payload = jsonEncode({
        'character': character.toJson(),
        if (persona != null) 'persona': persona.toJson(),
        'preset': activePreset.toJson()
          ..['extensions'] = {
            'regex_scripts': activePreset.regexScripts
                .map((s) => s.toJson())
                .toList(),
          },
        if (wordRange != null) 'wordRange': [wordRange.min, wordRange.max],
        if (customOverlay != null && customOverlay.trim().isNotEmpty)
          'customOverlay': customOverlay.trim(),
        if (bracketStyle != null && bracketStyle.trim().isNotEmpty)
          'bracketStyle': bracketStyle.trim(),
        if (rerollDirective != null && rerollDirective.trim().isNotEmpty)
          'rerollDirective': rerollDirective.trim(),
        if (prefixCacheFriendly) 'prefixCacheFriendly': true,
        'messages': messages.map((m) => m.toJson()).toList(),
        'worldBooks': worldBooks.map((b) => b.toJson()).toList(),
        'storyMemories': storyMemories.map((m) => m.toJson()).toList(),
        'regexScripts': regexScripts.map((r) => r.toJson()).toList(),
        'extraInjections': extraInjections,
        'customMacros': customMacros,
        'authorsNote': ?authorsNote,
        'authorsNoteDepth': ?authorsNoteDepth,
      });
      final res = _callUnary(_fnBuildPrompt!, payload);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data'] as Map);
        final rawMsgs = data['messages'] is List
            ? data['messages'] as List
            : const [];
        final outMsgs = rawMsgs
            .whereType<Map>()
            .map(
              (m) => ChatMessageInput(
                role: (m['role'] ?? 'system').toString(),
                content: (m['content'] ?? '').toString(),
                identifier: m['identifier']?.toString(),
              ),
            )
            .toList();
        final wi = data['activatedWorldInfo'] is Map
            ? _parseWorldInfoActivationResult(
                Map<String, dynamic>.from(data['activatedWorldInfo'] as Map),
              )
            : const WorldInfoActivationResult();
        return PromptBuildResult(
          messages: outMsgs,
          activatedWorldInfo: wi,
          estimatedTokens: (data['estimatedTokens'] is num)
              ? (data['estimatedTokens'] as num).toInt()
              : 0,
          trimmedHistoryCount: (data['trimmedHistoryCount'] is num)
              ? (data['trimmedHistoryCount'] as num).toInt()
              : 0,
        );
      }
    }
    return _dartBuildPrompt(
      character: character,
      persona: persona,
      preset: activePreset,
      messages: messages,
      worldBooks: worldBooks,
      storyMemories: storyMemories,
      regexScripts: [...regexScripts, ...activePreset.regexScripts],
      wordRange: wordRange,
      customOverlay: customOverlay,
      bracketStyle: bracketStyle,
      rerollDirective: rerollDirective,
      prefixCacheFriendly: prefixCacheFriendly,
      extraInjections: extraInjections,
      customMacros: customMacros,
      authorsNote: authorsNote,
      authorsNoteDepth: authorsNoteDepth,
    );
  }

  // =========================================================================
  // 6. Reasoning & HTML Status Extraction
  // =========================================================================

  ReasoningExtractionResult extractReasoning(String text) {
    if (_rustLoaded && _fnExtractReasoning != null) {
      final res = _callUnary(_fnExtractReasoning!, text);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        final d = Map<String, dynamic>.from(res['data'] as Map);
        return ReasoningExtractionResult(
          reasoning: d['reasoning']?.toString(),
          content: (d['content'] ?? '').toString(),
          closed: d['closed'] != false,
        );
      }
    }
    return _dartExtractReasoning(text);
  }

  HtmlStatusExtractionResult extractHtmlStatus(String text) {
    if (_rustLoaded && _fnExtractHtmlStatus != null) {
      final res = _callUnary(_fnExtractHtmlStatus!, text);
      if (res != null && res['ok'] == true && res['data'] is Map) {
        final d = Map<String, dynamic>.from(res['data'] as Map);
        final rawBlocks = d['htmlBlocks'] ?? d['html_blocks'];
        return HtmlStatusExtractionResult(
          cleanContent: (d['cleanContent'] ?? d['clean_content'] ?? text)
              .toString(),
          htmlBlocks: rawBlocks is List
              ? rawBlocks.map((e) => e.toString()).toList()
              : const [],
        );
      }
    }
    return _dartExtractHtmlStatus(text);
  }

  // =========================================================================
  // Pure-Dart Fallback Implementations
  // =========================================================================

  static const List<int> _pngSig = [137, 80, 78, 71, 13, 10, 26, 10];

  bool _isPng(Uint8List bytes) {
    if (bytes.length < 8) return false;
    for (var i = 0; i < 8; i++) {
      if (bytes[i] != _pngSig[i]) return false;
    }
    return true;
  }

  LunaCharacter _dartParseCharacterPng(Uint8List bytes) {
    if (!_isPng(bytes)) {
      throw const FormatException('Not a valid PNG image');
    }
    final bd = ByteData.sublistView(bytes);
    int offset = 8;
    String? ccv3Payload;
    String? charaPayload;

    while (offset + 12 <= bytes.length) {
      final length = bd.getUint32(offset, Endian.big);
      final type = ascii.decode(bytes.sublist(offset + 4, offset + 8));
      final dataStart = offset + 8;
      final dataEnd = dataStart + length;
      if (dataEnd + 4 > bytes.length) break;

      if (type == 'tEXt') {
        final chunkData = bytes.sublist(dataStart, dataEnd);
        final nulIdx = chunkData.indexOf(0);
        if (nulIdx > 0) {
          final keyword = latin1
              .decode(chunkData.sublist(0, nulIdx))
              .toLowerCase();
          final value = latin1.decode(chunkData.sublist(nulIdx + 1));
          if (keyword == 'ccv3') {
            ccv3Payload = value;
          } else if (keyword == 'chara') {
            charaPayload = value;
          }
        }
      } else if (type == 'IEND') {
        break;
      }
      offset = dataEnd + 4;
    }

    final rawB64 = ccv3Payload ?? charaPayload;
    if (rawB64 == null || rawB64.isEmpty) {
      throw const FormatException(
        'No SillyTavern chara / ccv3 metadata found in PNG',
      );
    }
    final jsonStr = utf8.decode(base64Decode(rawB64.trim()));
    final decoded = jsonDecode(jsonStr);
    if (decoded is! Map) {
      throw const FormatException('Decoded chara payload is not a JSON object');
    }
    return LunaCharacter.fromJson(Map<String, dynamic>.from(decoded));
  }

  Uint8List _dartExportCharacterPng(
    Uint8List basePng,
    LunaCharacter character,
  ) {
    if (!_isPng(basePng)) {
      basePng = _minimalPngBytes();
    }
    final bd = ByteData.sublistView(basePng);
    final out = BytesBuilder();
    out.add(_pngSig);

    final v2B64 = base64Encode(
      utf8.encode(jsonEncode(character.toCardV2Json())),
    );
    final textChunkData = BytesBuilder()
      ..add(latin1.encode('chara'))
      ..addByte(0)
      ..add(latin1.encode(v2B64));
    final textChunk = _buildPngChunk('tEXt', textChunkData.toBytes());

    int offset = 8;
    bool inserted = false;
    while (offset + 12 <= basePng.length) {
      final length = bd.getUint32(offset, Endian.big);
      final type = ascii.decode(basePng.sublist(offset + 4, offset + 8));
      final chunkEnd = offset + 12 + length;
      if (chunkEnd > basePng.length) break;

      if (type == 'tEXt') {
        final chunkData = basePng.sublist(offset + 8, offset + 8 + length);
        final nulIdx = chunkData.indexOf(0);
        if (nulIdx > 0) {
          final kw = latin1.decode(chunkData.sublist(0, nulIdx)).toLowerCase();
          if (kw == 'chara' || kw == 'ccv3') {
            offset = chunkEnd;
            continue;
          }
        }
      }

      if (type == 'IEND' && !inserted) {
        out.add(textChunk);
        inserted = true;
      }

      out.add(basePng.sublist(offset, chunkEnd));
      offset = chunkEnd;
      if (type == 'IEND') break;
    }

    if (!inserted) {
      out.add(textChunk);
      out.add(_buildPngChunk('IEND', Uint8List(0)));
    }
    return out.toBytes();
  }

  Uint8List _buildPngChunk(String type, Uint8List data) {
    final typeBytes = ascii.encode(type);
    final header = ByteData(4)..setUint32(0, data.length, Endian.big);
    final crcInput = BytesBuilder()
      ..add(typeBytes)
      ..add(data);
    final crcVal = _crc32(crcInput.toBytes());
    final crcBuf = ByteData(4)..setUint32(0, crcVal, Endian.big);
    return (BytesBuilder()
          ..add(header.buffer.asUint8List())
          ..add(typeBytes)
          ..add(data)
          ..add(crcBuf.buffer.asUint8List()))
        .toBytes();
  }

  static final List<int> _crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
    }
    return c;
  });

  int _crc32(Uint8List bytes) {
    var c = 0xFFFFFFFF;
    for (final b in bytes) {
      c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
    }
    return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  Uint8List _minimalPngBytes() {
    // 1x1 midnight indigo PNG (#0B0D17)
    return base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNgYGBgAAAABAABJzQnCgAAAABJRU5ErkJggg==',
    );
  }

  WorldInfoActivationResult _parseWorldInfoActivationResult(
    Map<String, dynamic> data,
  ) {
    List<WorldInfoEntry> parseList(Object? raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => WorldInfoEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    final byPos = data['byPosition'] ?? data['by_position'];
    final posMap = byPos is Map
        ? Map<String, dynamic>.from(byPos)
        : const <String, dynamic>{};

    return WorldInfoActivationResult(
      activated: parseList(data['activated']),
      beforeChar: parseList(posMap['before_char'] ?? posMap['beforeChar']),
      afterChar: parseList(posMap['after_char'] ?? posMap['afterChar']),
      beforeAn: parseList(posMap['before_an'] ?? posMap['beforeAn']),
      afterAn: parseList(posMap['after_an'] ?? posMap['afterAn']),
      atDepth: parseList(posMap['at_depth'] ?? posMap['atDepth']),
      totalTokens: (data['totalTokens'] ?? data['total_tokens']) is num
          ? ((data['totalTokens'] ?? data['total_tokens']) as num).toInt()
          : 0,
      budgetTrimmedCount:
          (data['budgetTrimmedCount'] ?? data['budget_trimmed_count']) is num
          ? ((data['budgetTrimmedCount'] ?? data['budget_trimmed_count'])
                    as num)
                .toInt()
          : 0,
    );
  }

  bool _keyMatches(
    String haystack,
    String rawKey, {
    bool caseSensitive = false,
    bool wholeWords = false,
  }) {
    final key = rawKey.trim();
    if (key.isEmpty) return false;

    // Regex literal `/pattern/flags`
    if (key.startsWith('/') && key.lastIndexOf('/') > 0) {
      final lastSlash = key.lastIndexOf('/');
      final pattern = key.substring(1, lastSlash);
      final flags = key.substring(lastSlash + 1);
      try {
        final reg = RegExp(
          pattern,
          caseSensitive: !flags.contains('i'),
          multiLine: flags.contains('m'),
          dotAll: flags.contains('s'),
        );
        return reg.hasMatch(haystack);
      } catch (_) {
        return false;
      }
    }

    if (wholeWords) {
      final escaped = RegExp.escape(key);
      final isAsciiWord = RegExp(r'^[A-Za-z0-9_]+$').hasMatch(key);
      final pattern = isAsciiWord ? r'\b' + escaped + r'\b' : escaped;
      return RegExp(pattern, caseSensitive: caseSensitive).hasMatch(haystack);
    }

    if (caseSensitive) {
      return haystack.contains(key);
    }
    return haystack.toLowerCase().contains(key.toLowerCase());
  }

  bool _matchesEntry(WorldInfoEntry entry, String scanText) {
    if (!entry.enabled) return false;
    if (entry.constant) return true;
    if (entry.keys.isEmpty) return false;

    final cs = entry.caseSensitive ?? false;
    final ww = entry.matchWholeWords ?? false;

    final primaryHit = entry.keys.any(
      (k) => _keyMatches(scanText, k, caseSensitive: cs, wholeWords: ww),
    );
    if (!primaryHit) return false;

    if (entry.selective && entry.secondaryKeys.isNotEmpty) {
      final matches = entry.secondaryKeys.map(
        (k) => _keyMatches(scanText, k, caseSensitive: cs, wholeWords: ww),
      );
      switch (entry.selectiveLogic) {
        case 0: // AND_ANY
          return matches.any((m) => m);
        case 1: // NOT_ALL
          return !matches.every((m) => m);
        case 2: // NOT_ANY
          return !matches.any((m) => m);
        case 3: // AND_ALL
          return matches.every((m) => m);
      }
    }
    return true;
  }

  WorldInfoActivationResult _dartActivateWorldInfo({
    required List<WorldInfoBook> books,
    required List<ChatMessageInput> messages,
    int? maxBudgetTokens,
    int maxRecursionSteps = 3,
    int? defaultScanDepth,
    int? seed,
  }) {
    final rng = seed != null ? Random(seed) : Random();
    final activatedMap = <String, WorldInfoEntry>{};
    final blockedKeys = <String>{};
    final allEntries = <(WorldInfoBook, WorldInfoEntry)>[];

    for (final book in books) {
      for (final entry in book.entries) {
        if (entry.enabled) {
          allEntries.add((book, entry));
        }
      }
    }

    String buildSliceText(List<ChatMessageInput> slice, int depth) {
      if (depth <= 0 || slice.isEmpty) return '';
      final start = max(0, slice.length - depth);
      return slice.sublist(start).map((m) => m.content).join('\n');
    }

    // Initial pass with deterministic timed effects (`delay`, `sticky`, `cooldown`)
    for (final (book, entry) in allEntries) {
      final entryKey = '${book.id}::${entry.id}';
      final depth = entry.scanDepth ?? book.scanDepth;
      final effectiveDepth = defaultScanDepth != null && entry.scanDepth == null
          ? defaultScanDepth
          : depth;
      final delay = entry.delay ?? 0;
      if (delay > 0 && messages.length < delay) {
        blockedKeys.add(entryKey);
        continue;
      }

      final sticky = entry.sticky ?? 0;
      final cooldown = entry.cooldown ?? 0;
      if (!entry.constant && (sticky > 0 || cooldown > 0)) {
        if (messages.isEmpty || entry.keys.isEmpty) continue;
        final activeSpan = max(1, sticky);
        int? lastTrigger;
        for (var t = 0; t < messages.length; t++) {
          if (delay > 0 && (t + 1) < delay) continue;
          if (lastTrigger != null) {
            final elapsed = t - lastTrigger;
            if (elapsed < activeSpan) continue;
            if (cooldown > 0 && elapsed < activeSpan + cooldown) continue;
          }
          final sliceText = buildSliceText(
            messages.sublist(0, t + 1),
            effectiveDepth,
          );
          if (_matchesEntry(entry, sliceText)) {
            lastTrigger = t;
          }
        }
        final lastIdx = messages.length - 1;
        if (lastTrigger != null) {
          final elapsed = lastIdx - lastTrigger;
          if (elapsed < activeSpan) {
            if (entry.probability >= 100 ||
                rng.nextInt(100) < entry.probability) {
              activatedMap[entryKey] = entry;
            }
          } else if (cooldown > 0 && elapsed < activeSpan + cooldown) {
            blockedKeys.add(entryKey);
          }
        }
        continue;
      }

      final scanText = buildSliceText(messages, effectiveDepth);
      if (_matchesEntry(entry, scanText)) {
        if (entry.probability >= 100 || rng.nextInt(100) < entry.probability) {
          activatedMap[entryKey] = entry;
        }
      }
    }

    // Recursion passes
    for (var step = 0; step < maxRecursionSteps; step++) {
      final recursionBuffer = activatedMap.values
          .where((e) => e.preventRecursion != true)
          .map((e) => e.content)
          .join('\n');
      if (recursionBuffer.isEmpty) break;

      bool addedAny = false;
      for (final (book, entry) in allEntries) {
        if (!book.recursiveScanning) continue;
        final key = '${book.id}::${entry.id}';
        if (activatedMap.containsKey(key) || blockedKeys.contains(key)) {
          continue;
        }
        if (entry.excludeRecursion == true) continue;
        if (_matchesEntry(entry, recursionBuffer)) {
          if (entry.probability >= 100 ||
              rng.nextInt(100) < entry.probability) {
            activatedMap[key] = entry;
            addedAny = true;
          }
        }
      }
      if (!addedAny) break;
    }

    // Sort by priority (constant first, order descending) for budget trimming
    final sorted = activatedMap.values.toList()
      ..sort((a, b) {
        if (a.constant != b.constant) return a.constant ? -1 : 1;
        return b.order.compareTo(a.order);
      });

    final budget =
        maxBudgetTokens ??
        (books.isNotEmpty
            ? books.map((b) => b.tokenBudget).reduce((a, b) => a + b)
            : 1200);
    final selected = <WorldInfoEntry>[];
    int totalTokens = 0;
    int trimmed = 0;

    for (final entry in sorted) {
      final cost = estimateTokens(entry.content);
      if (budget > 0 && totalTokens + cost > budget && !entry.constant) {
        trimmed++;
        continue;
      }
      selected.add(entry);
      totalTokens += cost;
    }

    // Final presentation order: ascending by order (matching Rust core)
    selected.sort((a, b) => a.order.compareTo(b.order));

    return WorldInfoActivationResult(
      activated: selected,
      beforeChar: selected
          .where((e) => e.position == WorldInfoPosition.beforeChar)
          .toList(),
      afterChar: selected
          .where((e) => e.position == WorldInfoPosition.afterChar)
          .toList(),
      beforeAn: selected
          .where((e) => e.position == WorldInfoPosition.beforeAn)
          .toList(),
      afterAn: selected
          .where((e) => e.position == WorldInfoPosition.afterAn)
          .toList(),
      atDepth: selected
          .where((e) => e.position == WorldInfoPosition.atDepth)
          .toList(),
      totalTokens: totalTokens,
      budgetTrimmedCount: trimmed,
    );
  }

  String _dartApplyMacros(String text, Map<String, dynamic> context) {
    final now = DateTime.now();
    const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    final customMap = context['custom'] is Map
        ? Map<String, dynamic>.from(context['custom'] as Map)
        : const <String, dynamic>{};

    final rng = Random();

    return text.replaceAllMapped(RegExp(r'\{\{([^{}]+)\}\}'), (match) {
      final raw = match.group(1)!.trim();
      if (raw.startsWith('//')) return '';

      final lower = raw.toLowerCase();
      if (customMap.containsKey(raw)) return customMap[raw].toString();
      if (customMap.containsKey(lower)) return customMap[lower].toString();

      if (lower.startsWith('random:')) {
        final items = raw
            .substring(7)
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (items.isEmpty) return '';
        return items[rng.nextInt(items.length)];
      }
      if (lower.startsWith('roll:')) {
        final spec = raw.substring(5).trim().toLowerCase();
        final m = RegExp(r'^(\d*)d(\d+)([+-]\d+)?$').firstMatch(spec);
        if (m != null) {
          final count = int.tryParse(m.group(1) ?? '') ?? 1;
          final sides = max(1, int.tryParse(m.group(2) ?? '6') ?? 6);
          final mod = int.tryParse(m.group(3) ?? '0') ?? 0;
          var sum = mod;
          for (var i = 0; i < count.clamp(1, 100); i++) {
            sum += rng.nextInt(sides) + 1;
          }
          return '$sum';
        }
      }

      switch (lower) {
        case 'char':
          return (context['char'] ?? '').toString();
        case 'user':
          return (context['user'] ?? '旅人').toString();
        case 'persona':
          return (context['persona'] ?? '').toString();
        case 'description':
          return (context['description'] ?? '').toString();
        case 'personality':
          return (context['personality'] ?? '').toString();
        case 'scenario':
          return (context['scenario'] ?? '').toString();
        case 'time':
          return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        case 'date':
          return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        case 'weekday':
          return weekdays[(now.weekday - 1).clamp(0, 6)];
        case 'lastmessage':
          return (context['lastMessage'] ?? '').toString();
        case 'lastusermessage':
          return (context['lastUserMessage'] ?? '').toString();
        case 'lastcharmessage':
          return (context['lastCharMessage'] ?? '').toString();
        default:
          return match.group(0)!;
      }
    });
  }

  String _dartApplyRegex({
    required String text,
    required List<RegexScript> scripts,
    int placement = 2,
    bool isDisplay = false,
    bool isPrompt = false,
    int? depth,
    Map<String, dynamic>? macroContext,
    String? characterId,
  }) {
    var result = text;
    for (final script in scripts) {
      if (script.disabled) continue;
      if (script.scopedCharacterId != null &&
          script.scopedCharacterId!.isNotEmpty &&
          characterId != null &&
          script.scopedCharacterId != characterId) {
        continue;
      }
      if (!script.placement.contains(placement)) continue;
      if ((script.markdownOnly || script.promptOnly) &&
          !(isDisplay && script.markdownOnly ||
              isPrompt && script.promptOnly)) {
        continue;
      }
      if (depth != null) {
        if (script.minDepth != null && depth < script.minDepth!) continue;
        if (script.maxDepth != null && depth > script.maxDepth!) continue;
      }

      var rawPattern = script.findRegex;
      if (rawPattern.isEmpty) continue;
      if (macroContext != null && script.substituteRegex > 0) {
        rawPattern = _dartApplyMacros(rawPattern, macroContext);
      }

      String pattern = rawPattern;
      bool caseSensitive = true;
      bool multiLine = false;
      bool dotAll = false;
      bool global = true;

      if (rawPattern.startsWith('/') && rawPattern.lastIndexOf('/') > 0) {
        final lastSlash = rawPattern.lastIndexOf('/');
        pattern = rawPattern.substring(1, lastSlash);
        final flags = rawPattern.substring(lastSlash + 1);
        caseSensitive = !flags.contains('i');
        multiLine = flags.contains('m');
        dotAll = flags.contains('s');
        global = flags.isEmpty || flags.contains('g');
      }

      try {
        final regex = RegExp(
          pattern,
          caseSensitive: caseSensitive,
          multiLine: multiLine,
          dotAll: dotAll,
        );
        var replaced = false;
        result = result.replaceAllMapped(regex, (m) {
          if (!global && replaced) return m.group(0)!;
          replaced = true;
          var matched = m.group(0) ?? '';
          for (final trimStr in script.trimStrings) {
            if (trimStr.isNotEmpty) {
              matched = matched.replaceAll(trimStr, '');
            }
          }
          var rep = script.replaceString.replaceAll('{{match}}', matched);
          // Support $1, $2 ... capture groups
          rep = rep.replaceAllMapped(RegExp(r'\$(\d+)'), (gm) {
            final idx = int.tryParse(gm.group(1)!) ?? 0;
            if (idx >= 0 && idx <= m.groupCount) {
              return m.group(idx) ?? '';
            }
            return gm.group(0)!;
          });
          if (macroContext != null) {
            rep = _dartApplyMacros(rep, macroContext);
          }
          return rep;
        });
      } catch (_) {
        // Ignore malformed user regex cleanly
      }
    }
    return result;
  }

  PromptBuildResult _dartBuildPrompt({
    WordRange? wordRange,
    String? customOverlay,
    String? bracketStyle,
    String? rerollDirective,
    bool prefixCacheFriendly = false,
    required LunaCharacter character,
    Persona? persona,
    required ChatCompletionPreset preset,
    required List<ChatMessage> messages,
    List<WorldInfoBook> worldBooks = const [],
    List<StoryMemoryEntry> storyMemories = const [],
    List<RegexScript> regexScripts = const [],
    List<Map<String, dynamic>> extraInjections = const [],
    Map<String, String> customMacros = const {},
    String? authorsNote,
    int? authorsNoteDepth,
  }) {
    // Include character's embedded characterBook as an extra WorldInfoBook
    final combinedBooks = <WorldInfoBook>[...worldBooks];
    if (character.characterBook != null &&
        character.characterBook!.entries.isNotEmpty) {
      final cb = character.characterBook!;
      combinedBooks.add(
        WorldInfoBook(
          id: 'charbook_${character.id}',
          name: cb.name ?? '${character.name} 专属设定',
          scanDepth: cb.scanDepth ?? 5,
          tokenBudget: cb.tokenBudget ?? 800,
          recursiveScanning: cb.recursiveScanning ?? false,
          createdAt: character.createdAt,
          updatedAt: character.updatedAt,
          entries: cb.entries
              .asMap()
              .entries
              .map(
                (e) => WorldInfoEntry(
                  id: 'cb_${e.key}',
                  keys: e.value.keys,
                  secondaryKeys: e.value.secondaryKeys,
                  content: e.value.content,
                  comment: e.value.comment,
                  enabled: e.value.enabled,
                  constant: e.value.constant,
                  selective: e.value.selective,
                  selectiveLogic: e.value.selectiveLogic,
                  order: e.value.insertionOrder,
                  position: WorldInfoPosition.fromRaw(e.value.position),
                  depth: e.value.depth,
                  role: e.value.role,
                  probability: e.value.probability,
                  caseSensitive: e.value.caseSensitive,
                  matchWholeWords: e.value.matchWholeWords,
                  preventRecursion: e.value.preventRecursion,
                  excludeRecursion: e.value.excludeRecursion,
                  scanDepth: e.value.scanDepth,
                  sticky: e.value.sticky,
                  cooldown: e.value.cooldown,
                  delay: e.value.delay,
                ),
              )
              .toList(),
        ),
      );
    }

    String lastMessage = '';
    String lastUserMessage = '';
    String lastCharMessage = '';
    for (final m in messages.reversed) {
      final txt = m.activeContent;
      if (lastMessage.isEmpty && txt.isNotEmpty) lastMessage = txt;
      if (m.role == 'user' && lastUserMessage.isEmpty && txt.isNotEmpty) {
        lastUserMessage = txt;
      }
      if (m.role == 'assistant' && lastCharMessage.isEmpty && txt.isNotEmpty) {
        lastCharMessage = txt;
      }
    }

    final macroCtx = <String, dynamic>{
      'char': character.name,
      'user': persona?.name ?? '旅人',
      'persona': persona?.description ?? '',
      'description': character.description,
      'personality': character.personality,
      'scenario': character.scenario,
      'lastMessage': lastMessage,
      'lastUserMessage': lastUserMessage,
      'lastCharMessage': lastCharMessage,
      'custom': customMacros,
    };

    final simpleHistory = messages
        .map((m) => ChatMessageInput(role: m.role, content: m.activeContent))
        .toList();

    final wi = _dartActivateWorldInfo(
      books: combinedBooks,
      messages: simpleHistory,
    );

    String resolveText(String raw) => _dartApplyMacros(raw, macroCtx).trim();

    final promptMap = {for (final p in preset.prompts) p.identifier: p};
    final preHistory = <ChatMessageInput>[];
    final postHistory = <ChatMessageInput>[];
    final depthInjections = <(int, ChatMessageInput)>[];
    bool seenHistory = false;
    final trimmedOverlay = customOverlay?.trim() ?? '';
    final overlayContent = trimmedOverlay.isEmpty
        ? null
        : resolveText('[用户专属补充设定（仅对本次互动生效）]\n$trimmedOverlay');
    bool overlayInjected = false;

    void pushItem(ChatMessageInput msg) {
      if (msg.content.trim().isEmpty) return;
      if (seenHistory) {
        postHistory.add(msg);
      } else {
        preHistory.add(msg);
      }
    }

    void maybeInjectOverlay() {
      if (overlayInjected || overlayContent == null || overlayContent.isEmpty) {
        return;
      }
      pushItem(
        ChatMessageInput(
          role: 'system',
          content: overlayContent,
          identifier: 'luna:custom_overlay',
        ),
      );
      overlayInjected = true;
    }

    // In-chat depth injections: optional prefix-cache dynamic tail, World Info at_depth, Author's Note
    final beforeCharEntries = <WorldInfoEntry>[];
    final afterCharEntries = <WorldInfoEntry>[];
    if (prefixCacheFriendly) {
      final dynamicEntries = <WorldInfoEntry>[];
      for (final e in wi.beforeChar) {
        if (e.constant) {
          beforeCharEntries.add(e);
        } else {
          dynamicEntries.add(e);
        }
      }
      for (final e in wi.afterChar) {
        if (e.constant) {
          afterCharEntries.add(e);
        } else {
          dynamicEntries.add(e);
        }
      }
      dynamicEntries.sort((a, b) => a.order.compareTo(b.order));
      final dynamicText = dynamicEntries
          .map((e) => resolveText(e.content))
          .where((s) => s.isNotEmpty)
          .join('\n\n');
      if (dynamicText.isNotEmpty) {
        depthInjections.add((
          2,
          ChatMessageInput(
            role: 'system',
            content: '<lorebook_context>\n$dynamicText\n</lorebook_context>',
            identifier: 'wi:dynamic_tail',
          ),
        ));
      }
    } else {
      beforeCharEntries.addAll(wi.beforeChar);
      afterCharEntries.addAll(wi.afterChar);
    }

    for (final entry in wi.atDepth) {
      final txt = resolveText(entry.content);
      if (txt.isEmpty) continue;
      depthInjections.add((
        entry.depth,
        ChatMessageInput(
          role: entry.role,
          content: txt,
          identifier: 'wi:${entry.id}',
        ),
      ));
    }

    final beforeAnText = wi.beforeAn
        .map((e) => resolveText(e.content))
        .where((s) => s.isNotEmpty)
        .join('\n\n');
    final afterAnText = wi.afterAn
        .map((e) => resolveText(e.content))
        .where((s) => s.isNotEmpty)
        .join('\n\n');
    final noteText = authorsNote != null ? resolveText(authorsNote) : '';
    final anJoined = [
      beforeAnText,
      noteText,
      afterAnText,
    ].where((s) => s.isNotEmpty).join('\n\n');
    if (anJoined.isNotEmpty) {
      depthInjections.add((
        authorsNoteDepth ?? 4,
        ChatMessageInput(
          role: 'system',
          content: anJoined,
          identifier: 'authorsNote',
        ),
      ));
    }

    // Start plugin injections
    for (final inj in extraInjections) {
      if (inj['position'] == 'start') {
        final content = resolveText((inj['content'] ?? '').toString());
        if (content.isNotEmpty) {
          preHistory.add(
            ChatMessageInput(
              role: (inj['role'] ?? 'system').toString(),
              content: content,
              identifier: (inj['identifier'] ?? 'plugin:start').toString(),
            ),
          );
        }
      }
    }

    var instruction = wordRange?.instruction;
    for (final ord in preset.promptOrder) {
      if (!ord.enabled) continue;
      var item = promptMap[ord.identifier];
      final overridden =
          item?.injectionPosition != 1 &&
          item?.forbidOverrides != true &&
          switch (ord.identifier) {
            'main' => character.systemPrompt.trim().isNotEmpty,
            'jailbreak' || 'postHistoryInstructions' =>
              character.postHistoryInstructions.trim().isNotEmpty,
            _ => false,
          };
      if (wordRange != null && preset.isHfeilong && item != null) {
        if (ord.identifier == ChatCompletionPreset.lengthId) {
          item = item.copyWith(content: wordRange.instruction);
          instruction = null;
        } else if (ord.identifier == ChatCompletionPreset.readingId) {
          final base = item.content.split('本轮表达：').first.trimRight();
          item = item.copyWith(content: '$base\n本轮表达：${wordRange.strategy}');
        }
      } else if (instruction != null &&
          !overridden &&
          item != null &&
          item.marker != true &&
          item.content.trim().isNotEmpty &&
          (item.content.contains('<length_target>') ||
              item.name.contains('篇幅') ||
              item.name.contains('字数'))) {
        item = item.copyWith(content: '$instruction\n${item.content}');
        instruction = null;
      }

      // In-chat preset prompts (injection_position == 1) are injected into the
      // history at their injection depth instead of a pre/post-history bucket.
      if (item != null && item.injectionPosition == 1 && item.marker != true) {
        final content = resolveText(item.content);
        if (content.isNotEmpty) {
          depthInjections.add((
            item.injectionDepth ?? 4,
            ChatMessageInput(
              role: item.role,
              content: content,
              identifier: item.identifier,
            ),
          ));
        }
        continue;
      }

      switch (ord.identifier) {
        case 'main':
          final forbid = item?.forbidOverrides ?? false;
          final raw = character.systemPrompt.trim().isNotEmpty && !forbid
              ? character.systemPrompt
              : (item?.content ?? '');
          pushItem(
            ChatMessageInput(
              role: item?.role ?? 'system',
              content: resolveText(raw),
              identifier: ord.identifier,
            ),
          );
          break;
        case 'worldInfoBefore':
          if (beforeCharEntries.isNotEmpty) {
            final joined = beforeCharEntries
                .map((e) => resolveText(e.content))
                .join('\n\n');
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: '[世界观设定]\n$joined',
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'personaDescription':
          if (persona != null && persona.description.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: resolveText(
                  '[用户设定 (${persona.name})]\n${persona.description}',
                ),
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'charDescription':
          if (character.description.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: resolveText(
                  '[角色档案: {{char}}]\n${character.description}',
                ),
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'charPersonality':
          if (character.personality.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: resolveText('[角色性格]\n${character.personality}'),
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'scenario':
          if (character.scenario.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: resolveText('[当前场景]\n${character.scenario}'),
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'worldInfoAfter':
          maybeInjectOverlay();
          if (afterCharEntries.isNotEmpty) {
            final joined = afterCharEntries
                .map((e) => resolveText(e.content))
                .join('\n\n');
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: '[补充设定]\n$joined',
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'dialogueExamples':
          maybeInjectOverlay();
          if (character.mesExample.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: 'system',
                content: resolveText('[对话示例]\n${character.mesExample}'),
                identifier: ord.identifier,
              ),
            );
          }
          break;
        case 'chatHistory':
          maybeInjectOverlay();
          seenHistory = true;
          break;
        case 'jailbreak':
        case 'postHistoryInstructions':
          final forbid = item?.forbidOverrides ?? false;
          final raw =
              character.postHistoryInstructions.trim().isNotEmpty && !forbid
              ? character.postHistoryInstructions
              : (item?.content ?? '');
          pushItem(
            ChatMessageInput(
              role: item?.role ?? 'system',
              content: resolveText(raw),
              identifier: ord.identifier,
            ),
          );
          break;
        default:
          if (item != null &&
              item.marker != true &&
              item.content.trim().isNotEmpty) {
            pushItem(
              ChatMessageInput(
                role: item.role,
                content: resolveText(item.content),
                identifier: item.identifier,
              ),
            );
          }
      }
    }

    if (!overlayInjected &&
        overlayContent != null &&
        overlayContent.isNotEmpty) {
      preHistory.add(
        ChatMessageInput(
          role: 'system',
          content: overlayContent,
          identifier: 'luna:custom_overlay',
        ),
      );
    }

    // Active story memories (if not already injected by story-memory plugin)
    final hasMemoryInjection = extraInjections.any(
      (inj) => (inj['identifier'] ?? '').toString().startsWith('story_memory'),
    );
    final activeMemories = storyMemories
        .where((m) => m.enabled && m.content.trim().isNotEmpty)
        .toList();
    if (!hasMemoryInjection && activeMemories.isNotEmpty) {
      final memText = activeMemories
          .map((m) => '- ${m.title}: ${resolveText(m.content)}')
          .join('\n');
      preHistory.add(
        ChatMessageInput(
          role: 'system',
          content: '[长期剧情记忆]\n$memText',
          identifier: 'luna.story-memory',
        ),
      );
    }

    // Plugin before_history & end injections
    for (final inj in extraInjections) {
      final pos = (inj['position'] ?? 'before_history').toString();
      final content = resolveText((inj['content'] ?? '').toString());
      if (content.isEmpty) continue;
      if (pos == 'before_history') {
        preHistory.add(
          ChatMessageInput(
            role: (inj['role'] ?? 'system').toString(),
            content: content,
            identifier: (inj['identifier'] ?? 'plugin:before_history')
                .toString(),
          ),
        );
      } else if (pos == 'end') {
        postHistory.add(
          ChatMessageInput(
            role: (inj['role'] ?? 'system').toString(),
            content: content,
            identifier: (inj['identifier'] ?? 'plugin:end').toString(),
          ),
        );
      }
    }

    if (instruction != null) {
      postHistory.add(
        ChatMessageInput(
          role: 'system',
          content: instruction,
          identifier: 'luna:wordRange',
        ),
      );
    }

    final normalizedBracket = bracketStyle?.trim();
    if (normalizedBracket == 'high') {
      postHistory.add(
        const ChatMessageInput(
          role: 'system',
          content: '[描写风格偏好：请增加细腻的（动作、神态与环境细节）括号描写比重，丰富画面感与情绪张力。]',
          identifier: 'luna:bracket_style',
        ),
      );
    } else if (normalizedBracket == 'low') {
      postHistory.add(
        const ChatMessageInput(
          role: 'system',
          content: '[描写风格偏好：请减少括号动作与环境描写，保持精炼，以更直接紧凑的对白推进剧情节奏。]',
          identifier: 'luna:bracket_style',
        ),
      );
    }

    final trimmedDirective = rerollDirective?.trim() ?? '';
    if (trimmedDirective.isNotEmpty) {
      postHistory.add(
        ChatMessageInput(
          role: 'system',
          content: resolveText('[本轮重说导演要求（仅对当前这次重新生成生效）]\n$trimmedDirective'),
          identifier: 'luna:reroll_directive',
        ),
      );
    }

    // Process history messages with Macros + Prompt Regex
    final processedHistory = <ChatMessageInput>[];
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      final depth = messages.length - 1 - i;
      var txt = resolveText(m.activeContent);
      if (regexScripts.isNotEmpty &&
          (m.role == 'user' || m.role == 'assistant')) {
        txt = _dartApplyRegex(
          text: txt,
          scripts: regexScripts,
          placement: m.role == 'user' ? 1 : 2,
          isPrompt: true,
          depth: depth,
          macroContext: macroCtx,
          characterId: character.id,
        );
      }
      if (txt.trim().isNotEmpty) {
        processedHistory.add(
          ChatMessageInput(
            role: m.role,
            content: txt,
            identifier: 'chatHistory',
          ),
        );
      }
    }

    // Token budget trimming (preserve most recent history)
    final maxPromptTokens = max(512, preset.maxContext - preset.maxTokens);
    int fixedTokens = 0;
    for (final m in [...preHistory, ...postHistory]) {
      fixedTokens += estimateTokens(m.content) + 4;
    }
    for (final (_, m) in depthInjections) {
      fixedTokens += estimateTokens(m.content) + 4;
    }

    final keptNewestFirst = <ChatMessageInput>[];
    int historyTokens = 0;
    int trimmedCount = 0;
    if (seenHistory) {
      for (var i = processedHistory.length - 1; i >= 0; i--) {
        final msg = processedHistory[i];
        final cost = estimateTokens(msg.content) + 4;
        if (keptNewestFirst.isNotEmpty &&
            fixedTokens + historyTokens + cost > maxPromptTokens) {
          trimmedCount = i + 1;
          break;
        }
        keptNewestFirst.add(msg);
        historyTokens += cost;
      }
    } else {
      // chatHistory disabled or missing from prompt_order: no history in the prompt.
      trimmedCount = processedHistory.length;
    }

    final keptHistory = seenHistory
        ? keptNewestFirst.reversed.toList()
        : <ChatMessageInput>[];
    if (seenHistory) {
      // In-chat depth injections land inside the kept history at their depth.
      for (final (depth, msg) in depthInjections) {
        keptHistory.insert(max(0, keptHistory.length - depth), msg);
      }
    } else {
      // Without chat history, in-chat injections fall to the bottom of the prompt.
      postHistory.addAll(depthInjections.map((t) => t.$2));
    }

    final finalMessages = <ChatMessageInput>[
      ...preHistory,
      ...keptHistory,
      ...postHistory,
    ];

    return PromptBuildResult(
      messages: finalMessages,
      activatedWorldInfo: wi,
      estimatedTokens: fixedTokens + historyTokens,
      trimmedHistoryCount: trimmedCount,
    );
  }

  ReasoningExtractionResult _dartExtractReasoning(String text) {
    final blocks = <String>[];
    var clean = text;
    bool closed = true;

    final paired = RegExp(
      r'<(think|thought|thinking)>([\s\S]*?)</\1>',
      caseSensitive: false,
    );
    clean = clean.replaceAllMapped(paired, (m) {
      final inner = (m.group(2) ?? '').trim();
      if (inner.isNotEmpty) blocks.add(inner);
      return '';
    });

    // Handle unclosed streaming `<think>...`
    final unclosed = RegExp(
      r'<(think|thought|thinking)>([\s\S]*)$',
      caseSensitive: false,
    );
    final um = unclosed.firstMatch(clean);
    if (um != null) {
      closed = false;
      final inner = (um.group(2) ?? '').trim();
      if (inner.isNotEmpty) blocks.add(inner);
      clean = clean.substring(0, um.start);
    }

    return ReasoningExtractionResult(
      reasoning: blocks.isEmpty ? null : blocks.join('\n\n'),
      content: clean.trim(),
      closed: closed,
    );
  }

  HtmlStatusExtractionResult _dartExtractHtmlStatus(String text) {
    final blocks = <String>[];
    var clean = text;

    // 1. Fenced ```html ... ``` blocks
    final fenced = RegExp(r'```html\s*\n([\s\S]*?)```', caseSensitive: false);
    clean = clean.replaceAllMapped(fenced, (m) {
      final html = (m.group(1) ?? '').trim();
      if (html.isNotEmpty) blocks.add(html);
      return '';
    });

    // 2. Standalone <style>...</style><div ...>...</div> or <details>...</details> status cards
    if (blocks.isEmpty) {
      final inlineStatus = RegExp(
        r'((?:<style[\s\S]*?</style>\s*)?<(?:div|details)[^>]*class="[^"]*(?:status|card|hud|panel)[^"]*"[\s\S]*?</(?:div|details)>)',
        caseSensitive: false,
      );
      clean = clean.replaceAllMapped(inlineStatus, (m) {
        final html = (m.group(1) ?? '').trim();
        if (html.isNotEmpty) blocks.add(html);
        return '';
      });
    }

    return HtmlStatusExtractionResult(
      cleanContent: clean.trim(),
      htmlBlocks: blocks,
    );
  }

  /// Rough CJK/Latin hybrid token estimator (~1.5 chars per token for CJK, ~4 for Latin).
  static int estimateTokens(String text) {
    if (text.isEmpty) return 0;
    int cjk = 0;
    int other = 0;
    for (final rune in text.runes) {
      if (rune >= 0x4E00 && rune <= 0x9FFF) {
        cjk++;
      } else {
        other++;
      }
    }
    return ((cjk / 1.5) + (other / 4.0)).ceil();
  }

  /// Helper for diagnostics.
  bool get hasNativeLibraryHandle => _lib != null;
}
