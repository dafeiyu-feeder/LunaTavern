import 'package:material_ui/material_ui.dart';

import '../../models/chat.dart';

class WordRangeDialog extends StatefulWidget {
  const WordRangeDialog({
    super.key,
    required this.initial,
    required this.maxTokens,
  });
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
    return AlertDialog(
      scrollable: true,
      title: const Text('当前聊天字数'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            children: [
              for (final name in [
                '跟随预设',
                ...WordRange.choices.map((c) => c.label),
                '自定义',
              ])
                ChoiceChip(
                  label: Text(name),
                  selected: label == name,
                  onSelected: (_) => setState(() => label = name),
                ),
            ],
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
          if (range != null)
            Text('${range.min}～${range.max} 字，目标约 ${range.target} 字'),
          if (range != null && range.max * 3 > widget.maxTokens * 2)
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
