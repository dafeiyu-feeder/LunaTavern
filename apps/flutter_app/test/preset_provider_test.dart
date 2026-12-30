import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luna_tavern/core/contracts/modes.dart';
import 'package:luna_tavern/core/providers/llm_provider.dart';
import 'package:luna_tavern/core/providers/preset_capabilities.dart';
import 'package:luna_tavern/models/models.dart';

const List<ChatMessageInput> _messages = [
  ChatMessageInput(role: 'system', content: '系统'),
  ChatMessageInput(role: 'user', content: '你好'),
];

ConnectionProfile _profile(ProviderType provider, String model) {
  final baseUrl = switch (provider) {
    ProviderType.openaiCompatible => 'https://api.test/v1',
    ProviderType.anthropic => 'https://api.anthropic.test',
    ProviderType.gemini => 'https://gemini.test',
  };
  return ConnectionProfile(
    id: 'p',
    name: 'p',
    provider: provider,
    baseUrl: baseUrl,
    apiKey: 'sk-test',
    model: model,
    createdAt: 0,
    updatedAt: 0,
  );
}

ChatCompletionPreset _preset({
  double temperature = 0.85,
  double topP = 0.92,
  int? topK,
  int maxTokens = 1024,
  double frequencyPenalty = 0,
  double presencePenalty = 0,
  double? repetitionPenalty,
  bool stream = true,
}) {
  return ChatCompletionPreset(
    id: 'p',
    name: 'p',
    temperature: temperature,
    topP: topP,
    topK: topK,
    maxTokens: maxTokens,
    maxContext: 16384,
    frequencyPenalty: frequencyPenalty,
    presencePenalty: presencePenalty,
    repetitionPenalty: repetitionPenalty,
    stream: stream,
    prompts: const [],
    promptOrder: const [],
    createdAt: 0,
    updatedAt: 0,
  );
}

http.Response _json(Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  200,
  headers: const {'content-type': 'application/json; charset=utf-8'},
);

http.Response _sse(String body) => http.Response.bytes(
  utf8.encode(body),
  200,
  headers: const {'content-type': 'text/event-stream; charset=utf-8'},
);

http.Response _anthropicText(String text) => _json({
  'content': [
    {'type': 'text', 'text': text},
  ],
});

class _Capture {
  Uri? url;
  Map<String, dynamic>? body;
}

(LlmProvider, _Capture) _provider(http.Response Function() reply) {
  final capture = _Capture();
  final client = MockClient((request) async {
    capture.url = request.url;
    capture.body = jsonDecode(request.body) as Map<String, dynamic>;
    return reply();
  });
  return (LlmProvider(clientFactory: () => client), capture);
}

Future<List<StreamChunk>> _chat(
  LlmProvider provider,
  ConnectionProfile profile,
  ChatCompletionPreset preset,
) {
  return provider
      .streamChat(profile: profile, messages: _messages, preset: preset)
      .toList();
}

void main() {
  test(
    'OpenAI-compatible sends supported fields and parses non-stream JSON',
    () async {
      final (provider, capture) = _provider(
        () => _json({
          'choices': [
            {
              'message': {'content': '你好', 'reasoning_content': '思考'},
            },
          ],
        }),
      );

      final chunks = await _chat(
        provider,
        _profile(ProviderType.openaiCompatible, 'test-model'),
        _preset(
          temperature: 1.2,
          topP: 0.9,
          topK: 40,
          maxTokens: 512,
          frequencyPenalty: 0.3,
          presencePenalty: 0.4,
          repetitionPenalty: 1.1,
          stream: false,
        ),
      );

      final body = capture.body!;
      expect(capture.url.toString(), 'https://api.test/v1/chat/completions');
      expect(body, containsPair('stream', false));
      expect(body, containsPair('temperature', 1.2));
      expect(body, containsPair('top_p', 0.9));
      expect(body, containsPair('max_tokens', 512));
      expect(body, containsPair('frequency_penalty', 0.3));
      expect(body, containsPair('presence_penalty', 0.4));
      expect(
        body.keys,
        isNot(
          anyOf(
            contains('top_k'),
            contains('repetition_penalty'),
            contains('max_context'),
          ),
        ),
      );
      expect(chunks.map((c) => c.contentDelta).join(), '你好');
      expect(chunks.map((c) => c.reasoningDelta).join(), '思考');
    },
  );

  test('OpenAI-compatible omits out-of-range values', () async {
    final (provider, capture) = _provider(
      () => _json({
        'choices': [
          {
            'message': {'content': 'ok'},
          },
        ],
      }),
    );

    await _chat(
      provider,
      _profile(ProviderType.openaiCompatible, 'test-model'),
      _preset(
        temperature: 2.5,
        topP: 1.5,
        maxTokens: 0,
        frequencyPenalty: 3,
        presencePenalty: -2.5,
        stream: false,
      ),
    );

    expect(
      capture.body!.keys,
      isNot(
        anyOf(
          contains('temperature'),
          contains('top_p'),
          contains('max_tokens'),
          contains('frequency_penalty'),
          contains('presence_penalty'),
        ),
      ),
    );
  });

  test('OpenAI-compatible parses streaming SSE', () async {
    final (provider, _) = _provider(
      () => _sse(
        'data: {"choices":[{"delta":{"content":"你"}}]}\n\n'
        'data: {"choices":[{"delta":{"reasoning_content":"想"}}]}\n\n'
        'data: [DONE]\n\n',
      ),
    );

    final chunks = await _chat(
      provider,
      _profile(ProviderType.openaiCompatible, 'test-model'),
      _preset(),
    );
    expect(chunks.map((c) => c.contentDelta).join(), '你');
    expect(chunks.map((c) => c.reasoningDelta).join(), '想');
  });

  test(
    'Anthropic older model sends top_p instead of temperature when top_p < 1',
    () async {
      final (provider, capture) = _provider(
        () => _json({
          'content': [
            {'type': 'thinking', 'thinking': '推理'},
            {'type': 'text', 'text': '回答'},
          ],
        }),
      );

      final chunks = await _chat(
        provider,
        _profile(ProviderType.anthropic, 'claude-3-7-sonnet-latest'),
        _preset(
          temperature: 0.7,
          topP: 0.8,
          topK: 30,
          maxTokens: 600,
          frequencyPenalty: 0.5,
          presencePenalty: 0.5,
          repetitionPenalty: 1.2,
          stream: false,
        ),
      );

      final body = capture.body!;
      expect(capture.url.toString(), 'https://api.anthropic.test/v1/messages');
      expect(body, containsPair('max_tokens', 600));
      expect(body, containsPair('top_p', 0.8));
      expect(body, containsPair('top_k', 30));
      expect(body, containsPair('stream', false));
      expect(
        body.keys,
        isNot(
          anyOf(
            contains('temperature'),
            contains('frequency_penalty'),
            contains('presence_penalty'),
            contains('repetition_penalty'),
            contains('max_context'),
          ),
        ),
      );
      expect(chunks.map((c) => c.contentDelta).join(), '回答');
      expect(chunks.map((c) => c.reasoningDelta).join(), '推理');
    },
  );

  test(
    'Anthropic older model sends temperature instead of top_p when top_p >= 1',
    () async {
      final (provider, capture) = _provider(() => _anthropicText('ok'));

      await _chat(
        provider,
        _profile(ProviderType.anthropic, 'claude-sonnet-4-20250514'),
        _preset(temperature: 0.6, topP: 1.0, stream: false),
      );

      expect(capture.body, containsPair('temperature', 0.6));
      expect(capture.body!.keys, isNot(contains('top_p')));
    },
  );

  test('Anthropic Claude 4.7+ omits all sampling parameters', () async {
    for (final model in [
      'claude-opus-4-7',
      'claude-opus-4-8',
      'claude-sonnet-5',
      'claude-fable-5-1',
    ]) {
      final (provider, capture) = _provider(() => _anthropicText('ok'));

      await _chat(
        provider,
        _profile(ProviderType.anthropic, model),
        _preset(
          temperature: 0.7,
          topP: 0.8,
          topK: 30,
          maxTokens: 500,
          stream: false,
        ),
      );

      final body = capture.body!;
      expect(body, containsPair('max_tokens', 500), reason: model);
      expect(body, containsPair('stream', false), reason: model);
      expect(
        body.keys,
        isNot(
          anyOf(contains('temperature'), contains('top_p'), contains('top_k')),
        ),
        reason: model,
      );
    }
  });

  test('Anthropic unknown model omits sampling parameters', () async {
    final (provider, capture) = _provider(() => _anthropicText('ok'));

    await _chat(
      provider,
      _profile(ProviderType.anthropic, 'my-proxy-model'),
      _preset(
        temperature: 0.7,
        topP: 0.8,
        topK: 30,
        maxTokens: 500,
        stream: false,
      ),
    );

    expect(capture.body, containsPair('max_tokens', 500));
    expect(
      capture.body!.keys,
      isNot(
        anyOf(contains('temperature'), contains('top_p'), contains('top_k')),
      ),
    );
  });

  test('Anthropic parses streaming SSE deltas', () async {
    final (provider, _) = _provider(
      () => _sse(
        'data: {"type":"content_block_delta","delta":{"type":"thinking_delta","thinking":"想"}}\n\n'
        'data: {"type":"content_block_delta","delta":{"type":"text_delta","text":"说"}}\n\n'
        'data: {"type":"message_stop"}\n\n',
      ),
    );

    final chunks = await _chat(
      provider,
      _profile(ProviderType.anthropic, 'claude-3-7-sonnet-latest'),
      _preset(temperature: 0.6, topK: 20),
    );
    expect(chunks.map((c) => c.reasoningDelta).join(), '想');
    expect(chunks.map((c) => c.contentDelta).join(), '说');
  });

  test('Anthropic rejects non-positive max_tokens without sending', () async {
    var requests = 0;
    final provider = LlmProvider(
      clientFactory: () => MockClient((request) async {
        requests++;
        return _anthropicText('ok');
      }),
    );

    final chunks = await _chat(
      provider,
      _profile(ProviderType.anthropic, 'claude-3-7-sonnet-latest'),
      _preset(maxTokens: 0, stream: false),
    );
    expect(requests, 0);
    expect(chunks.first.error, isNotNull);
  });

  test('Gemini maps generationConfig and parses non-stream JSON', () async {
    final (provider, capture) = _provider(
      () => _json({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '思考', 'thought': true},
                {'text': '正文'},
              ],
            },
          },
        ],
      }),
    );

    final chunks = await _chat(
      provider,
      _profile(ProviderType.gemini, 'gemini-2.0-flash'),
      _preset(
        temperature: 1.1,
        topP: 0.85,
        topK: 25,
        maxTokens: 700,
        frequencyPenalty: 0.2,
        presencePenalty: 0.3,
        repetitionPenalty: 1.05,
        stream: false,
      ),
    );

    expect(
      capture.url!.path,
      '/v1beta/models/gemini-2.0-flash:generateContent',
    );
    expect(capture.url!.queryParameters, containsPair('key', 'sk-test'));
    expect(capture.url!.queryParameters.containsKey('alt'), isFalse);
    final config = capture.body!['generationConfig'] as Map<String, dynamic>;
    expect(config, containsPair('temperature', 1.1));
    expect(config, containsPair('topP', 0.85));
    expect(config, containsPair('topK', 25));
    expect(config, containsPair('maxOutputTokens', 700));
    expect(config, containsPair('frequencyPenalty', 0.2));
    expect(config, containsPair('presencePenalty', 0.3));
    expect(config.keys, isNot(contains('repetitionPenalty')));
    expect(chunks.map((c) => c.reasoningDelta).join(), '思考');
    expect(chunks.map((c) => c.contentDelta).join(), '正文');
  });

  test('Gemini streams through streamGenerateContent with alt=sse', () async {
    final (provider, capture) = _provider(
      () => _sse(
        'data: {"candidates":[{"content":{"parts":[{"text":"你"}]}}]}\n\n'
        'data: {"candidates":[{"content":{"parts":[{"text":"好"}]}}]}\n\n',
      ),
    );

    final chunks = await _chat(
      provider,
      _profile(ProviderType.gemini, 'gemini-2.0-flash'),
      _preset(temperature: 0.5, topP: 0.9, topK: 10, maxTokens: 300),
    );

    expect(
      capture.url!.path,
      '/v1beta/models/gemini-2.0-flash:streamGenerateContent',
    );
    expect(capture.url!.queryParameters, containsPair('alt', 'sse'));
    expect(capture.body!['generationConfig'], containsPair('topK', 10));
    expect(chunks.map((c) => c.contentDelta).join(), '你好');
  });

  test('Anthropic capabilities match request rules by model and preset', () {
    final topPModel = presetCapabilitiesForProfile(
      _profile(ProviderType.anthropic, 'claude-3-7-sonnet-latest'),
      preset: _preset(topP: 0.9),
    );
    expect(topPModel.sends(PresetParameter.topP), isTrue);
    expect(topPModel.sends(PresetParameter.temperature), isFalse);
    expect(topPModel.sends(PresetParameter.topK), isTrue);

    final tempModel = presetCapabilitiesForProfile(
      _profile(ProviderType.anthropic, 'claude-sonnet-4-6'),
      preset: _preset(topP: 1.0),
    );
    expect(tempModel.sends(PresetParameter.temperature), isTrue);
    expect(tempModel.sends(PresetParameter.topP), isFalse);

    final restricted = presetCapabilitiesForProfile(
      _profile(ProviderType.anthropic, 'claude-opus-4-7'),
      preset: _preset(topP: 0.9, topK: 20),
    );
    expect(restricted.supports(PresetParameter.temperature), isFalse);
    expect(restricted.supports(PresetParameter.topP), isFalse);
    expect(restricted.supports(PresetParameter.topK), isFalse);

    final unknown = presetCapabilitiesForProfile(
      _profile(ProviderType.anthropic, 'my-proxy-model'),
      preset: _preset(topP: 0.9, topK: 20),
    );
    expect(unknown.supports(PresetParameter.temperature), isFalse);
    expect(unknown.supports(PresetParameter.topP), isFalse);
    expect(unknown.supports(PresetParameter.topK), isFalse);
  });
}
