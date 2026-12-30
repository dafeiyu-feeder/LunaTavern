import '../../models/models.dart';

/// Sampling fields of a [ChatCompletionPreset] that can be mapped per provider.
enum PresetParameter {
  temperature('temperature', 'Temperature 温度'),
  topP('top_p', 'Top P 核采样'),
  topK('top_k', 'Top K'),
  maxTokens('max_tokens', 'Max Tokens 最大输出'),
  maxContext('max_context', 'Max Context 上下文窗口'),
  frequencyPenalty('frequency_penalty', 'Frequency Penalty 频率惩罚'),
  presencePenalty('presence_penalty', 'Presence Penalty 存在惩罚'),
  repetitionPenalty('repetition_penalty', 'Repetition Penalty 重复惩罚'),
  stream('stream', '流式输出');

  final String key;
  final String label;

  const PresetParameter(this.key, this.label);
}

/// Describes how one provider handles a [PresetParameter].
class PresetParameterSpec {
  /// Sent in the provider request body.
  final bool sent;

  /// Used locally by prompt assembly instead of being sent.
  final bool localOnly;

  final num? min;
  final num? max;

  /// Reason shown in the UI when the field is kept in the preset but not sent.
  final String? unsupportedHint;

  const PresetParameterSpec({
    this.sent = false,
    this.localOnly = false,
    this.min,
    this.max,
    this.unsupportedHint,
  });

  bool get supported => sent || localOnly;

  bool accepts(num value) {
    if (!value.isFinite) return false;
    if (min != null && value < min!) return false;
    if (max != null && value > max!) return false;
    return true;
  }
}

/// Provider-specific preset parameter support shared by request builders and UI.
class ProviderPresetCapabilities {
  final ProviderType? provider;
  final Map<PresetParameter, PresetParameterSpec> _specs;

  const ProviderPresetCapabilities._(this.provider, this._specs);

  PresetParameterSpec spec(PresetParameter parameter) =>
      _specs[parameter] ?? const PresetParameterSpec();

  bool supports(PresetParameter parameter) => spec(parameter).supported;

  bool sends(PresetParameter parameter) => spec(parameter).sent;

  Iterable<PresetParameter> get unsupportedParameters =>
      PresetParameter.values.where((parameter) => !supports(parameter));
}

const PresetParameterSpec _localContextSpec = PresetParameterSpec(
  localOnly: true,
  min: 1,
);

const PresetParameterSpec _streamSpec = PresetParameterSpec(sent: true);

const PresetParameterSpec _unsupportedOptionalSpec = PresetParameterSpec();

const PresetParameterSpec _supportedOptionalSpec = PresetParameterSpec(
  sent: true,
  min: 1,
);

const ProviderPresetCapabilities _openAiCompatibleCapabilities =
    ProviderPresetCapabilities._(ProviderType.openaiCompatible, {
      PresetParameter.temperature: PresetParameterSpec(
        sent: true,
        min: 0,
        max: 2,
      ),
      PresetParameter.topP: PresetParameterSpec(sent: true, min: 0, max: 1),
      PresetParameter.topK: _unsupportedOptionalSpec,
      PresetParameter.maxTokens: PresetParameterSpec(sent: true, min: 1),
      PresetParameter.maxContext: _localContextSpec,
      PresetParameter.frequencyPenalty: PresetParameterSpec(
        sent: true,
        min: -2,
        max: 2,
      ),
      PresetParameter.presencePenalty: PresetParameterSpec(
        sent: true,
        min: -2,
        max: 2,
      ),
      PresetParameter.repetitionPenalty: _unsupportedOptionalSpec,
      PresetParameter.stream: _streamSpec,
    });

const PresetParameterSpec _anthropicTemperatureSpec = PresetParameterSpec(
  sent: true,
  min: 0,
  max: 1,
);

const PresetParameterSpec _anthropicTopPSpec = PresetParameterSpec(
  sent: true,
  min: 0,
  max: 1,
);

const String _claudeDefaultsOnlyHint = '该模型仅接受默认采样，不发送此参数';
const String _claudeUnknownHint = '未识别的模型，不发送采样参数';

/// Sampling support of a Claude model under the 2023-06-01 Messages API.
enum _AnthropicSamplingPolicy {
  /// Accepts one of temperature/top_p plus top_k.
  configurable,

  /// Claude 4.7 and later accept only default sampling values.
  defaultsOnly,

  /// Unrecognized model name: omit sampling to avoid rejection.
  unknown,
}

// Matches names such as claude-3-7-sonnet-latest, claude-sonnet-4-20250514,
// claude-opus-4-7 and provider-prefixed variants.
final RegExp _claudeVersionPattern = RegExp(
  r'claude(?:[.-](?:opus|sonnet|haiku|fable|mythos))?[.-](\d+)(?:[.-](\d+))?',
);

_AnthropicSamplingPolicy _anthropicSamplingPolicy(String? model) {
  final raw = (model ?? '').trim().toLowerCase();
  final match = _claudeVersionPattern.firstMatch(raw);
  if (match == null) return _AnthropicSamplingPolicy.unknown;

  final major = int.tryParse(match.group(1) ?? '');
  if (major == null) return _AnthropicSamplingPolicy.unknown;

  var minor = int.tryParse(match.group(2) ?? '') ?? 0;
  // Date suffixes such as claude-sonnet-4-20250514 are not minor versions.
  if (minor >= 100) minor = 0;

  if (major > 4 || (major == 4 && minor >= 7)) {
    return _AnthropicSamplingPolicy.defaultsOnly;
  }
  return _AnthropicSamplingPolicy.configurable;
}

ProviderPresetCapabilities _anthropicCapabilitiesFor(
  String? model,
  ChatCompletionPreset? preset,
) {
  final specs = <PresetParameter, PresetParameterSpec>{
    PresetParameter.maxTokens: const PresetParameterSpec(sent: true, min: 1),
    PresetParameter.maxContext: _localContextSpec,
    PresetParameter.frequencyPenalty: const PresetParameterSpec(),
    PresetParameter.presencePenalty: const PresetParameterSpec(),
    PresetParameter.repetitionPenalty: _unsupportedOptionalSpec,
    PresetParameter.stream: _streamSpec,
  };

  switch (_anthropicSamplingPolicy(model)) {
    case _AnthropicSamplingPolicy.configurable:
      specs[PresetParameter.topK] = _supportedOptionalSpec;
      // The 2023-06-01 Messages API takes temperature or top_p, not both.
      final useTopP =
          preset != null &&
          preset.topP < 1 &&
          _anthropicTopPSpec.accepts(preset.topP);
      if (useTopP) {
        specs[PresetParameter.topP] = _anthropicTopPSpec;
        specs[PresetParameter.temperature] = const PresetParameterSpec(
          unsupportedHint: '已选择 Top P，Temperature 不发送',
        );
      } else {
        specs[PresetParameter.temperature] = _anthropicTemperatureSpec;
        specs[PresetParameter.topP] = const PresetParameterSpec(
          unsupportedHint: '已选择 Temperature，Top P 不发送',
        );
      }
      break;
    case _AnthropicSamplingPolicy.defaultsOnly:
      specs[PresetParameter.temperature] = const PresetParameterSpec(
        unsupportedHint: _claudeDefaultsOnlyHint,
      );
      specs[PresetParameter.topP] = const PresetParameterSpec(
        unsupportedHint: _claudeDefaultsOnlyHint,
      );
      specs[PresetParameter.topK] = const PresetParameterSpec(
        unsupportedHint: _claudeDefaultsOnlyHint,
      );
      break;
    case _AnthropicSamplingPolicy.unknown:
      specs[PresetParameter.temperature] = const PresetParameterSpec(
        unsupportedHint: _claudeUnknownHint,
      );
      specs[PresetParameter.topP] = const PresetParameterSpec(
        unsupportedHint: _claudeUnknownHint,
      );
      specs[PresetParameter.topK] = const PresetParameterSpec(
        unsupportedHint: _claudeUnknownHint,
      );
      break;
  }

  return ProviderPresetCapabilities._(ProviderType.anthropic, specs);
}

const ProviderPresetCapabilities _geminiCapabilities =
    ProviderPresetCapabilities._(ProviderType.gemini, {
      PresetParameter.temperature: PresetParameterSpec(
        sent: true,
        min: 0,
        max: 2,
      ),
      PresetParameter.topP: PresetParameterSpec(sent: true, min: 0, max: 1),
      PresetParameter.topK: _supportedOptionalSpec,
      PresetParameter.maxTokens: PresetParameterSpec(sent: true, min: 1),
      PresetParameter.maxContext: _localContextSpec,
      PresetParameter.frequencyPenalty: PresetParameterSpec(
        sent: true,
        min: -2,
        max: 2,
      ),
      PresetParameter.presencePenalty: PresetParameterSpec(
        sent: true,
        min: -2,
        max: 2,
      ),
      PresetParameter.repetitionPenalty: _unsupportedOptionalSpec,
      PresetParameter.stream: _streamSpec,
    });

const ProviderPresetCapabilities _unknownCapabilities =
    ProviderPresetCapabilities._(null, {
      PresetParameter.maxContext: _localContextSpec,
    });

ProviderPresetCapabilities presetCapabilitiesFor(
  ProviderType? provider, {
  String? model,
  ChatCompletionPreset? preset,
}) {
  switch (provider) {
    case ProviderType.openaiCompatible:
      return _openAiCompatibleCapabilities;
    case ProviderType.anthropic:
      return _anthropicCapabilitiesFor(model, preset);
    case ProviderType.gemini:
      return _geminiCapabilities;
    case null:
      return _unknownCapabilities;
  }
}

ProviderPresetCapabilities presetCapabilitiesForProfile(
  ConnectionProfile? profile, {
  ChatCompletionPreset? preset,
}) => presetCapabilitiesFor(
  profile?.provider,
  model: profile?.model,
  preset: preset,
);

const double _defaultTemperature = 0.85;
const double _defaultTopP = 0.92;
const int _defaultMaxTokens = 1024;

bool presetStreamEnabled(ChatCompletionPreset? preset) =>
    preset?.stream ?? true;

/// OpenAI-compatible sampling fields. Unsupported or invalid values are omitted.
Map<String, dynamic> openAiCompatiblePresetFields(
  ChatCompletionPreset? preset,
) {
  final caps = _openAiCompatibleCapabilities;
  final fields = <String, dynamic>{'stream': presetStreamEnabled(preset)};

  final temperature = preset?.temperature ?? _defaultTemperature;
  if (caps.spec(PresetParameter.temperature).accepts(temperature)) {
    fields['temperature'] = temperature;
  }

  final topP = preset?.topP ?? _defaultTopP;
  if (caps.spec(PresetParameter.topP).accepts(topP)) {
    fields['top_p'] = topP;
  }

  final maxTokens = preset?.maxTokens ?? _defaultMaxTokens;
  if (caps.spec(PresetParameter.maxTokens).accepts(maxTokens)) {
    fields['max_tokens'] = maxTokens;
  }

  if (preset != null) {
    final frequency = preset.frequencyPenalty;
    if (frequency != 0 &&
        caps.spec(PresetParameter.frequencyPenalty).accepts(frequency)) {
      fields['frequency_penalty'] = frequency;
    }
    final presence = preset.presencePenalty;
    if (presence != 0 &&
        caps.spec(PresetParameter.presencePenalty).accepts(presence)) {
      fields['presence_penalty'] = presence;
    }
  }

  return fields;
}

/// Anthropic Messages fields. Penalties are not part of the native API.
Map<String, dynamic> anthropicPresetFields(
  ChatCompletionPreset? preset, {
  String? model,
}) {
  final caps = presetCapabilitiesFor(
    ProviderType.anthropic,
    model: model,
    preset: preset,
  );
  final fields = <String, dynamic>{'stream': presetStreamEnabled(preset)};

  if (preset == null) {
    fields['max_tokens'] = _defaultMaxTokens;
    if (caps.sends(PresetParameter.temperature) &&
        caps.spec(PresetParameter.temperature).accepts(_defaultTemperature)) {
      fields['temperature'] = _defaultTemperature;
    }
    if (caps.sends(PresetParameter.topP) &&
        caps.spec(PresetParameter.topP).accepts(_defaultTopP)) {
      fields['top_p'] = _defaultTopP;
    }
    return fields;
  }

  if (caps.sends(PresetParameter.maxTokens) &&
      caps.spec(PresetParameter.maxTokens).accepts(preset.maxTokens)) {
    fields['max_tokens'] = preset.maxTokens;
  }
  if (caps.sends(PresetParameter.temperature) &&
      caps.spec(PresetParameter.temperature).accepts(preset.temperature)) {
    fields['temperature'] = preset.temperature;
  }
  if (caps.sends(PresetParameter.topP) &&
      caps.spec(PresetParameter.topP).accepts(preset.topP)) {
    fields['top_p'] = preset.topP;
  }
  final topK = preset.topK;
  if (caps.sends(PresetParameter.topK) &&
      topK != null &&
      caps.spec(PresetParameter.topK).accepts(topK)) {
    fields['top_k'] = topK;
  }

  return fields;
}

/// Gemini `generationConfig` sampling fields. Unsupported values are omitted.
Map<String, dynamic> geminiGenerationConfig(ChatCompletionPreset? preset) {
  final caps = _geminiCapabilities;
  final config = <String, dynamic>{};

  final temperature = preset?.temperature ?? _defaultTemperature;
  if (caps.spec(PresetParameter.temperature).accepts(temperature)) {
    config['temperature'] = temperature;
  }

  final topP = preset?.topP ?? _defaultTopP;
  if (caps.spec(PresetParameter.topP).accepts(topP)) {
    config['topP'] = topP;
  }

  final topK = preset?.topK;
  if (topK != null && caps.spec(PresetParameter.topK).accepts(topK)) {
    config['topK'] = topK;
  }

  final maxTokens = preset?.maxTokens ?? _defaultMaxTokens;
  if (caps.spec(PresetParameter.maxTokens).accepts(maxTokens)) {
    config['maxOutputTokens'] = maxTokens;
  }

  if (preset != null) {
    final frequency = preset.frequencyPenalty;
    if (frequency != 0 &&
        caps.spec(PresetParameter.frequencyPenalty).accepts(frequency)) {
      config['frequencyPenalty'] = frequency;
    }
    final presence = preset.presencePenalty;
    if (presence != 0 &&
        caps.spec(PresetParameter.presencePenalty).accepts(presence)) {
      config['presencePenalty'] = presence;
    }
  }

  return config;
}
