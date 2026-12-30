import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../models/models.dart';
import '../contracts/modes.dart';
import 'preset_capabilities.dart';

/// Native Dart HTTP/SSE LLM & Image Generation Provider (100% CORS-free on Android).
class LlmProvider implements GenerationProvider {
  final http.Client Function() _clientFactory;

  LlmProvider({http.Client Function()? clientFactory})
      : _clientFactory = clientFactory ?? http.Client.new;

  String _trimSlash(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

  @override
  Stream<StreamChunk> streamChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    if (profile.apiKey.trim().isEmpty && profile.provider != ProviderType.openaiCompatible) {
      yield const StreamChunk(error: '请先在设置中填写 API Key', done: true);
      return;
    }

    switch (profile.provider) {
      case ProviderType.openaiCompatible:
        yield* _streamOpenAiCompatible(
          profile: profile,
          messages: messages,
          preset: preset,
          cancelToken: cancelToken,
        );
        break;
      case ProviderType.anthropic:
        yield* _streamAnthropic(
          profile: profile,
          messages: messages,
          preset: preset,
          cancelToken: cancelToken,
        );
        break;
      case ProviderType.gemini:
        yield* _streamGemini(
          profile: profile,
          messages: messages,
          preset: preset,
          cancelToken: cancelToken,
        );
        break;
    }
  }

  @override
  Future<String> completeChat({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async {
    final buf = StringBuffer();
    String? errorMsg;
    await for (final chunk in streamChat(
      profile: profile,
      messages: messages,
      preset: preset,
      cancelToken: cancelToken,
    )) {
      if (chunk.error != null) {
        errorMsg = chunk.error;
        break;
      }
      if (chunk.contentDelta.isNotEmpty) {
        buf.write(chunk.contentDelta);
      }
    }
    if (errorMsg != null && buf.isEmpty) {
      throw Exception(errorMsg);
    }
    return buf.toString();
  }

  // =========================================================================
  // 1. OpenAI-Compatible (DeepSeek, OpenAI, SiliconFlow, Doubao, MiniMax, Custom)
  // =========================================================================

  Stream<StreamChunk> _streamOpenAiCompatible({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    final client = _clientFactory();
    cancelToken?.onCancel(client.close);

    try {
      final base = _trimSlash(profile.baseUrl);
      final endpoint = base.endsWith('/chat/completions') ? base : '$base/chat/completions';
      final uri = Uri.parse(endpoint);

      final stream = presetStreamEnabled(preset);
      final body = <String, dynamic>{
        'model': profile.model,
        'messages': messages.map((m) => m.toJson()).toList(),
        ...openAiCompatiblePresetFields(preset),
      };

      final request = http.Request('POST', uri);
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': stream ? 'text/event-stream, application/json' : 'application/json',
        if (profile.apiKey.trim().isNotEmpty) 'Authorization': 'Bearer ${profile.apiKey.trim()}',
        ...profile.customHeaders,
      });
      request.body = jsonEncode(body);

      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errBody = await response.stream.bytesToString();
        yield StreamChunk(
          error: 'API 请求失败 (${response.statusCode}): ${_extractErrorMessage(errBody)}',
          done: true,
        );
        return;
      }

      final contentType = (response.headers['content-type'] ?? '').toLowerCase();
      if (!contentType.contains('text/event-stream')) {
        final raw = await response.stream.bytesToString();
        if (raw.trimLeft().startsWith('data:')) {
          for (final rawLine in raw.split('\n')) {
            final line = rawLine.trim();
            if (!line.startsWith('data:')) continue;
            final data = line.substring(5).trim();
            if (data.isEmpty) continue;
            if (data == '[DONE]') break;
            try {
              final decodedLine = jsonDecode(data);
              if (decodedLine is Map) {
                if (decodedLine['error'] != null) {
                  yield StreamChunk(error: _extractErrorMessage(data), done: true);
                  return;
                }
                final chunk = _openAiChunkFromJson(decodedLine);
                if (chunk != null) yield chunk;
              }
            } catch (_) {}
          }
          yield const StreamChunk(done: true);
          return;
        }
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            if (decoded['error'] != null) {
              yield StreamChunk(error: _extractErrorMessage(raw), done: true);
              return;
            }
            final chunk = _openAiChunkFromJson(decoded);
            if (chunk != null) yield chunk;
          }
        } catch (_) {
          // Ignore malformed non-SSE payloads and finish cleanly.
        }
        yield const StreamChunk(done: true);
        return;
      }

      await for (final dataLine in _parseSseDataLines(response.stream, cancelToken)) {
        if (cancelToken?.isCancelled == true) break;
        if (dataLine == '[DONE]') {
          yield const StreamChunk(done: true);
          return;
        }
        try {
          final json = jsonDecode(dataLine);
          if (json is! Map) continue;
          if (json['error'] != null) {
            yield StreamChunk(error: _extractErrorMessage(dataLine), done: true);
            return;
          }
          final chunk = _openAiChunkFromJson(json);
          if (chunk != null) yield chunk;
        } catch (_) {
          // Skip keepalive or malformed partial chunks cleanly.
        }
      }

      yield const StreamChunk(done: true);
    } catch (e) {
      if (cancelToken?.isCancelled == true) {
        yield const StreamChunk(done: true);
      } else {
        yield StreamChunk(error: '连接异常: $e', done: true);
      }
    } finally {
      client.close();
    }
  }

  // =========================================================================
  // 2. Anthropic Claude Native (/v1/messages)
  // =========================================================================

  Stream<StreamChunk> _streamAnthropic({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    final client = _clientFactory();
    cancelToken?.onCancel(client.close);

    try {
      final base = _trimSlash(profile.baseUrl);
      final endpoint = base.endsWith('/v1/messages')
          ? base
          : (base.endsWith('/v1') ? '$base/messages' : '$base/v1/messages');
      final uri = Uri.parse(endpoint);

      final systemParts = <String>[];
      final convo = <Map<String, String>>[];
      for (final m in messages) {
        if (m.role == 'system') {
          if (m.content.trim().isNotEmpty) systemParts.add(m.content.trim());
        } else {
          final role = m.role == 'assistant' ? 'assistant' : 'user';
          if (convo.isNotEmpty && convo.last['role'] == role) {
            convo.last['content'] = '${convo.last['content']}\n\n${m.content}';
          } else {
            convo.add({'role': role, 'content': m.content});
          }
        }
      }
      if (convo.isEmpty || convo.first['role'] != 'user') {
        convo.insert(0, {'role': 'user', 'content': '请继续演绎当前剧情。'});
      }

      if (preset != null && preset.maxTokens < 1) {
        yield const StreamChunk(error: 'Max Tokens 必须大于 0', done: true);
        return;
      }
      final stream = presetStreamEnabled(preset);
      final body = <String, dynamic>{
        'model': profile.model,
        ...anthropicPresetFields(preset, model: profile.model),
        if (systemParts.isNotEmpty) 'system': systemParts.join('\n\n'),
        'messages': convo,
      };

      final request = http.Request('POST', uri);
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': stream ? 'text/event-stream' : 'application/json',
        'x-api-key': profile.apiKey.trim(),
        'anthropic-version': '2023-06-01',
        ...profile.customHeaders,
      });
      request.body = jsonEncode(body);

      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errBody = await response.stream.bytesToString();
        yield StreamChunk(
          error: 'Anthropic API 错误 (${response.statusCode}): ${_extractErrorMessage(errBody)}',
          done: true,
        );
        return;
      }

      if (!stream) {
        final raw = await response.stream.bytesToString();
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            if (decoded['error'] != null) {
              yield StreamChunk(error: _extractErrorMessage(raw), done: true);
              return;
            }
            final chunk = _anthropicChunkFromJson(decoded);
            if (chunk != null) yield chunk;
          }
        } catch (_) {
          yield const StreamChunk(error: 'Anthropic 响应解析失败', done: true);
          return;
        }
        yield const StreamChunk(done: true);
        return;
      }

      await for (final dataLine in _parseSseDataLines(response.stream, cancelToken)) {
        if (cancelToken?.isCancelled == true) break;
        try {
          final json = jsonDecode(dataLine);
          if (json is! Map) continue;
          final type = json['type']?.toString();
          if (type == 'content_block_delta' && json['delta'] is Map) {
            final delta = json['delta'] as Map;
            final deltaType = delta['type']?.toString();
            if (deltaType == 'thinking_delta') {
              final thinking = (delta['thinking'] ?? '').toString();
              if (thinking.isNotEmpty) yield StreamChunk(reasoningDelta: thinking);
            } else if (deltaType == 'text_delta') {
              final text = (delta['text'] ?? '').toString();
              if (text.isNotEmpty) yield StreamChunk(contentDelta: text);
            }
          } else if (type == 'message_stop') {
            yield const StreamChunk(done: true);
            return;
          } else if (type == 'error') {
            yield StreamChunk(error: _extractErrorMessage(dataLine), done: true);
            return;
          }
        } catch (_) {}
      }

      yield const StreamChunk(done: true);
    } catch (e) {
      if (cancelToken?.isCancelled == true) {
        yield const StreamChunk(done: true);
      } else {
        yield StreamChunk(error: 'Anthropic 连接异常: $e', done: true);
      }
    } finally {
      client.close();
    }
  }

  // =========================================================================
  // 3. Google Gemini Native (streamGenerateContent?alt=sse)
  // =========================================================================

  Stream<StreamChunk> _streamGemini({
    required ConnectionProfile profile,
    required List<ChatMessageInput> messages,
    ChatCompletionPreset? preset,
    CancelToken? cancelToken,
  }) async* {
    final client = _clientFactory();
    cancelToken?.onCancel(client.close);

    try {
      final base = _trimSlash(profile.baseUrl);
      final modelName = profile.model.startsWith('models/') ? profile.model : 'models/${profile.model}';
      final apiRoot = base.endsWith('/v1beta') ? base : '$base/v1beta';
      final stream = presetStreamEnabled(preset);
      final method = stream ? 'streamGenerateContent' : 'generateContent';
      final query = stream
          ? 'alt=sse&key=${Uri.encodeQueryComponent(profile.apiKey.trim())}'
          : 'key=${Uri.encodeQueryComponent(profile.apiKey.trim())}';
      final uri = Uri.parse('$apiRoot/$modelName:$method?$query');

      final systemParts = <String>[];
      final contents = <Map<String, dynamic>>[];
      for (final m in messages) {
        if (m.role == 'system') {
          if (m.content.trim().isNotEmpty) systemParts.add(m.content.trim());
        } else {
          final role = m.role == 'assistant' ? 'model' : 'user';
          contents.add({
            'role': role,
            'parts': [
              {'text': m.content},
            ],
          });
        }
      }
      if (contents.isEmpty) {
        contents.add({
          'role': 'user',
          'parts': [
            {'text': '请开始。'},
          ],
        });
      }

      final body = <String, dynamic>{
        if (systemParts.isNotEmpty)
          'systemInstruction': {
            'parts': [
              {'text': systemParts.join('\n\n')},
            ],
          },
        'contents': contents,
        'generationConfig': geminiGenerationConfig(preset),
      };

      final request = http.Request('POST', uri);
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': stream ? 'text/event-stream' : 'application/json',
        ...profile.customHeaders,
      });
      request.body = jsonEncode(body);

      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errBody = await response.stream.bytesToString();
        yield StreamChunk(
          error: 'Gemini API 错误 (${response.statusCode}): ${_extractErrorMessage(errBody)}',
          done: true,
        );
        return;
      }

      if (!stream) {
        final raw = await response.stream.bytesToString();
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            if (decoded['error'] != null) {
              yield StreamChunk(error: _extractErrorMessage(raw), done: true);
              return;
            }
            final chunk = _geminiChunkFromJson(decoded);
            if (chunk != null) yield chunk;
          }
        } catch (_) {
          yield const StreamChunk(error: 'Gemini 响应解析失败', done: true);
          return;
        }
        yield const StreamChunk(done: true);
        return;
      }

      await for (final dataLine in _parseSseDataLines(response.stream, cancelToken)) {
        if (cancelToken?.isCancelled == true) break;
        try {
          final json = jsonDecode(dataLine);
          if (json is! Map) continue;
          if (json['error'] != null) {
            yield StreamChunk(error: _extractErrorMessage(dataLine), done: true);
            return;
          }
          final chunk = _geminiChunkFromJson(json);
          if (chunk != null) yield chunk;
        } catch (_) {}
      }

      yield const StreamChunk(done: true);
    } catch (e) {
      if (cancelToken?.isCancelled == true) {
        yield const StreamChunk(done: true);
      } else {
        yield StreamChunk(error: 'Gemini 连接异常: $e', done: true);
      }
    } finally {
      client.close();
    }
  }

  // =========================================================================
  // 4. Models Discovery & Connection Testing
  // =========================================================================

  @override
  Future<List<String>> listModels(ConnectionProfile profile) async {
    final client = _clientFactory();
    try {
      final base = _trimSlash(profile.baseUrl);
      if (profile.provider == ProviderType.gemini) {
        final apiRoot = base.endsWith('/v1beta') ? base : '$base/v1beta';
        final uri = Uri.parse(
          '$apiRoot/models?key=${Uri.encodeQueryComponent(profile.apiKey.trim())}',
        );
        final resp = await client.get(uri, headers: profile.customHeaders);
        if (resp.statusCode >= 200 && resp.statusCode < 300) {
          final decoded = jsonDecode(resp.body);
          if (decoded is Map && decoded['models'] is List) {
            return (decoded['models'] as List)
                .whereType<Map>()
                .map((m) => (m['name'] ?? '').toString().replaceFirst('models/', ''))
                .where((s) => s.isNotEmpty)
                .toList();
          }
        }
        throw Exception('获取 Gemini 模型列表失败 (${resp.statusCode})');
      }

      if (profile.provider == ProviderType.anthropic) {
        final uri = Uri.parse(base.endsWith('/v1') ? '$base/models' : '$base/v1/models');
        final resp = await client.get(uri, headers: {
          'x-api-key': profile.apiKey.trim(),
          'anthropic-version': '2023-06-01',
          ...profile.customHeaders,
        });
        if (resp.statusCode >= 200 && resp.statusCode < 300) {
          final decoded = jsonDecode(resp.body);
          if (decoded is Map && decoded['data'] is List) {
            return (decoded['data'] as List)
                .whereType<Map>()
                .map((m) => (m['id'] ?? '').toString())
                .where((s) => s.isNotEmpty)
                .toList();
          }
        }
        return const ['claude-sonnet-4-20250514', 'claude-3-7-sonnet-latest', 'claude-3-5-haiku-latest'];
      }

      final endpoint = base.endsWith('/models') ? base : '$base/models';
      final resp = await client.get(
        Uri.parse(endpoint),
        headers: {
          if (profile.apiKey.trim().isNotEmpty) 'Authorization': 'Bearer ${profile.apiKey.trim()}',
          ...profile.customHeaders,
        },
      );
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('拉取模型失败 (${resp.statusCode}): ${_extractErrorMessage(resp.body)}');
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is Map && decoded['data'] is List) {
        final ids = (decoded['data'] as List)
            .whereType<Map>()
            .map((m) => (m['id'] ?? '').toString())
            .where((s) => s.isNotEmpty)
            .toList()
          ..sort();
        return ids;
      }
      return const [];
    } finally {
      client.close();
    }
  }

  @override
  Future<ConnectionTestResult> testConnection(ConnectionProfile profile) async {
    final sw = Stopwatch()..start();
    try {
      final models = await listModels(profile);
      sw.stop();
      return ConnectionTestResult(
        ok: true,
        message: models.isNotEmpty ? '连接成功，发现 ${models.length} 个可用模型' : '连接成功',
        latencyMs: sw.elapsedMilliseconds,
        models: models,
      );
    } catch (e) {
      sw.stop();
      return ConnectionTestResult(
        ok: false,
        message: e.toString().replaceFirst('Exception: ', ''),
        latencyMs: sw.elapsedMilliseconds,
      );
    }
  }

  // =========================================================================
  // 5. BYOK Image Generation (SiliconFlow Flux & OpenAI Images)
  // =========================================================================

  @override
  Future<ImageGenResult> generateImage(
    ConnectionProfile profile, {
    required String prompt,
    String aspectRatio = '3:4',
    String? saveDirectory,
  }) async {
    final client = _clientFactory();
    try {
      final cfg = profile.imageGen;
      final baseUrl = _trimSlash(
        (cfg != null && cfg.baseUrl.trim().isNotEmpty) ? cfg.baseUrl : profile.baseUrl,
      );
      final apiKey = (cfg != null && cfg.apiKey.trim().isNotEmpty) ? cfg.apiKey.trim() : profile.apiKey.trim();
      final model = (cfg != null && cfg.model.trim().isNotEmpty)
          ? cfg.model.trim()
          : (baseUrl.contains('siliconflow') ? 'black-forest-labs/FLUX.1-schnell' : 'gpt-image-1');
      final isSiliconFlow = (cfg?.provider == 'siliconflow') || baseUrl.contains('siliconflow');

      final size = _sizeForAspectRatio(aspectRatio, isSiliconFlow: isSiliconFlow);
      final endpoint = baseUrl.endsWith('/images/generations') ? baseUrl : '$baseUrl/images/generations';

      final payload = isSiliconFlow
          ? {
              'model': model,
              'prompt': prompt,
              'image_size': size,
              'batch_size': 1,
            }
          : {
              'model': model,
              'prompt': prompt,
              'size': size,
              'n': 1,
            };

      final resp = await client.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
          ...profile.customHeaders,
        },
        body: jsonEncode(payload),
      );

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('生图失败 (${resp.statusCode}): ${_extractErrorMessage(resp.body)}');
      }

      final decoded = jsonDecode(resp.body);
      if (decoded is! Map) {
        throw Exception('生图响应格式异常');
      }

      String? b64;
      String? url;
      String? revised;

      final list = (decoded['images'] is List)
          ? decoded['images'] as List
          : (decoded['data'] is List ? decoded['data'] as List : const []);
      if (list.isNotEmpty && list.first is Map) {
        final item = list.first as Map;
        b64 = item['b64_json']?.toString();
        url = item['url']?.toString();
        revised = item['revised_prompt']?.toString();
      }

      String? savedPath;
      if (saveDirectory != null && saveDirectory.isNotEmpty) {
        final dir = Directory(saveDirectory);
        await dir.create(recursive: true);
        final outFile = File('${dir.path}/gen_${DateTime.now().millisecondsSinceEpoch}.png');
        if (b64 != null && b64.isNotEmpty) {
          await outFile.writeAsBytes(base64Decode(b64), flush: true);
          savedPath = outFile.path;
        } else if (url != null && url.isNotEmpty) {
          final imgResp = await client.get(Uri.parse(url));
          if (imgResp.statusCode >= 200 && imgResp.statusCode < 300) {
            await outFile.writeAsBytes(imgResp.bodyBytes, flush: true);
            savedPath = outFile.path;
          }
        }
      }

      return ImageGenResult(
        localFilePath: savedPath,
        remoteUrl: url,
        base64Data: b64,
        revisedPrompt: revised,
      );
    } finally {
      client.close();
    }
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  StreamChunk? _openAiChunkFromJson(Map<dynamic, dynamic> json) {
    final choices = json['choices'];
    if (choices is List && choices.isNotEmpty && choices.first is Map) {
      final choice = choices.first as Map;
      final delta = choice['delta'] ?? choice['message'];
      if (delta is Map) {
        final content = (delta['content'] ?? '').toString();
        final reasoning = (delta['reasoning_content'] ?? delta['reasoning'] ?? '').toString();
        if (content.isNotEmpty || reasoning.isNotEmpty) {
          return StreamChunk(contentDelta: content, reasoningDelta: reasoning);
        }
      }
    }
    return null;
  }

  StreamChunk? _anthropicChunkFromJson(Map<dynamic, dynamic> json) {
    final blocks = json['content'];
    if (blocks is! List) return null;
    final content = StringBuffer();
    final reasoning = StringBuffer();
    for (final block in blocks) {
      if (block is! Map) continue;
      final type = block['type']?.toString();
      if (type == 'text') {
        final text = (block['text'] ?? '').toString();
        if (text.isNotEmpty) content.write(text);
      } else if (type == 'thinking') {
        final thinking = (block['thinking'] ?? '').toString();
        if (thinking.isNotEmpty) reasoning.write(thinking);
      }
    }
    if (content.isEmpty && reasoning.isEmpty) return null;
    return StreamChunk(
      contentDelta: content.toString(),
      reasoningDelta: reasoning.toString(),
    );
  }

  StreamChunk? _geminiChunkFromJson(Map<dynamic, dynamic> json) {
    final candidates = json['candidates'];
    if (candidates is List && candidates.isNotEmpty && candidates.first is Map) {
      final content = candidates.first['content'];
      if (content is Map && content['parts'] is List) {
        final text = StringBuffer();
        final reasoning = StringBuffer();
        for (final part in content['parts'] as List) {
          if (part is! Map) continue;
          final txt = (part['text'] ?? '').toString();
          if (txt.isEmpty) continue;
          if (part['thought'] == true) {
            reasoning.write(txt);
          } else {
            text.write(txt);
          }
        }
        if (text.isNotEmpty || reasoning.isNotEmpty) {
          return StreamChunk(
            contentDelta: text.toString(),
            reasoningDelta: reasoning.toString(),
          );
        }
      }
    }
    return null;
  }

  String _sizeForAspectRatio(String ratio, {required bool isSiliconFlow}) {
    switch (ratio) {
      case '1:1':
        return '1024x1024';
      case '9:16':
        return isSiliconFlow ? '720x1280' : '1024x1536';
      case '16:9':
        return isSiliconFlow ? '1280x720' : '1536x1024';
      case '3:4':
      default:
        return isSiliconFlow ? '768x1024' : '1024x1536';
    }
  }

  Stream<String> _parseSseDataLines(http.ByteStream byteStream, CancelToken? cancelToken) async* {
    final buffer = StringBuffer();
    await for (final chunk in byteStream.transform(utf8.decoder)) {
      if (cancelToken?.isCancelled == true) break;
      buffer.write(chunk);
      final text = buffer.toString();
      final lines = text.split('\n');
      buffer.clear();
      buffer.write(lines.removeLast());
      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.startsWith('data:')) {
          final data = line.substring(5).trim();
          if (data.isNotEmpty) yield data;
        }
      }
    }
    final remaining = buffer.toString().trim();
    if (remaining.startsWith('data:')) {
      final data = remaining.substring(5).trim();
      if (data.isNotEmpty) yield data;
    }
  }

  String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        if (decoded['error'] is Map && decoded['error']['message'] != null) {
          return decoded['error']['message'].toString();
        }
        if (decoded['message'] != null) return decoded['message'].toString();
      }
    } catch (_) {}
    final trimmed = body.trim();
    return trimmed.length > 220 ? '${trimmed.substring(0, 220)}...' : trimmed;
  }
}
