import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:luna_tavern/models/preset.dart';

/// A SillyTavern-style export with unknown fields (kept), sensitive fields
/// (dropped), two order groups and one un-ordered prompt block.
Map<String, dynamic> stPresetFixture() => {
  'name': 'Imported ST preset',
  'temperature': 0.7,
  'top_p': 0.9,
  'top_k': 35,
  'openai_max_tokens': 768,
  'openai_max_context': 8192,
  'frequency_penalty': 0.2,
  'presence_penalty': 0.3,
  'repetition_penalty': 1.1,
  'stream_openai': false,
  // Connection / credential fields: must never survive import.
  'openai_model': 'gpt-4o',
  'chat_completion_source': 'openai',
  'reverse_proxy': 'https://proxy.example.com/v1',
  'api_key': 'sk-test-secret',
  'custom_url': 'https://endpoint.example.com',
  // Unknown non-sensitive fields: must round-trip.
  'wrap_in_quotes': true,
  'names_behavior': 2,
  'reasoning': {'effort': 'high', 'include_thinking': true},
  'prompts': [
    {
      'identifier': 'main',
      'name': 'Main',
      'role': 'system',
      'content': 'You are {{char}}.',
      'system_prompt': true,
      'injection_position': 0,
      'injection_depth': 4,
      'injection_order': 100, // unknown prompt field, kept
    },
    {
      'identifier': 'worldInfoBefore',
      'name': 'World Info (before)',
      'role': 'system',
      'marker': true,
    },
    // Un-ordered block: not referenced by any order group.
    {
      'identifier': 'orphan',
      'name': 'Orphan',
      'role': 'user',
      'content': 'not in any order',
    },
  ],
  'prompt_order': [
    {
      'character_id': 100000,
      'order': [
        {'identifier': 'main', 'enabled': true},
        {'identifier': 'worldInfoBefore', 'enabled': true},
        {'identifier': 'legacyBlock', 'enabled': true},
      ],
    },
    {
      'character_id': 100001,
      'visibility': 'global', // current-group metadata, kept
      'order': [
        {'identifier': 'main', 'enabled': true},
        {'identifier': 'worldInfoBefore', 'enabled': false},
      ],
    },
  ],
};

/// Old local (pre-group) storage format written by previous app versions.
Map<String, dynamic> oldLocalFixture() => {
  'id': 'old-1',
  'name': 'Old local',
  'temperature': 1.0,
  'top_p': 0.8,
  'top_k': 64,
  'max_tokens': 512,
  'max_context': 4096,
  'frequency_penalty': 0.05,
  'presence_penalty': 0.15,
  'repetition_penalty': 1.2,
  'stream': true,
  'createdAt': 100,
  'updatedAt': 200,
  'prompts': [
    {
      'identifier': 'main',
      'name': 'Main',
      'role': 'system',
      'content': 'hi',
      'system_prompt': true,
    },
    {
      'identifier': 'chatHistory',
      'name': 'Chat History',
      'role': 'system',
      'marker': true,
    },
  ],
  'prompt_order': [
    {'identifier': 'main', 'enabled': true},
    {'identifier': 'chatHistory', 'enabled': false},
  ],
};

Map<String, dynamic> _map(Object? value) =>
    Map<String, dynamic>.from(value! as Map);

void main() {
  group('ST import', () {
    test('prefers the 100001 group, keeps other groups, metadata and un-ordered blocks', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());

      // The 100001 group wins over the first (100000) group.
      expect(p.promptOrder.map((e) => e.identifier).toList(), [
        'main',
        'worldInfoBefore',
      ]);
      expect(
        p.promptOrder[1].enabled,
        isFalse,
        reason: 'value from the 100001 group',
      );

      // Current-group metadata is kept, minus the order list.
      expect(
        jsonEncode(p.orderGroupExtras),
        jsonEncode({'character_id': 100001, 'visibility': 'global'}),
      );

      // The other group is kept complete.
      expect(p.otherOrderGroups, hasLength(1));
      expect(
        jsonEncode(p.otherOrderGroups.single),
        jsonEncode(stPresetFixture()['prompt_order'][0]),
      );

      // Un-ordered blocks survive in the prompts list.
      expect(p.prompts.map((e) => e.identifier), contains('orphan'));

      // Known sampler values.
      expect(p.topK, 35);
      expect(p.maxTokens, 768);
      expect(p.maxContext, 8192);
      expect(p.repetitionPenalty, 1.1);
      expect(p.stream, isFalse);
      expect(
        p.id,
        startsWith('preset_'),
        reason: 'import without id generates one',
      );
    });

    test('export re-emits full fidelity and drops sensitive data', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      final out = p.toSTJson();
      final encoded = jsonEncode(out);

      // Sensitive fields never survive to the export.
      expect(out.containsKey('openai_model'), isFalse);
      expect(out.containsKey('chat_completion_source'), isFalse);
      expect(out.containsKey('reverse_proxy'), isFalse);
      expect(out.containsKey('api_key'), isFalse);
      expect(out.containsKey('custom_url'), isFalse);
      expect(encoded, isNot(contains('sk-test-secret')));
      expect(encoded, isNot(contains('proxy.example.com')));
      expect(encoded, isNot(contains('endpoint.example.com')));
      expect(encoded, isNot(contains('gpt-4o')));

      // Unknown non-sensitive fields, including nested ones, round-trip.
      expect(out['wrap_in_quotes'], isTrue);
      expect(out['names_behavior'], 2);
      expect(
        jsonEncode(out['reasoning']),
        jsonEncode({'effort': 'high', 'include_thinking': true}),
      );
      expect(_map(out['prompts'][0])['injection_order'], 100);

      // Both order groups re-export: current first with its metadata, other raw.
      final groups = out['prompt_order'] as List;
      expect(groups, hasLength(2));
      expect(
        jsonEncode(groups[0]),
        jsonEncode({
          'character_id': 100001,
          'visibility': 'global',
          'order': [
            {'identifier': 'main', 'enabled': true},
            {'identifier': 'worldInfoBefore', 'enabled': false},
          ],
        }),
      );
      expect(
        jsonEncode(groups[1]),
        jsonEncode(stPresetFixture()['prompt_order'][0]),
      );

      // ST-style sampler keys.
      expect(out['openai_max_tokens'], 768);
      expect(out['openai_max_context'], 8192);
      expect(out['top_k'], 35);
      expect(out['repetition_penalty'], 1.1);
      expect(out['stream_openai'], isFalse);
    });

    test('export -> import -> export is idempotent', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      final text = jsonEncode(p.toSTJson());
      final re = ChatCompletionPreset.fromJson(_map(jsonDecode(text)));
      expect(jsonEncode(re.toSTJson()), text);

      // Pass-through state survives the round trip.
      expect(re.referencedByOtherOrder('legacyBlock'), isTrue);
      expect(re.otherOrderGroups, hasLength(1));
      expect(re.unsupportedFields, isNot(isEmpty));
    });

    test('unsupportedFields lists only retained paths', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      expect(p.unsupportedFields.toList(), [
        'wrap_in_quotes',
        'names_behavior',
        'reasoning.effort',
        'reasoning.include_thinking',
        'prompts[0].injection_order',
      ]);
    });

    test('referencedByOtherOrder reflects other groups only', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      expect(p.referencedByOtherOrder('main'), isTrue);
      expect(p.referencedByOtherOrder('worldInfoBefore'), isTrue);
      expect(p.referencedByOtherOrder('legacyBlock'), isTrue);
      expect(p.referencedByOtherOrder('orphan'), isFalse);
      expect(p.referencedByOtherOrder('does-not-exist'), isFalse);
    });
  });

  group('local format', () {
    test('old flat local format round-trips through toJson', () {
      final p = ChatCompletionPreset.fromJson(oldLocalFixture());
      expect(p.promptOrder.map((e) => e.identifier).toList(), [
        'main',
        'chatHistory',
      ]);
      expect(p.promptOrder[1].enabled, isFalse);
      expect(p.id, 'old-1');
      expect(p.createdAt, 100);
      expect(p.updatedAt, 200);

      final saved = p.toJson();
      final reloaded = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(saved))),
      );
      expect(jsonEncode(reloaded.toJson()), jsonEncode(saved));
    });

    test('old local preset exports to valid ST JSON', () {
      final p = ChatCompletionPreset.fromJson(oldLocalFixture());
      final out = p.toSTJson();
      expect(out['openai_max_tokens'], 512);
      expect(out['repetition_penalty'], 1.2);
      expect(out['top_k'], 64);
      final groups = out['prompt_order'] as List;
      expect(groups, hasLength(1));
      expect(
        jsonEncode(_map(groups[0])['order']),
        jsonEncode([
          {'identifier': 'main', 'enabled': true},
          {'identifier': 'chatHistory', 'enabled': false},
        ]),
      );
    });

    test('local save -> load -> save is stable for imported ST presets', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      final saved = p.toJson();
      final reloaded = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(saved))),
      );
      expect(jsonEncode(reloaded.toJson()), jsonEncode(saved));
      // Unknown fields and extra groups persist through local storage too.
      expect(jsonEncode(reloaded.extraFields), jsonEncode(p.extraFields));
      expect(reloaded.otherOrderGroups, hasLength(1));
    });
  });

  group('order edge cases', () {
    test('explicit empty order stays empty', () {
      final json = {
        'name': 'Empty order',
        'prompts': [
          {
            'identifier': 'main',
            'name': 'Main',
            'role': 'system',
            'content': 'x',
          },
        ],
        'prompt_order': [
          {
            'character_id': 100000,
            'order': [
              {'identifier': 'main', 'enabled': true},
            ],
          },
          {'character_id': 100001, 'order': <dynamic>[]},
        ],
      };
      final p = ChatCompletionPreset.fromJson(json);
      expect(p.promptOrder, isEmpty);
      expect(p.referencedByOtherOrder('main'), isTrue);

      final groups = p.toSTJson()['prompt_order'] as List;
      expect(_map(groups[0])['order'], isEmpty);
      expect(
        jsonEncode(groups[1]),
        jsonEncode((json['prompt_order'] as List)[0]),
      );
    });

    test('missing or blank order derives one from prompts', () {
      final json = {
        'name': 'No order',
        'prompts': [
          {
            'identifier': 'main',
            'name': 'Main',
            'role': 'system',
            'content': 'x',
          },
          {
            'identifier': 'chatHistory',
            'name': 'Chat History',
            'role': 'system',
            'marker': true,
          },
        ],
      };
      final p = ChatCompletionPreset.fromJson(json);
      expect(p.promptOrder.map((e) => e.identifier).toList(), [
        'main',
        'chatHistory',
      ]);
      expect(p.promptOrder.every((e) => e.enabled), isTrue);
      expect(p.otherOrderGroups, isEmpty);

      // An explicitly empty flat list stays empty, it is not derived.
      final flat = ChatCompletionPreset.fromJson({
        ...json,
        'prompt_order': <dynamic>[],
      });
      expect(flat.promptOrder, isEmpty);
    });

    test('sensitive metadata keys on the current group are filtered', () {
      final p = ChatCompletionPreset.fromJson({
        'name': 'G',
        'id': 'g1',
        'createdAt': 1,
        'updatedAt': 1,
        'prompts': [
          {
            'identifier': 'main',
            'name': 'Main',
            'role': 'system',
            'content': 'x',
          },
        ],
        'prompt_order': [
          {
            'character_id': 100001,
            'proxy': 'http://p.example',
            'api_key': 'sk-group',
            'keep_flag': 7,
            'order': [
              {'identifier': 'main', 'enabled': true},
            ],
          },
        ],
      });
      expect(
        jsonEncode(p.orderGroupExtras),
        jsonEncode({'character_id': 100001, 'keep_flag': 7}),
      );
      final encoded = jsonEncode(p.toSTJson());
      expect(encoded, isNot(contains('sk-group')));
      expect(encoded, isNot(contains('p.example')));
    });

    test('explicitly empty prompts list stays empty', () {
      final p = ChatCompletionPreset.fromJson({
        'id': 'e',
        'name': 'E',
        'createdAt': 1,
        'updatedAt': 1,
        'prompts': <dynamic>[],
        'prompt_order': [
          {'identifier': 'main', 'enabled': true},
        ],
      });
      expect(p.prompts, isEmpty);
      expect(p.promptOrder.map((e) => e.identifier).toList(), ['main']);
      final reloaded = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(p.toJson()))),
      );
      expect(reloaded.prompts, isEmpty);
    });
  });

  group('local FFI contract', () {
    test('toJson keeps prompt_order flat and restores groups on reload', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      final local = p.toJson();

      // The Rust side deserializes prompt_order as Vec<PromptOrderEntry>:
      // every element must be a flat entry, never a nested group.
      final order = local['prompt_order'] as List;
      expect(order, isA<List<dynamic>>());
      for (final e in order) {
        expect(e, isA<Map<dynamic, dynamic>>());
        expect(e.containsKey('order'), isFalse);
        expect(e['identifier'], isA<String>());
      }
      expect(
        jsonEncode(order),
        jsonEncode([
          {'identifier': 'main', 'enabled': true},
          {'identifier': 'worldInfoBefore', 'enabled': false},
        ]),
      );

      // Group metadata and extra groups move to local-only keys.
      expect(
        jsonEncode(local['luna_order_group_extras']),
        jsonEncode({'character_id': 100001, 'visibility': 'global'}),
      );
      expect(local['luna_other_order_groups'], hasLength(1));

      // Reloading the same JSON restores the full grouped state.
      final reloaded = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(local))),
      );
      expect(jsonEncode(reloaded.toSTJson()), jsonEncode(p.toSTJson()));
      expect(reloaded.referencedByOtherOrder('legacyBlock'), isTrue);
      expect(reloaded.unsupportedFields.toList(), p.unsupportedFields.toList());
      expect(
        jsonEncode(reloaded.orderGroupExtras),
        jsonEncode(p.orderGroupExtras),
      );
    });

    test('bridge-style decode -> fromJson -> toJson round trip is stable', () {
      // The Dart fallback path in importPresetJson: decode raw JSON, build the
      // preset, hand toJson() to consumers.
      final decoded = _map(jsonDecode(jsonEncode(stPresetFixture())));
      final p = ChatCompletionPreset.fromJson(decoded, fallbackName: 'FB');
      final saved = p.toJson();
      final again = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(saved))),
      );
      expect(jsonEncode(again.toJson()), jsonEncode(saved));
      expect(again.name, 'FB');
      expect(again.referencedByOtherOrder('main'), isTrue);
      expect(jsonEncode(again.extraFields), jsonEncode(p.extraFields));
    });

    test('old flat local files with local-only keys restore groups', () {
      final p = ChatCompletionPreset.fromJson({
        'id': 'f',
        'name': 'F',
        'createdAt': 1,
        'updatedAt': 1,
        'prompts': [
          {
            'identifier': 'main',
            'name': 'Main',
            'role': 'system',
            'content': 'x',
          },
        ],
        'prompt_order': [
          {'identifier': 'main', 'enabled': true},
        ],
        'luna_order_group_extras': {
          'character_id': 100001,
          'visibility': 'global',
          'proxy': 'http://strip.me',
        },
        'luna_other_order_groups': [
          {
            'character_id': 100000,
            'order': [
              {'identifier': 'main', 'enabled': true},
            ],
          },
        ],
      });
      expect(
        jsonEncode(p.orderGroupExtras),
        jsonEncode({'character_id': 100001, 'visibility': 'global'}),
      );
      expect(p.referencedByOtherOrder('main'), isTrue);
      expect(jsonEncode(p.toJson()), isNot(contains('strip.me')));

      // The ST export regroups both.
      final groups = p.toSTJson()['prompt_order'] as List;
      expect(groups, hasLength(2));
      expect(_map(groups[0])['character_id'], 100001);
      expect(_map(groups[1])['character_id'], 100000);
    });
  });

  group('real ST shape', () {
    test('connection, model and credential fields are dropped everywhere', () {
      final st = {
        'chat_completion_source': 'openai',
        'openai_model': 'gpt-4o',
        'claude_model': 'claude-3-5-sonnet',
        'mistral_api_key': 'sk-ms',
        'openai_api_key': 'sk-openai',
        'proxy_password': 'hunter2',
        'custom_include_body': '{"x":1}',
        'custom_exclude_body': '{"y":1}',
        'custom_include_headers': {'X-Extra': '1'},
        'reverse_proxy': 'https://rp.example.com/v1',
        'wrap_in_quotes': false,
        'stream_openai': true,
        'temperature': 1.0,
        'top_p': 1.0,
        'prompts': [
          {
            'identifier': 'main',
            'name': 'Main',
            'role': 'system',
            'content': 'a',
            'system_prompt': true,
          },
        ],
        'prompt_order': [
          {
            'character_id': 100001,
            'order': [
              {'identifier': 'main', 'enabled': true},
            ],
          },
        ],
      };
      final p = ChatCompletionPreset.fromJson(st);

      // Sensitive fields are gone from both the local and the ST export.
      for (final out in [p.toJson(), p.toSTJson()]) {
        final encoded = jsonEncode(out);
        for (final leak in [
          'sk-ms',
          'sk-openai',
          'hunter2',
          'gpt-4o',
          'claude-3-5-sonnet',
          'rp.example.com',
          'X-Extra',
          'chat_completion_source',
        ]) {
          expect(encoded, isNot(contains(leak)));
        }
      }
      // The only retained unknown field is the harmless one.
      expect(p.unsupportedFields.toList(), ['wrap_in_quotes']);
    });
  });

  group('unknown null fields', () {
    test('null-valued unknown fields are preserved through both exports', () {
      final p = ChatCompletionPreset.fromJson({
        'id': 'n',
        'name': 'N',
        'createdAt': 1,
        'updatedAt': 1,
        'prompts': [
          {'identifier': 'm', 'name': 'M'},
        ],
        'prompt_order': [
          {'identifier': 'm', 'enabled': true},
        ],
        'unused_flag': null,
        'nested': {'a': null, 'b': 1},
      });
      expect(p.extraFields['unused_flag'], isNull);
      expect(
        jsonEncode(p.extraFields['nested']),
        jsonEncode({'a': null, 'b': 1}),
      );
      expect(p.unsupportedFields.toList(), [
        'unused_flag',
        'nested.a',
        'nested.b',
      ]);

      final saved = p.toJson();
      expect(saved['unused_flag'], isNull);
      expect(jsonEncode(saved['nested']), jsonEncode({'a': null, 'b': 1}));
      expect(p.toSTJson()['unused_flag'], isNull);

      final reloaded = ChatCompletionPreset.fromJson(
        _map(jsonDecode(jsonEncode(saved))),
      );
      expect(reloaded.extraFields['unused_flag'], isNull);
      expect(jsonEncode(reloaded.toJson()), jsonEncode(saved));
    });
  });

  group('copyWith', () {
    test('keeps pass-through fields when editing known ones', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      final q = p.copyWith(name: 'renamed');
      expect(q.name, 'renamed');
      expect(jsonEncode(q.extraFields), jsonEncode(p.extraFields));
      expect(jsonEncode(q.orderGroupExtras), jsonEncode(p.orderGroupExtras));
      expect(jsonEncode(q.otherOrderGroups), jsonEncode(p.otherOrderGroups));
      expect(q.unsupportedFields.toList(), p.unsupportedFields.toList());
      expect(q.referencedByOtherOrder('legacyBlock'), isTrue);

      // Even replacing the prompt lists keeps the pass-through data.
      final r = p.copyWith(
        prompts: const [PromptItem(identifier: 'only', name: 'Only')],
        promptOrder: const [PromptOrderEntry(identifier: 'only')],
      );
      expect(jsonEncode(r.extraFields), jsonEncode(p.extraFields));
      expect(r.otherOrderGroups, hasLength(1));
    });

    test('clearTopK and clearRepetitionPenalty null the values', () {
      final p = ChatCompletionPreset.fromJson(stPresetFixture());
      expect(p.topK, 35);

      final cleared = p.copyWith(clearTopK: true, clearRepetitionPenalty: true);
      expect(cleared.topK, isNull);
      expect(cleared.repetitionPenalty, isNull);
      expect(cleared.toJson().containsKey('top_k'), isFalse);
      expect(cleared.toJson().containsKey('repetition_penalty'), isFalse);
      expect(cleared.toSTJson().containsKey('top_k'), isFalse);

      // Regular overrides still work.
      expect(p.copyWith(topK: 7).topK, 7);
      expect(p.copyWith(repetitionPenalty: 1.4).repetitionPenalty, 1.4);

      // Clear wins over an explicit value.
      expect(p.copyWith(topK: 9, clearTopK: true).topK, isNull);
    });
  });

  group('editor list keys', () {
    test(
      'promptKeys and orderKeys stay unique for duplicate or bad identifiers',
      () {
        final p = ChatCompletionPreset.fromJson({
          'id': 'keys',
          'name': 'Keys',
          'createdAt': 1,
          'updatedAt': 1,
          'prompts': [
            {'identifier': 'main', 'name': 'a'},
            {'identifier': 'dupe', 'name': 'b'},
            {'identifier': '', 'name': 'c'},
            {'identifier': 'dupe', 'name': 'd'},
            {'identifier': 'row_3', 'name': 'e'},
            {'identifier': 'row_1', 'name': 'f'},
          ],
          'prompt_order': [
            {'identifier': 'main', 'enabled': true},
            {'identifier': 'dupe', 'enabled': true},
            {'identifier': 'dupe', 'enabled': false},
          ],
        });

        final keys = p.promptKeys;
        expect(keys, hasLength(6));
        expect(keys.toSet(), hasLength(6));
        expect(keys[0], 'main');
        expect(keys[1], 'row_1'); // duplicate identifier -> positional
        expect(keys[2], 'row_2'); // empty identifier
        expect(keys[3], 'row_3'); // duplicate identifier
        expect(keys[4], 'row_4'); // reserved-looking identifier -> positional
        expect(keys[5], 'row_5'); // reserved-looking identifier -> positional

        final orderKeys = p.orderKeys;
        expect(orderKeys, hasLength(3));
        expect(orderKeys.toSet(), hasLength(3));
        expect(orderKeys[0], 'main');
      },
    );
  });

  group('hardened parsing', () {
    test('loose typed values parse without throwing', () {
      final entry = PromptOrderEntry.fromJson({
        'identifier': 'a',
        'enabled': 'false',
        'sort': 9,
      });
      expect(entry.enabled, isFalse);
      expect(entry.extra['sort'], 9);
      expect(
        PromptOrderEntry.fromJson({'identifier': 'b', 'enabled': 1}).enabled,
        isTrue,
      );
      expect(PromptOrderEntry.fromJson({'identifier': 'c'}).enabled, isTrue);

      final item = PromptItem.fromJson({
        'identifier': 'p',
        'name': 'P',
        'system_prompt': 'true',
        'enabled': 0,
        'injection_position': '2',
        'injection_depth': '5',
      });
      expect(item.systemPrompt, isTrue);
      expect(item.enabled, isFalse);
      expect(item.injectionPosition, 2);
      expect(item.injectionDepth, 5);
    });

    test('copyWith on items keeps extras', () {
      final entry = PromptOrderEntry.fromJson({'identifier': 'a', 'sort': 9});
      expect(entry.copyWith(enabled: false).extra['sort'], 9);

      final item = PromptItem.fromJson({
        'identifier': 'p',
        'name': 'P',
        'injection_order': 100,
      });
      expect(item.copyWith(name: 'P2').extra['injection_order'], 100);
    });

    test('sensitive keys nested inside unknown objects are stripped', () {
      final p = ChatCompletionPreset.fromJson({
        'name': 'nested',
        'id': 'n1',
        'createdAt': 1,
        'updatedAt': 1,
        'prompts': [
          {
            'identifier': 'm',
            'name': 'M',
            'secret_note': {'api_key': 'sk-x', 'note': 'keep'},
          },
        ],
        'extensions': {
          'api_key': 'sk-inner',
          'keep': true,
          'proxy': 'http://127.0.0.1:7890',
        },
      });

      expect(
        jsonEncode(p.extraFields['extensions']),
        jsonEncode({'keep': true}),
      );
      expect(
        jsonEncode(p.prompts.single.extra),
        jsonEncode({
          'secret_note': {'note': 'keep'},
        }),
      );
      expect(p.unsupportedFields.toList(), [
        'extensions.keep',
        'prompts[0].secret_note.note',
      ]);

      final encoded = jsonEncode(p.toSTJson());
      expect(encoded, isNot(contains('sk-inner')));
      expect(encoded, isNot(contains('sk-x')));
      expect(encoded, isNot(contains('127.0.0.1')));
    });
  });
}
