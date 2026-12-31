import 'package:material_ui/material_ui.dart';

import '../../models/reading.dart';
import '../../state/app_state.dart';
import 'reading_text.dart';

class ReadingEditor extends StatefulWidget {
  final AppState app;
  final String session;
  final bool dark;
  const ReadingEditor(this.app, this.session, this.dark, {super.key});
  @override
  State<ReadingEditor> createState() => _Editor();
}

class _Editor extends State<ReadingEditor> {
  late final store = widget.app.reading;
  bool local = false, busy = false;
  bool? previewNight;
  String kind = 'action';
  late Map<String, dynamic> patch = store.layer('');
  String get id => local ? widget.session : '';
  Reading get r => Reading({if (local) ...store.layer(''), ...patch});
  void put(String k, dynamic v) => setState(() {
    if (v == null) {
      patch.remove(k);
    } else {
      patch[k] = v;
    }
  });
  Widget toggle(String k, String title, {bool invert = false}) =>
      SwitchListTile(
        title: Text(title),
        value: r.on(k) != invert,
        onChanged: (v) => put(k, v != invert),
      );
  Widget slider(
    String k,
    String title,
    double min,
    double max, [
    double? initial,
  ]) {
    final n = (r.get(k) as num?)?.toDouble() ?? initial!;
    return Row(
      children: [
        Text(title),
        Expanded(
          child: Slider(
            min: min,
            max: max,
            value: n,
            divisions: (max - min).round(),
            onChanged: (v) => put(k, v),
          ),
        ),
        Text(n.round().toString()),
      ],
    );
  }

  Future<String?> edit(
    String title,
    String initial,
    String? Function(String) validate,
  ) async {
    final key = GlobalKey<FormState>();
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Form(
          key: key,
          child: TextFormField(
            initialValue: initial,
            autofocus: true,
            maxLines: null,
            onChanged: (v) => value = v,
            validator: (v) => validate(v ?? ''),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, value);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Future<void> addRule() async {
    bool visible = true;
    String a = '', b = '', target = kind;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final duplicate = [
            '「',
            '『',
            ...r.rules.map((e) => e.open),
          ].contains(a);
          return AlertDialog(
            title: const Text('添加阅读标记'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: '起始符号',
                      errorText: duplicate ? '起始符号已使用' : null,
                    ),
                    onChanged: (v) => update(() => a = v.trim()),
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: '结束符号'),
                    onChanged: (v) => update(() => b = v.trim()),
                  ),
                  DropdownButton<String>(
                    value: target,
                    items: [
                      for (final k in labels.keys)
                        DropdownMenuItem(value: k, child: Text(labels[k]!)),
                    ],
                    onChanged: (v) => update(() => target = v!),
                  ),
                  SwitchListTile(
                    title: const Text('保留符号'),
                    value: visible,
                    onChanged: (v) => update(() => visible = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: a.isEmpty || b.isEmpty || duplicate
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('添加'),
              ),
            ],
          );
        },
      ),
    );
    if (ok == true && mounted) put('rule:$a', [b, target, visible]);
  }

  Future<void> save({bool switchLayer = false}) async {
    setState(() => busy = true);
    try {
      await widget.app.saveReading(id, Map.of(patch));
      if (!mounted) return;
      if (switchLayer) {
        setState(() {
          previewNight = null;
          local = !local;
          patch = store.layer(id);
        });
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('阅读设置保存失败：$e')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = r;
    final dark = previewNight ?? config.isNight(widget.dark);
    final color = '$kind.${dark ? "night" : "day"}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('月光 · 阅读设置'),
        actions: [
          TextButton(
            onPressed: busy ? null : () => save(),
            child: const Text('保存'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: widget.session.isEmpty || busy
                        ? null
                        : () => save(switchLayer: true),
                    child: Text(local ? '当前聊天 · 保存并切到全局' : '全局 · 保存并切到当前聊天'),
                  ),
                ),
                IconButton(
                  tooltip: '切换预览明暗',
                  onPressed: () => setState(() => previewNight = !dark),
                  icon: Icon(dark ? Icons.dark_mode : Icons.light_mode),
                ),
              ],
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .21,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xff192337)
                        : const Color(0xfff5f8ff),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ReadingText(
                    '夜色渐深。（她抬眼）“别**回头**。” ${config.rules.where((e) => config.values.containsKey("rule:${e.open}")).map((e) => "${e.open}示例${e.close}").join(" ")}',
                    config,
                    dark,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ListTile(
                    title: const Text('气泡底色'),
                    trailing: DropdownButton<String>(
                      value: config.paper,
                      items: const [
                        DropdownMenuItem(value: 'day', child: Text('雪白')),
                        DropdownMenuItem(value: 'night', child: Text('夜色')),
                        DropdownMenuItem(value: 'theme', child: Text('跟随主题')),
                      ],
                      onChanged: (value) {
                        previewNight = null;
                        put('paper', value);
                      },
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final k in labels.keys)
                        ChoiceChip(
                          label: Text(labels[k]!),
                          selected: kind == k,
                          onSelected: (_) => setState(() => kind = k),
                        ),
                    ],
                  ),
                  ListTile(
                    title: const Text('字体'),
                    trailing: DropdownButton<String>(
                      value: config.get('$kind.font') ?? '',
                      items: [
                        for (final e in {
                          '': '继承',
                          'sans-serif': '无衬线',
                          'serif': '衬线',
                          'monospace': '等宽',
                        }.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => put('$kind.font', v == '' ? null : v),
                    ),
                  ),
                  slider('$kind.size', '字号', 10, 32, 16),
                  toggle('$kind.bold', '粗体'),
                  toggle('$kind.italic', '斜体'),
                  ListTile(
                    title: Text(dark ? '暗色文字' : '亮色文字'),
                    trailing: Text(config.get(color) ?? '继承'),
                    onTap: () async {
                      final v = await edit(
                        '六位色值，留空继承',
                        config.get(color) ?? '',
                        (v) =>
                            v.isEmpty || RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(v)
                            ? null
                            : '例如 5390CC',
                      );
                      if (v != null && mounted) {
                        put(color, v.isEmpty ? null : v);
                      }
                    },
                  ),
                  TextButton(
                    onPressed: () => setState(
                      () => patch.removeWhere((k, _) => k.startsWith('$kind.')),
                    ),
                    child: Text('重置${labels[kind]}样式'),
                  ),
                  const Divider(),
                  toggle('avatar', '显示头像'),
                  toggle('name', '显示昵称'),
                  toggle('smoothStream', '流式平滑打字机'),
                  slider('width', '气泡宽度 %', 55, 100),
                  slider('opacity', '气泡不透明度 %', 20, 100),
                  slider('blur', '气泡模糊', 0, 24),
                  slider('light', '背景亮度 %', 10, 100),
                  slider('background', '背景模糊', 0, 24),
                  const Divider(),
                  toggle('off「', '「」对白', invert: true),
                  toggle('off『', '『』对白', invert: true),
                  for (final m in config.rules.where(
                    (m) => config.values['rule:${m.open}'] is List,
                  ))
                    ListTile(
                      title: Text('${m.open}${labels[m.kind]}${m.close}'),
                      subtitle: Text(m.visible ? '保留符号' : '隐藏符号'),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () =>
                            put('rule:${m.open}', local ? false : null),
                      ),
                    ),
                  TextButton(onPressed: addRule, child: const Text('＋ 添加阅读标记')),
                  ListTile(
                    title: const Text('快捷符号 · 首行为默认'),
                    subtitle: Text(
                      config.quick.map((e) => e.$1 + e.$2).join('  '),
                    ),
                    onTap: () async {
                      final v = await edit(
                        '每行一对，如 （|）',
                        config.get('quick'),
                        (v) =>
                            v
                                .split('\n')
                                .every(
                                  (line) =>
                                      line.split('|').length == 2 &&
                                      line
                                          .split('|')
                                          .every((s) => s.trim().isNotEmpty),
                                )
                            ? null
                            : '每行用 | 分隔左右符号',
                      );
                      if (v != null && mounted) put('quick', v);
                    },
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      previewNight = null;
                      patch.clear();
                    }),
                    child: Text(local ? '恢复跟随全局' : '恢复月光默认设置'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
