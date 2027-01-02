import '../brand.dart';
import '../../models/models.dart';

/// Three-Mode operational architecture for Otherlane:
/// - [AppMode.local]: Pure local APK, BYOK direct LLM calls, local atomic JSON files.
/// - [AppMode.selfHosted]: Connects to user's self-hosted Rust Otherlane server for sync & proxy.
/// - [AppMode.cloud]: Managed cloud platform with multi-device delta sync & community hub.
enum AppMode {
  local('local', '纯本地模式 (BYOK)', '数据仅存本机，直连你配置的 API Key，完全离线可用'),
  selfHosted('self-hosted', '自建服务器模式', '连接你部署的 Rust ${AppBrand.appName} 服务端，实现多端同步与代理'),
  cloud('cloud', '云端服务模式', '账号体系、跨设备云同步与角色卡/插件工坊（敬请期待）');

  final String value;
  final String label;
  final String description;
  const AppMode(this.value, this.label, this.description);

  static AppMode fromRaw(Object? raw) {
    final s = raw?.toString() ?? 'local';
    for (final m in AppMode.values) {
      if (m.value == s) return m;
    }
    return AppMode.local;
  }
}

/// Chunk emitted during streaming chat completion.
class StreamChunk {
  final String contentDelta;
  final String reasoningDelta;
  final bool done;
  final String? error;

  const StreamChunk({
    this.contentDelta = '',
    this.reasoningDelta = '',
    this.done = false,
    this.error,
  });
}

/// Cooperative cancellation token for in-flight HTTP / SSE generations.
class CancelToken {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final fn in List<void Function()>.from(_listeners)) {
      try {
        fn();
      } catch (_) {}
    }
    _listeners.clear();
  }

  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}

/// Input message sent to a [GenerationProvider].
class ChatMessageInput {
  final String role; // 'system' | 'user' | 'assistant'
  final String content;

  /// Source block this message was assembled from: a preset prompt identifier,
  /// `chatHistory`, or a World Info prefix. Diagnostic provenance only;
  /// [toJson] never sends it to the model.
  final String? identifier;

  const ChatMessageInput({required this.role, required this.content, this.identifier});

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

/// Result of an image generation request.
class ImageGenResult {
  final String? localFilePath;
  final String? remoteUrl;
  final String? base64Data;
  final String? revisedPrompt;

  const ImageGenResult({
    this.localFilePath,
    this.remoteUrl,
    this.base64Data,
    this.revisedPrompt,
  });

  String? get bestDisplayPath => localFilePath ?? remoteUrl;
}

/// Connection test result.
class ConnectionTestResult {
  final bool ok;
  final String message;
  final int latencyMs;
  final List<String> models;

  const ConnectionTestResult({
    required this.ok,
    required this.message,
    required this.latencyMs,
    this.models = const [],
  });
}

/// Sync result for Mode 2 (Self-Hosted) and Mode 3 (Cloud).
class SyncResult {
  final bool ok;
  final int pushedCount;
  final int pulledCount;
  final String message;

  const SyncResult({
    required this.ok,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.message = '',
  });
}

/// Mode-agnostic data persistence contract.
abstract class DataRepository {
  Future<void> initialize();

  // Characters
  Future<List<LunaCharacter>> listCharacters();
  Future<void> saveCharacter(LunaCharacter character);
  Future<void> deleteCharacter(String id);

  // World Info Books
  Future<List<WorldInfoBook>> listWorldBooks();
  Future<void> saveWorldBook(WorldInfoBook book);
  Future<void> deleteWorldBook(String id);

  // Presets
  Future<List<ChatCompletionPreset>> listPresets();
  Future<void> savePreset(ChatCompletionPreset preset);
  Future<void> deletePreset(String id);

  // Personas
  Future<List<Persona>> listPersonas();
  Future<void> savePersona(Persona persona);
  Future<void> deletePersona(String id);

  // Chat Sessions & Messages
  Future<List<ChatSession>> listSessions({String? characterId});
  Future<void> saveSession(ChatSession session);
  Future<void> deleteSession(String sessionId);
  Future<List<ChatMessage>> loadMessages(String sessionId);
  Future<void> saveMessages(String sessionId, List<ChatMessage> messages);

  // Story Memories
  Future<List<StoryMemoryEntry>> listMemories({String? characterId});
  Future<void> saveMemory(StoryMemoryEntry memory);
  Future<void> deleteMemory(String id);

  // Regex Scripts
  Future<List<RegexScript>> listRegexScripts();
  Future<void> saveRegexScript(RegexScript script);
  Future<void> deleteRegexScript(String id);

  // Connection Profiles
  Future<List<ConnectionProfile>> listProfiles();
  Future<void> saveProfile(ConnectionProfile profile);
  Future<void> deleteProfile(String id);

  // Themes & Plugins
  Future<List<ThemePack>> listCustomThemes();
  Future<void> saveCustomTheme(ThemePack theme);
  Future<void> deleteCustomTheme(String id);
  Future<List<PluginConfigRecord>> listPluginConfigs();
  Future<void> savePluginConfig(PluginConfigRecord config);
  Future<List<ExternalPluginPackage>> listExternalPlugins();
  Future<void> saveExternalPlugin(ExternalPluginPackage pkg);
  Future<void> deleteExternalPlugin(String id);

  // App-level settings
  Future<Map<String, dynamic>> loadSettings();
  Future<void> saveSettings(Map<String, dynamic> settings);

  // Full Backup / Restore
  Future<LunaBackupPayload> exportBackup();
  Future<void> importBackup(LunaBackupPayload payload, {bool merge = false});
}

/// Mode-agnostic LLM & image generation contract.
abstract class GenerationProvider {
  Stream<StreamChunk> streamChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  });

  Future<String> completeChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  });

  Future<List<String>> listModels(ConnectionProfile profile);

  Future<ConnectionTestResult> testConnection(ConnectionProfile profile);

  Future<ImageGenResult> generateImage(
    ConnectionProfile profile, {
    required String prompt,
    String aspectRatio = '3:4',
    String? saveDirectory,
  });
}

/// Future sync contract for Mode 2 (Self-Hosted) and Mode 3 (Cloud).
abstract class SyncProvider {
  AppMode get mode;
  Future<bool> checkHealth(String serverUrl, {String? authToken});
  Future<SyncResult> syncNow(String serverUrl, {String? authToken});
}

/// Local no-op sync provider used in Mode 1 (Pure Local).
class LocalNoOpSyncProvider implements SyncProvider {
  @override
  AppMode get mode => AppMode.local;

  @override
  Future<bool> checkHealth(String serverUrl, {String? authToken}) async => true;

  @override
  Future<SyncResult> syncNow(String serverUrl, {String? authToken}) async {
    return const SyncResult(ok: true, message: '纯本地模式无需云同步，所有数据已安全保存在本机。');
  }
}
