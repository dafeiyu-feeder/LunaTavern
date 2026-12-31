import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef Pair = (String, String);
typedef Marker = ({String open, String close, String kind, bool visible});
const labels = {'plain': '旁白', 'action': '动作', 'speech': '对白', 'strong': '强调'};
const defaults = <String, dynamic>{
  'width': 85.0,
  'opacity': 93.0,
  'blur': 0.0,
  'light': 100.0,
  'background': 0.0,
  'smoothStream': true,
  'quick': '（|）\n“|”\n**|**\n【|】\n「|」',
  'action.italic': false,
  'strong.bold': true,
  'plain.day': '303643',
  'plain.night': 'E6ECF7',
  'action.day': '505B70',
  'action.night': 'A7BDD7',
  'speech.day': '132B49',
  'speech.night': 'BEDBFF',
};

class Reading {
  final Map<String, dynamic> values;
  const Reading([this.values = const {}]);
  dynamic get(String k) => values[k] ?? defaults[k];
  bool on(String k) => get(k) == true;
  double number(String k) => (get(k) as num).toDouble();
  // Existing custom night colours should keep using the app theme.
  String get paper =>
      values['paper'] ??
      (values.keys.any((key) => key.endsWith('.night')) ? 'theme' : 'day');
  bool isNight(bool darkTheme) =>
      paper == 'night' || (paper == 'theme' && darkTheme);

  List<Pair> get quick => [
    for (final line in (get('quick') as String).split('\n'))
      (line.split('|').first, line.split('|').last),
  ];
  List<Marker> get rules {
    final result = <Marker>[];
    void add(String a, String b, String k, [bool show = true]) =>
        result.add((open: a, close: b, kind: k, visible: show));
    add('（', '）', 'action');
    add('“', '”', 'speech');
    add('"', '"', 'speech');
    if (!on('off「')) add('「', '」', 'speech');
    if (!on('off『')) add('『', '』', 'speech');
    add('**', '**', 'strong', false);
    for (final key in values.keys.where((k) => k.startsWith('rule:'))) {
      final v = values[key];
      if (v != false) add(key.substring(5), v[0], v[1], v[2]);
    }
    return result..sort((a, b) => b.open.length.compareTo(a.open.length));
  }
}

class ReadingStore {
  Map<String, dynamic> _data = {};
  static const key = 'luna.reading.v1';
  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw != null) _data = jsonDecode(raw);
  }

  Map<String, dynamic> layer(String id) =>
      Map<String, dynamic>.from(_data[id] ?? {});
  Reading resolve(String id) =>
      Reading({...layer(''), if (id.isNotEmpty) ...layer(id)});
  Future<void> save(String id, Map<String, dynamic> patch) async {
    final next = {..._data, id: patch};
    if (!await (await SharedPreferences.getInstance()).setString(
      key,
      jsonEncode(next),
    )) {
      throw StateError('保存失败');
    }
    _data = next;
  }
}
