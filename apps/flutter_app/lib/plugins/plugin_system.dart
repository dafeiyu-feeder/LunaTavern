import 'dart:async';

import '../core/contracts/modes.dart';
import '../core/brand.dart';
import '../models/models.dart';
import 'event_bus.dart';

/// UI Slot extension points available to built-in and community plugins.
enum PluginSlotName {
  chatToolbar('chatToolbar'),
  messageActions('messageActions'),
  chatDrawer('chatDrawer'),
  profileSettings('profileSettings'),
  discoverCard('discoverCard');

  final String value;
  const PluginSlotName(this.value);
}

/// Registered UI slot contribution rendered by the Flutter UI layer.
class PluginSlotRegistration {
  final String id;
  final String pluginId;
  final PluginSlotName slot;
  final String title;
  final String? icon;
  final String? description;
  final int order;
  final String? actionId;
  final Map<String, dynamic> payload;

  const PluginSlotRegistration({
    required this.id,
    required this.pluginId,
    required this.slot,
    required this.title,
    this.icon,
    this.description,
    this.order = 100,
    this.actionId,
    this.payload = const {},
  });
}

/// Prompt injection contributed by a plugin during [BeforePromptBuildContext].
class PromptInjectionItem {
  final String role; // 'system' | 'user' | 'assistant'
  final String content;
  final String position; // 'start' | 'before_history' | 'end'
  final String? identifier;

  const PromptInjectionItem({
    this.role = 'system',
    required this.content,
    this.position = 'before_history',
    this.identifier,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'position': position,
        if (identifier != null) 'identifier': identifier,
      };
}

class BeforePromptBuildContext {
  final LunaCharacter character;
  final Persona? persona;
  final ChatCompletionPreset preset;
  final List<ChatMessage> messages;
  final List<WorldInfoBook> worldBooks;
  final List<StoryMemoryEntry> storyMemories;
  final List<RegexScript> regexScripts;
  final Map<String, String> customMacros;
  final List<PromptInjectionItem> extraInjections;

  BeforePromptBuildContext({
    required this.character,
    this.persona,
    required this.preset,
    required this.messages,
    required this.worldBooks,
    required this.storyMemories,
    required this.regexScripts,
    required this.customMacros,
    required this.extraInjections,
  });
}

class AfterPromptBuildContext {
  final LunaCharacter character;
  final Persona? persona;
  final ChatCompletionPreset preset;
  final List<ChatMessageInput> promptMessages;
  int estimatedTokens;

  AfterPromptBuildContext({
    required this.character,
    this.persona,
    required this.preset,
    required this.promptMessages,
    required this.estimatedTokens,
  });
}

/// Mutable payload passed through input / output / display transform hooks.
class MessageHookPayload {
  final String role;
  String text;
  String? reasoning;
  final LunaCharacter? character;
  final String? sessionId;
  final int? depth;
  final Map<String, dynamic>? macroContext;
  final List<RegexScript> regexScripts;
  final Map<String, dynamic> metadata;

  MessageHookPayload({
    required this.role,
    required this.text,
    this.reasoning,
    this.character,
    this.sessionId,
    this.depth,
    this.macroContext,
    this.regexScripts = const [],
    Map<String, dynamic>? metadata,
  }) : metadata = metadata ?? <String, dynamic>{};
}

typedef BeforePromptBuildHook = FutureOr<void> Function(BeforePromptBuildContext ctx);
typedef AfterPromptBuildHook = FutureOr<void> Function(AfterPromptBuildContext ctx);
typedef MessageTransformHook = FutureOr<void> Function(MessageHookPayload payload);
typedef MacroResolver = String Function(Map<String, dynamic> context);

/// Snapshot of a plugin's runtime status for Settings / Plugin Center UI.
class PluginInfoSnapshot {
  final String id;
  final String name;
  final String version;
  final String description;
  final String author;
  final bool isBuiltin;
  final bool enabled;
  final Map<String, dynamic> settings;
  final String? lastError;

  const PluginInfoSnapshot({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    required this.author,
    required this.isBuiltin,
    required this.enabled,
    required this.settings,
    this.lastError,
  });
}

/// Scoped context provided to each plugin during [LunaPlugin.setup].
class LunaPluginContext {
  final String pluginId;
  final PluginManager _manager;
  final List<void Function()> _disposables = [];

  LunaPluginContext(this.pluginId, this._manager);

  EventBus get events => _manager.events;

  T getConfig<T>(String key, T fallback) => _manager.getPluginConfigValue<T>(pluginId, key, fallback);

  Future<void> setConfig(String key, dynamic value) => _manager.setPluginConfigValue(pluginId, key, value);

  void registerSlot(PluginSlotRegistration slot) {
    final normalized = PluginSlotRegistration(
      id: slot.id,
      pluginId: pluginId,
      slot: slot.slot,
      title: slot.title,
      icon: slot.icon,
      description: slot.description,
      order: slot.order,
      actionId: slot.actionId,
      payload: slot.payload,
    );
    _disposables.add(_manager._addSlot(normalized));
  }

  void registerMacro(String name, MacroResolver resolver) {
    _disposables.add(_manager._addMacro(pluginId, name, resolver));
  }

  void registerProviderPreset(ProviderPreset preset) {
    _disposables.add(_manager._addProviderPreset(pluginId, preset));
  }

  void registerTheme(ThemePack theme) {
    _disposables.add(_manager._addTheme(pluginId, theme));
  }

  void onBeforePromptBuild(BeforePromptBuildHook hook) {
    _disposables.add(_manager._addBeforePromptHook(pluginId, hook));
  }

  void onAfterPromptBuild(AfterPromptBuildHook hook) {
    _disposables.add(_manager._addAfterPromptHook(pluginId, hook));
  }

  void onBeforeSend(MessageTransformHook hook) {
    _disposables.add(_manager._addBeforeSendHook(pluginId, hook));
  }

  void onAfterReceive(MessageTransformHook hook) {
    _disposables.add(_manager._addAfterReceiveHook(pluginId, hook));
  }

  void onDisplayTransform(MessageTransformHook hook) {
    _disposables.add(_manager._addDisplayHook(pluginId, hook));
  }

  void disposeAll() {
    for (final fn in List<void Function()>.from(_disposables)) {
      try {
        fn();
      } catch (_) {}
    }
    _disposables.clear();
  }
}

/// Standard Otherlane Plugin interface.
abstract class LunaPlugin {
  String get id;
  String get name;
  String get version => '1.0.0';
  String get description;
  String get author => AppBrand.officialCreator;
  bool get isBuiltin => false;
  bool get defaultEnabled => true;
  Map<String, dynamic> get defaultSettings => const {};

  FutureOr<void> setup(LunaPluginContext ctx);
  FutureOr<void> teardown() {}
}

class _HookEntry<T> {
  final String pluginId;
  final T handler;
  _HookEntry(this.pluginId, this.handler);
}

/// Declarative runtime plugin wrapper created from a user-imported [ExternalPluginPackage] JSON.
class DeclarativeJsonPlugin extends LunaPlugin {
  final ExternalPluginPackage package;

  DeclarativeJsonPlugin(this.package);

  @override
  String get id => package.id;
  @override
  String get name => package.name;
  @override
  String get version => package.version;
  @override
  String get description => package.description.isNotEmpty ? package.description : 'JSON 声明式扩展插件';
  @override
  String get author => package.author;
  @override
  bool get isBuiltin => false;
  @override
  Map<String, dynamic> get defaultSettings => package.defaultSettings;

  @override
  void setup(LunaPluginContext ctx) {
    // 1. Prompt injections & regex rules
    if (package.promptInjections.isNotEmpty || package.regexScripts.isNotEmpty) {
      ctx.onBeforePromptBuild((buildCtx) {
        for (var i = 0; i < package.promptInjections.length; i++) {
          final inj = package.promptInjections[i];
          final content = (inj['content'] ?? '').toString();
          if (content.isNotEmpty) {
            buildCtx.extraInjections.add(PromptInjectionItem(
              role: (inj['role'] ?? 'system').toString(),
              content: content,
              position: (inj['position'] ?? 'before_history').toString(),
              identifier: 'ext_${package.id}_$i',
            ));
          }
        }
        if (package.regexScripts.isNotEmpty) {
          buildCtx.regexScripts.addAll(package.regexScripts);
        }
      });
    }

    // 2. Custom macros
    for (final entry in package.macros.entries) {
      ctx.registerMacro(entry.key, (_) => entry.value);
    }

    // 3. Toolbar quick-prompts
    for (var i = 0; i < package.quickPrompts.length; i++) {
      final qp = package.quickPrompts[i];
      ctx.registerSlot(PluginSlotRegistration(
        id: '${package.id}_qp_$i',
        pluginId: package.id,
        slot: PluginSlotName.chatToolbar,
        title: (qp['title'] ?? '快捷指令').toString(),
        icon: qp['icon']?.toString(),
        description: qp['description']?.toString(),
        actionId: 'quick_prompt',
        payload: {'prompt': (qp['prompt'] ?? '').toString()},
      ));
    }

    // 4. Custom provider presets
    for (final preset in package.providerPresets) {
      ctx.registerProviderPreset(preset);
    }

    // 5. Bundled ThemePacks
    for (final theme in package.themes) {
      ctx.registerTheme(theme);
    }
  }
}

/// Central PluginManager orchestrating lifecycle, persistent configs, hooks, slots,
/// macros, custom provider presets, and plugin-contributed themes.
class PluginManager {
  final EventBus events;
  final Future<void> Function(PluginConfigRecord record)? onPersistConfig;

  final Map<String, LunaPlugin> _plugins = {};
  final Map<String, LunaPluginContext> _contexts = {};
  final Map<String, bool> _enabled = {};
  final Map<String, Map<String, dynamic>> _settings = {};
  final Map<String, String> _lastErrors = {};

  final List<PluginSlotRegistration> _slots = [];
  final Map<String, _HookEntry<MacroResolver>> _macros = {};
  final List<_HookEntry<ProviderPreset>> _providerPresets = [];
  final List<_HookEntry<ThemePack>> _themes = [];
  final List<_HookEntry<BeforePromptBuildHook>> _beforePromptHooks = [];
  final List<_HookEntry<AfterPromptBuildHook>> _afterPromptHooks = [];
  final List<_HookEntry<MessageTransformHook>> _beforeSendHooks = [];
  final List<_HookEntry<MessageTransformHook>> _afterReceiveHooks = [];
  final List<_HookEntry<MessageTransformHook>> _displayHooks = [];

  PluginManager({
    EventBus? eventBus,
    this.onPersistConfig,
  }) : events = eventBus ?? EventBus();

  void hydrateConfigs(List<PluginConfigRecord> records) {
    for (final r in records) {
      _enabled[r.pluginId] = r.enabled;
      _settings[r.pluginId] = Map<String, dynamic>.from(r.settings);
    }
  }

  Future<void> register(LunaPlugin plugin) async {
    if (_plugins.containsKey(plugin.id)) {
      await unregister(plugin.id);
    }
    _plugins[plugin.id] = plugin;
    _settings.putIfAbsent(plugin.id, () => Map<String, dynamic>.from(plugin.defaultSettings));
    final shouldEnable = _enabled.putIfAbsent(plugin.id, () => plugin.defaultEnabled);
    if (shouldEnable) {
      await _activate(plugin);
    }
  }

  Future<void> unregister(String pluginId) async {
    await _deactivate(pluginId);
    _plugins.remove(pluginId);
    _lastErrors.remove(pluginId);
  }

  Future<void> registerExternalPackage(ExternalPluginPackage pkg) async {
    await register(DeclarativeJsonPlugin(pkg));
  }

  Future<void> setEnabled(String pluginId, bool enabled) async {
    final plugin = _plugins[pluginId];
    if (plugin == null) return;
    _enabled[pluginId] = enabled;
    if (enabled) {
      await _activate(plugin);
    } else {
      await _deactivate(pluginId);
    }
    await _persist(pluginId);
  }

  bool isEnabled(String pluginId) => _enabled[pluginId] == true;

  T getPluginConfigValue<T>(String pluginId, String key, T fallback) {
    final map = _settings[pluginId];
    if (map == null || !map.containsKey(key)) return fallback;
    final val = map[key];
    if (val is T) return val;
    return fallback;
  }

  Future<void> setPluginConfigValue(String pluginId, String key, dynamic value) async {
    final map = _settings.putIfAbsent(pluginId, () => <String, dynamic>{});
    map[key] = value;
    await _persist(pluginId);
  }

  Future<void> _persist(String pluginId) async {
    if (onPersistConfig == null) return;
    await onPersistConfig!(PluginConfigRecord(
      pluginId: pluginId,
      enabled: _enabled[pluginId] ?? true,
      settings: Map<String, dynamic>.from(_settings[pluginId] ?? const {}),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  Future<void> _activate(LunaPlugin plugin) async {
    await _deactivate(plugin.id);
    final ctx = LunaPluginContext(plugin.id, this);
    _contexts[plugin.id] = ctx;
    try {
      await plugin.setup(ctx);
      _lastErrors.remove(plugin.id);
    } catch (e) {
      _lastErrors[plugin.id] = e.toString();
      ctx.disposeAll();
      _contexts.remove(plugin.id);
    }
  }

  Future<void> _deactivate(String pluginId) async {
    final ctx = _contexts.remove(pluginId);
    ctx?.disposeAll();
    final plugin = _plugins[pluginId];
    if (plugin != null) {
      try {
        await plugin.teardown();
      } catch (e) {
        _lastErrors[pluginId] = e.toString();
      }
    }
  }

  // --- Queries for UI & Core ---

  List<PluginInfoSnapshot> listPlugins() {
    return _plugins.values
        .map((p) => PluginInfoSnapshot(
              id: p.id,
              name: p.name,
              version: p.version,
              description: p.description,
              author: p.author,
              isBuiltin: p.isBuiltin,
              enabled: _enabled[p.id] ?? p.defaultEnabled,
              settings: Map<String, dynamic>.from(_settings[p.id] ?? p.defaultSettings),
              lastError: _lastErrors[p.id],
            ))
        .toList();
  }

  List<PluginSlotRegistration> getSlots(PluginSlotName slot) {
    final list = _slots.where((s) => s.slot == slot).toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  List<ProviderPreset> get customProviderPresets => _providerPresets.map((e) => e.handler).toList();

  List<ThemePack> get pluginThemes => _themes.map((e) => e.handler).toList();

  Map<String, String> resolveCustomMacros(Map<String, dynamic> context) {
    final out = <String, String>{};
    for (final entry in _macros.entries) {
      try {
        out[entry.key] = entry.value.handler(context);
      } catch (e) {
        _lastErrors[entry.value.pluginId] = e.toString();
      }
    }
    return out;
  }

  // --- Pipeline Hook Runners ---

  Future<void> runBeforePromptBuild(BeforePromptBuildContext ctx) async {
    for (final entry in List<_HookEntry<BeforePromptBuildHook>>.from(_beforePromptHooks)) {
      try {
        await entry.handler(ctx);
      } catch (e) {
        _lastErrors[entry.pluginId] = e.toString();
      }
    }
  }

  Future<void> runAfterPromptBuild(AfterPromptBuildContext ctx) async {
    for (final entry in List<_HookEntry<AfterPromptBuildHook>>.from(_afterPromptHooks)) {
      try {
        await entry.handler(ctx);
      } catch (e) {
        _lastErrors[entry.pluginId] = e.toString();
      }
    }
  }

  Future<MessageHookPayload> runBeforeSend(MessageHookPayload payload) async {
    for (final entry in List<_HookEntry<MessageTransformHook>>.from(_beforeSendHooks)) {
      try {
        await entry.handler(payload);
      } catch (e) {
        _lastErrors[entry.pluginId] = e.toString();
      }
    }
    return payload;
  }

  Future<MessageHookPayload> runAfterReceive(MessageHookPayload payload) async {
    for (final entry in List<_HookEntry<MessageTransformHook>>.from(_afterReceiveHooks)) {
      try {
        await entry.handler(payload);
      } catch (e) {
        _lastErrors[entry.pluginId] = e.toString();
      }
    }
    return payload;
  }

  Future<MessageHookPayload> runDisplayTransform(MessageHookPayload payload) async {
    for (final entry in List<_HookEntry<MessageTransformHook>>.from(_displayHooks)) {
      try {
        await entry.handler(payload);
      } catch (e) {
        _lastErrors[entry.pluginId] = e.toString();
      }
    }
    return payload;
  }

  // --- Internal Registrars ---

  void Function() _addSlot(PluginSlotRegistration slot) {
    _slots.add(slot);
    return () => _slots.remove(slot);
  }

  void Function() _addMacro(String pluginId, String name, MacroResolver resolver) {
    _macros[name] = _HookEntry(pluginId, resolver);
    return () {
      if (_macros[name]?.pluginId == pluginId) {
        _macros.remove(name);
      }
    };
  }

  void Function() _addProviderPreset(String pluginId, ProviderPreset preset) {
    final entry = _HookEntry(pluginId, preset);
    _providerPresets.add(entry);
    return () => _providerPresets.remove(entry);
  }

  void Function() _addTheme(String pluginId, ThemePack theme) {
    final entry = _HookEntry(pluginId, theme);
    _themes.add(entry);
    return () => _themes.remove(entry);
  }

  void Function() _addBeforePromptHook(String pluginId, BeforePromptBuildHook hook) {
    final entry = _HookEntry(pluginId, hook);
    _beforePromptHooks.add(entry);
    return () => _beforePromptHooks.remove(entry);
  }

  void Function() _addAfterPromptHook(String pluginId, AfterPromptBuildHook hook) {
    final entry = _HookEntry(pluginId, hook);
    _afterPromptHooks.add(entry);
    return () => _afterPromptHooks.remove(entry);
  }

  void Function() _addBeforeSendHook(String pluginId, MessageTransformHook hook) {
    final entry = _HookEntry(pluginId, hook);
    _beforeSendHooks.add(entry);
    return () => _beforeSendHooks.remove(entry);
  }

  void Function() _addAfterReceiveHook(String pluginId, MessageTransformHook hook) {
    final entry = _HookEntry(pluginId, hook);
    _afterReceiveHooks.add(entry);
    return () => _afterReceiveHooks.remove(entry);
  }

  void Function() _addDisplayHook(String pluginId, MessageTransformHook hook) {
    final entry = _HookEntry(pluginId, hook);
    _displayHooks.add(entry);
    return () => _displayHooks.remove(entry);
  }
}
