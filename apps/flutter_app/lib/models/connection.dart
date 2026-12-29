/// Supported LLM provider protocol types.
enum ProviderType {
  openaiCompatible('openai-compatible'),
  anthropic('anthropic'),
  gemini('gemini');

  final String value;
  const ProviderType(this.value);

  static ProviderType fromRaw(Object? raw) {
    if (raw is ProviderType) return raw;
    final s = raw?.toString() ?? '';
    switch (s) {
      case 'anthropic':
        return ProviderType.anthropic;
      case 'gemini':
        return ProviderType.gemini;
      default:
        return ProviderType.openaiCompatible;
    }
  }
}

/// Optional BYOK image generation endpoint configuration.
class ImageGenConfig {
  final bool enabled;
  final String provider; // 'openai-compatible' | 'siliconflow'
  final String baseUrl;
  final String apiKey;
  final String model;
  final String defaultSize;

  const ImageGenConfig({
    this.enabled = false,
    this.provider = 'siliconflow',
    this.baseUrl = 'https://api.siliconflow.cn/v1',
    this.apiKey = '',
    this.model = 'black-forest-labs/FLUX.1-schnell',
    this.defaultSize = '768x1024',
  });

  factory ImageGenConfig.fromJson(Map<String, dynamic> json) {
    return ImageGenConfig(
      enabled: json['enabled'] == true,
      provider: (json['provider'] ?? 'siliconflow').toString(),
      baseUrl: (json['baseUrl'] ?? json['base_url'] ?? 'https://api.siliconflow.cn/v1').toString(),
      apiKey: (json['apiKey'] ?? json['api_key'] ?? '').toString(),
      model: (json['model'] ?? 'black-forest-labs/FLUX.1-schnell').toString(),
      defaultSize: (json['defaultSize'] ?? json['default_size'] ?? '768x1024').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'provider': provider,
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
        'defaultSize': defaultSize,
      };

  ImageGenConfig copyWith({
    bool? enabled,
    String? provider,
    String? baseUrl,
    String? apiKey,
    String? model,
    String? defaultSize,
  }) {
    return ImageGenConfig(
      enabled: enabled ?? this.enabled,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      defaultSize: defaultSize ?? this.defaultSize,
    );
  }
}

/// BYOK API Connection Profile (Chat + optional Image Generation).
class ConnectionProfile {
  final String id;
  final String name;
  final ProviderType provider;
  final String baseUrl;
  final String apiKey;
  final String model;
  final Map<String, String> customHeaders;
  final ImageGenConfig? imageGen;
  final String? presetKey;
  final bool isDefault;
  final int createdAt;
  final int updatedAt;

  const ConnectionProfile({
    required this.id,
    required this.name,
    required this.provider,
    required this.baseUrl,
    this.apiKey = '',
    required this.model,
    this.customHeaders = const {},
    this.imageGen,
    this.presetKey,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  factory ConnectionProfile.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rawHeaders = json['customHeaders'] ?? json['custom_headers'];
    final headers = <String, String>{};
    if (rawHeaders is Map) {
      rawHeaders.forEach((k, v) => headers[k.toString()] = v.toString());
    }
    final rawImg = json['imageGen'] ?? json['image_gen'];

    return ConnectionProfile(
      id: (json['id'] ?? 'prof_$now').toString(),
      name: (json['name'] ?? '未命名配置').toString(),
      provider: ProviderType.fromRaw(json['provider']),
      baseUrl: (json['baseUrl'] ?? json['base_url'] ?? '').toString(),
      apiKey: (json['apiKey'] ?? json['api_key'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      customHeaders: headers,
      imageGen: rawImg is Map ? ImageGenConfig.fromJson(Map<String, dynamic>.from(rawImg)) : null,
      presetKey: (json['presetKey'] ?? json['preset_key'])?.toString(),
      isDefault: json['isDefault'] == true || json['is_default'] == true,
      createdAt: (json['createdAt'] is num) ? (json['createdAt'] as num).toInt() : now,
      updatedAt: (json['updatedAt'] is num) ? (json['updatedAt'] as num).toInt() : now,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'provider': provider.value,
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
        if (customHeaders.isNotEmpty) 'customHeaders': customHeaders,
        if (imageGen != null) 'imageGen': imageGen!.toJson(),
        if (presetKey != null) 'presetKey': presetKey,
        'isDefault': isDefault,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  ConnectionProfile copyWith({
    String? id,
    String? name,
    ProviderType? provider,
    String? baseUrl,
    String? apiKey,
    String? model,
    Map<String, String>? customHeaders,
    ImageGenConfig? imageGen,
    String? presetKey,
    bool? isDefault,
    int? createdAt,
    int? updatedAt,
  }) {
    return ConnectionProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      customHeaders: customHeaders ?? this.customHeaders,
      imageGen: imageGen ?? this.imageGen,
      presetKey: presetKey ?? this.presetKey,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Built-in provider template for quick BYOK onboarding.
class ProviderPreset {
  final String key;
  final String name;
  final ProviderType provider;
  final String baseUrl;
  final String defaultModel;
  final List<String> suggestedModels;
  final bool supportsImageGen;
  final String? defaultImageModel;
  final String apiKeyPlaceholder;
  final String? docsUrl;

  const ProviderPreset({
    required this.key,
    required this.name,
    required this.provider,
    required this.baseUrl,
    required this.defaultModel,
    this.suggestedModels = const [],
    this.supportsImageGen = false,
    this.defaultImageModel,
    this.apiKeyPlaceholder = 'sk-...',
    this.docsUrl,
  });

  factory ProviderPreset.fromJson(Map<String, dynamic> json) {
    final rawSuggested = json['suggestedModels'] ?? json['suggested_models'];
    return ProviderPreset(
      key: (json['key'] ?? 'custom').toString(),
      name: (json['name'] ?? 'Custom Provider').toString(),
      provider: ProviderType.fromRaw(json['provider']),
      baseUrl: (json['baseUrl'] ?? json['base_url'] ?? '').toString(),
      defaultModel: (json['defaultModel'] ?? json['default_model'] ?? '').toString(),
      suggestedModels: rawSuggested is List ? rawSuggested.map((e) => e.toString()).toList() : const [],
      supportsImageGen: json['supportsImageGen'] == true || json['supports_image_gen'] == true,
      defaultImageModel: (json['defaultImageModel'] ?? json['default_image_model'])?.toString(),
      apiKeyPlaceholder: (json['apiKeyPlaceholder'] ?? 'sk-...').toString(),
      docsUrl: json['docsUrl']?.toString(),
    );
  }
}

const List<ProviderPreset> kProviderPresets = [
  ProviderPreset(
    key: 'deepseek',
    name: 'DeepSeek',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://api.deepseek.com/v1',
    defaultModel: 'deepseek-chat',
    suggestedModels: ['deepseek-chat', 'deepseek-reasoner'],
    apiKeyPlaceholder: 'sk-...',
    docsUrl: 'https://platform.deepseek.com/',
  ),
  ProviderPreset(
    key: 'openai',
    name: 'OpenAI',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://api.openai.com/v1',
    defaultModel: 'gpt-4o-mini',
    suggestedModels: ['gpt-4o', 'gpt-4o-mini', 'gpt-4.1', 'o3-mini'],
    supportsImageGen: true,
    defaultImageModel: 'gpt-image-1',
    apiKeyPlaceholder: 'sk-...',
    docsUrl: 'https://platform.openai.com/',
  ),
  ProviderPreset(
    key: 'anthropic',
    name: 'Anthropic Claude',
    provider: ProviderType.anthropic,
    baseUrl: 'https://api.anthropic.com',
    defaultModel: 'claude-3-7-sonnet-latest',
    suggestedModels: [
      'claude-sonnet-4-20250514',
      'claude-3-7-sonnet-latest',
      'claude-3-5-haiku-latest',
    ],
    apiKeyPlaceholder: 'sk-ant-...',
    docsUrl: 'https://console.anthropic.com/',
  ),
  ProviderPreset(
    key: 'gemini',
    name: 'Google Gemini',
    provider: ProviderType.gemini,
    baseUrl: 'https://generativelanguage.googleapis.com',
    defaultModel: 'gemini-2.5-flash',
    suggestedModels: ['gemini-2.5-pro', 'gemini-2.5-flash', 'gemini-2.0-flash'],
    apiKeyPlaceholder: 'AIza...',
    docsUrl: 'https://aistudio.google.com/',
  ),
  ProviderPreset(
    key: 'siliconflow',
    name: '硅基流动 (SiliconFlow)',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://api.siliconflow.cn/v1',
    defaultModel: 'deepseek-ai/DeepSeek-V3',
    suggestedModels: [
      'deepseek-ai/DeepSeek-V3',
      'deepseek-ai/DeepSeek-R1',
      'Qwen/Qwen2.5-72B-Instruct',
    ],
    supportsImageGen: true,
    defaultImageModel: 'black-forest-labs/FLUX.1-schnell',
    apiKeyPlaceholder: 'sk-...',
    docsUrl: 'https://cloud.siliconflow.cn/',
  ),
  ProviderPreset(
    key: 'doubao',
    name: '豆包 (Volcengine Ark)',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
    defaultModel: 'doubao-1-5-pro-32k-250115',
    suggestedModels: [
      'doubao-1-5-pro-32k-250115',
      'doubao-1-5-thinking-pro-250415',
      'deepseek-r1-250120',
    ],
    apiKeyPlaceholder: 'Ark API Key',
    docsUrl: 'https://console.volcengine.com/ark',
  ),
  ProviderPreset(
    key: 'minimax',
    name: 'MiniMax',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://api.minimax.chat/v1',
    defaultModel: 'MiniMax-Text-01',
    suggestedModels: ['MiniMax-Text-01', 'abab6.5s-chat'],
    apiKeyPlaceholder: 'eyJ...',
    docsUrl: 'https://platform.minimaxi.com/',
  ),
  ProviderPreset(
    key: 'custom-openai',
    name: '自定义 OpenAI 兼容',
    provider: ProviderType.openaiCompatible,
    baseUrl: 'https://your-proxy.example.com/v1',
    defaultModel: 'gpt-4o-mini',
    suggestedModels: [],
    supportsImageGen: true,
    apiKeyPlaceholder: 'sk-...',
  ),
];
