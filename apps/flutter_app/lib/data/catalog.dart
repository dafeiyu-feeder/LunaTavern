import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/character.dart';
import 'seed_characters.dart';

// Fingerprints from 89ce3ee81 exclude only player-controlled pinning and sorting.
const _legacy = {
  'char_shenqinghe':
      'f965d9b33959a88686143777ae19971a0abe6deebc29a3db4f7fce317b930a57',
  'char_linxi':
      '9a61277257ace0de46cc200557f4b1f882c021db22e45039c28f4ca4cf534e1e',
  'char_guyan':
      '64d284bd471d90be8429094509db33f1f35db605934dbf4087145f71085c731d',
  'char_seraphina':
      '5322a2ad6275eff401f799030c7c90bec7ca307cfe492ddccc9d996e974eacf6',
  'char_suxiaonuan':
      '5612a1be2d75b6d916891e15d93763e1825eed6bc69f1820f1113c1bdd8950ae',
  'char_luochen':
      '1da5caafb56aaac68fe1c2155382b034c80887484e0952f6340bddab9c2afe57',
};

bool retired(LunaCharacter c) =>
    c.isBuiltin &&
    _legacy.containsKey(c.id) &&
    !kSeedCharacters.any((seed) => seed.id == c.id);

LunaCharacter catalogCharacter(LunaCharacter c) {
  if (!c.isBuiltin || !_legacy.containsKey(c.id)) return c;
  final seed = kSeedCharacters.where((s) => s.id == c.id).firstOrNull;
  final fields = c.toJson()
    ..remove('pinned')
    ..remove('updatedAt');
  if (seed != null) {
    final current = seed.toJson()
      ..remove('pinned')
      ..remove('updatedAt');
    if (jsonEncode(fields) == jsonEncode(current)) return c;
    // Only an exact pre-rename template may inherit the new attribution.
    current['creator'] = 'LunaTavern 官方精选';
    if (jsonEncode(fields) == jsonEncode(current)) {
      return seed.copyWith(updatedAt: c.updatedAt, pinned: c.pinned);
    }
  }
  final hash = sha256.convert(utf8.encode(jsonEncode(fields))).toString();
  if (_legacy[c.id] != hash) return c.copyWith(isBuiltin: false);
  return seed?.copyWith(updatedAt: c.updatedAt, pinned: c.pinned) ?? c;
}
