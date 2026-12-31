import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';

class WordRangeDialog extends StatefulWidget {
  const WordRangeDialog({
    super.key,
    this.preset,
    required this.initial,
    required this.maxTokens,
  });
  final ChatCompletionPreset? preset;
  final WordRange? initial;
  final int maxTokens;
  @override
  State<WordRangeDialog> createState() => _WordRangeDialogState();
}

class _WordRangeDialogState extends State<WordRangeDialog> {
  late String label = widget.initial?.label ?? '跟随预设';
  late String low = widget.initial?.min.toString() ?? '';
  late String high = widget.initial?.max.toString() ?? '';

  @override
  Widget build(BuildContext context) {
    final custom = label == '自定义';
    final range = custom
        ? WordRange.parse({'min': int.tryParse(low), 'max': int.tryParse(high)})
        : WordRange.choices.where((c) => c.label == label).firstOrNull;
    final invalid = custom && range == null;
    final following = label == '跟随预设';
    final effective = following ? widget.preset?.defaultRange : range;
    final enhanced = widget.preset?.enhancesReading == true;
    final source = following ? '来自 ${widget.preset?.name}' : '仅此聊天';
    return AlertDialog(
      scrollable: true,
      title: const Text('回复篇幅'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('仅影响当前聊天'),
          for (final name in [
            '跟随预设',
            ...WordRange.choices.map((c) => c.label),
            '自定义',
          ])
            Builder(
              builder: (context) {
                final choice = WordRange.choices
                    .where((c) => c.label == name)
                    .firstOrNull;
                final selected = name == label;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  horizontalTitleGap: 8,
                  minLeadingWidth: 20,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                  ),
                  selected: selected,
                  title: Text(
                    choice == null
                        ? name
                        : '$name档 · ${choice.min}～${choice.max} 字',
                  ),
                  subtitle: choice != null && enhanced
                      ? Text(choice.styleName)
                      : null,
                  onTap: () => setState(() => label = name),
                );
              },
            ),
          if (custom)
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: low,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '下限'),
                    onChanged: (v) => setState(() => low = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: high,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '上限'),
                    onChanged: (v) => setState(() => high = v),
                  ),
                ),
              ],
            ),
          if (invalid) const Text('请填写正整数，下限不能大于上限'),
          if (effective != null) ...[
            const Divider(),
            Text(
              '下一条：${effective.min}～${effective.max} 字，目标约 ${effective.target} 字',
            ),
            Text(enhanced ? '${effective.styleName} · $source' : source),
            if (enhanced) Text(effective.strategy.split('：').last),
          ] else if (following)
            const Text('由当前预设决定'),
          if (effective != null && effective.max * 3 > widget.maxTokens * 2)
            Text(
              '当前输出上限可能写不完',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: invalid
              ? null
              : () => Navigator.pop(context, (value: range)),
          child: const Text('确定'),
        ),
      ],
    );
  }
}
