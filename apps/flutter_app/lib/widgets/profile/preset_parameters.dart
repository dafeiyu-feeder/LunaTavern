import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/providers/preset_capabilities.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'luna_glass_ui.dart';

const Color _okColor = Color(0xFF10B981);
const Color _warnColor = Color(0xFFF59E0B);

/// Sampling parameter editor for one [ChatCompletionPreset].
///
/// Scrolls vertically inside the bounded height provided by the parent tab.
class PresetParameters extends StatelessWidget {
  final ChatCompletionPreset preset;
  final ValueChanged<ChatCompletionPreset> onChanged;

  const PresetParameters({
    super.key,
    required this.preset,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = state.activeTheme;
    final profile = state.activeProfile;
    final capabilities = presetCapabilitiesForProfile(profile, preset: preset);
    final preservedFields = preset.unsupportedFields.toList();

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        LunaGlassCard(
          themePack: theme,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.hub_rounded, size: 18, color: theme.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      profile == null ? '未选择连接配置' : '当前连接：${profile.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  LunaBadge(
                    label: _providerLabel(profile?.provider),
                    color: theme.accent,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                profile == null ? '采样参数不会随请求发送' : '仅发送当前连接支持的字段，其余字段仅保留在预设中',
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LunaSectionHeader(title: '采样参数', themePack: theme),
        const SizedBox(height: 10),
        LunaGlassCard(
          themePack: theme,
          child: Column(
            children: [
              _PresetNumberField(
                label: PresetParameter.temperature.label,
                value: preset.temperature,
                isInt: false,
                spec: capabilities.spec(PresetParameter.temperature),
                themePack: theme,
                sliderMin: 0,
                sliderMax: 2,
                sliderDivisions: 40,
                onChanged: (value) =>
                    onChanged(preset.copyWith(temperature: value.toDouble())),
              ),
              _PresetNumberField(
                label: PresetParameter.topP.label,
                value: preset.topP,
                isInt: false,
                spec: capabilities.spec(PresetParameter.topP),
                themePack: theme,
                sliderMin: 0,
                sliderMax: 1,
                sliderDivisions: 20,
                onChanged: (value) =>
                    onChanged(preset.copyWith(topP: value.toDouble())),
              ),
              if (preset.topK == null)
                _PresetUnsetRow(
                  label: PresetParameter.topK.label,
                  spec: capabilities.spec(PresetParameter.topK),
                  themePack: theme,
                  onEnable: () => onChanged(preset.copyWith(topK: 40)),
                )
              else
                _PresetNumberField(
                  label: PresetParameter.topK.label,
                  value: preset.topK!,
                  isInt: true,
                  spec: capabilities.spec(PresetParameter.topK),
                  themePack: theme,
                  onChanged: (value) =>
                      onChanged(preset.copyWith(topK: value.toInt())),
                  onClear: () => onChanged(preset.copyWith(clearTopK: true)),
                ),
              _PresetNumberField(
                label: PresetParameter.maxTokens.label,
                value: preset.maxTokens,
                isInt: true,
                spec: capabilities.spec(PresetParameter.maxTokens),
                themePack: theme,
                onChanged: (value) =>
                    onChanged(preset.copyWith(maxTokens: value.toInt())),
              ),
              _PresetNumberField(
                label: PresetParameter.maxContext.label,
                value: preset.maxContext,
                isInt: true,
                spec: capabilities.spec(PresetParameter.maxContext),
                themePack: theme,
                onChanged: (value) =>
                    onChanged(preset.copyWith(maxContext: value.toInt())),
              ),
              _PresetStreamRow(
                value: preset.stream,
                spec: capabilities.spec(PresetParameter.stream),
                themePack: theme,
                onChanged: (value) => onChanged(preset.copyWith(stream: value)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LunaSectionHeader(title: '惩罚参数', themePack: theme),
        const SizedBox(height: 10),
        LunaGlassCard(
          themePack: theme,
          child: Column(
            children: [
              _PresetNumberField(
                label: PresetParameter.frequencyPenalty.label,
                value: preset.frequencyPenalty,
                isInt: false,
                spec: capabilities.spec(PresetParameter.frequencyPenalty),
                themePack: theme,
                sliderMin: -2,
                sliderMax: 2,
                sliderDivisions: 40,
                onChanged: (value) => onChanged(
                  preset.copyWith(frequencyPenalty: value.toDouble()),
                ),
              ),
              _PresetNumberField(
                label: PresetParameter.presencePenalty.label,
                value: preset.presencePenalty,
                isInt: false,
                spec: capabilities.spec(PresetParameter.presencePenalty),
                themePack: theme,
                sliderMin: -2,
                sliderMax: 2,
                sliderDivisions: 40,
                onChanged: (value) => onChanged(
                  preset.copyWith(presencePenalty: value.toDouble()),
                ),
              ),
              if (preset.repetitionPenalty == null)
                _PresetUnsetRow(
                  label: PresetParameter.repetitionPenalty.label,
                  spec: capabilities.spec(PresetParameter.repetitionPenalty),
                  themePack: theme,
                  onEnable: () =>
                      onChanged(preset.copyWith(repetitionPenalty: 1.05)),
                )
              else
                _PresetNumberField(
                  label: PresetParameter.repetitionPenalty.label,
                  value: preset.repetitionPenalty!,
                  isInt: false,
                  spec: capabilities.spec(PresetParameter.repetitionPenalty),
                  themePack: theme,
                  sliderMin: 0,
                  sliderMax: 2,
                  sliderDivisions: 40,
                  onChanged: (value) => onChanged(
                    preset.copyWith(repetitionPenalty: value.toDouble()),
                  ),
                  onClear: () =>
                      onChanged(preset.copyWith(clearRepetitionPenalty: true)),
                ),
            ],
          ),
        ),
        if (preservedFields.isNotEmpty) ...[
          const SizedBox(height: 16),
          LunaSectionHeader(
            title: '仅保留字段 (${preservedFields.length})',
            subtitle: '导入时保留，不随请求发送',
            themePack: theme,
          ),
          const SizedBox(height: 10),
          LunaGlassCard(
            themePack: theme,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: preservedFields
                  .map(
                    (field) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '· $field',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}

String _providerLabel(ProviderType? provider) {
  switch (provider) {
    case ProviderType.openaiCompatible:
      return 'OpenAI Compatible';
    case ProviderType.anthropic:
      return 'Anthropic';
    case ProviderType.gemini:
      return 'Gemini';
    case null:
      return '未配置';
  }
}

String _formatValue(num value, bool isInt) {
  if (isInt) return value.toInt().toString();
  return value.toString();
}

String _formatRangeNumber(num value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}

String _rangeText(PresetParameterSpec spec) {
  if (spec.min != null && spec.max != null) {
    return '${_formatRangeNumber(spec.min!)} ~ ${_formatRangeNumber(spec.max!)}';
  }
  if (spec.min != null) return '≥ ${_formatRangeNumber(spec.min!)}';
  if (spec.max != null) return '≤ ${_formatRangeNumber(spec.max!)}';
  return '';
}

class _ParamStatus {
  final String label;
  final Color color;

  const _ParamStatus(this.label, this.color);
}

_ParamStatus _statusFor({
  required PresetParameterSpec spec,
  required num? value,
  required ThemePack themePack,
}) {
  if (spec.localOnly) {
    if (value != null && !spec.accepts(value)) {
      return const _ParamStatus('超出范围', _warnColor);
    }
    return _ParamStatus('本地生效', themePack.accentSecondary);
  }
  if (!spec.sent) {
    return _ParamStatus('未生效', themePack.textSecondary);
  }
  if (value != null && !spec.accepts(value)) {
    return const _ParamStatus('超出范围，未发送', _warnColor);
  }
  return const _ParamStatus('生效', _okColor);
}

String? _hintFor(PresetParameterSpec spec, num? value) {
  if (!spec.sent && !spec.localOnly) {
    return spec.unsupportedHint ?? '当前连接不发送此字段，数值仅保留在预设中';
  }
  if (spec.localOnly) {
    if (value != null && !spec.accepts(value)) {
      return '需不小于 ${_formatRangeNumber(spec.min!)}';
    }
    return '本地裁剪上下文，不随请求发送';
  }
  if (value != null && !spec.accepts(value)) {
    return '当前连接支持范围 ${_rangeText(spec)}，超出时不发送';
  }
  return null;
}

class _PresetNumberField extends StatefulWidget {
  final String label;
  final num value;
  final bool isInt;
  final PresetParameterSpec spec;
  final ThemePack themePack;
  final ValueChanged<num> onChanged;
  final VoidCallback? onClear;
  final double? sliderMin;
  final double? sliderMax;
  final int? sliderDivisions;

  const _PresetNumberField({
    required this.label,
    required this.value,
    required this.isInt,
    required this.spec,
    required this.themePack,
    required this.onChanged,
    this.onClear,
    this.sliderMin,
    this.sliderMax,
    this.sliderDivisions,
  });

  @override
  State<_PresetNumberField> createState() => _PresetNumberFieldState();
}

class _PresetNumberFieldState extends State<_PresetNumberField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _formatValue(widget.value, widget.isInt),
    );
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _PresetNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focusNode.hasFocus) {
      _controller.text = _formatValue(widget.value, widget.isInt);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) return;
    final parsed = _parse(_controller.text);
    if (parsed == null) {
      _controller.text = _formatValue(widget.value, widget.isInt);
    }
  }

  num? _parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final parsed = widget.isInt
        ? int.tryParse(trimmed)
        : double.tryParse(trimmed);
    if (parsed is double && !parsed.isFinite) return null;
    return parsed;
  }

  void _handleChanged(String text) {
    final parsed = _parse(text);
    if (parsed == null || parsed == widget.value) return;
    widget.onChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themePack;
    final status = _statusFor(
      spec: widget.spec,
      value: widget.value,
      themePack: theme,
    );
    final hint = _hintFor(widget.spec, widget.value);
    final hasSlider = widget.sliderMin != null && widget.sliderMax != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    LunaBadge(
                      label: status.label,
                      color: status.color,
                      fontSize: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: widget.onClear == null ? 112 : 92,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: !widget.isInt,
                    signed: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(widget.isInt ? r'[0-9-]' : r'[0-9.\-]'),
                    ),
                  ],
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: lunaInputDecoration(theme, dense: true),
                  onChanged: _handleChanged,
                ),
              ),
              if (widget.onClear != null)
                IconButton(
                  tooltip: '清空 ${widget.label}',
                  onPressed: widget.onClear,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Icon(
                    Icons.clear_rounded,
                    size: 18,
                    color: theme.textSecondary,
                  ),
                ),
            ],
          ),
          if (hasSlider)
            Slider(
              value: widget.value.toDouble().clamp(
                widget.sliderMin!,
                widget.sliderMax!,
              ),
              min: widget.sliderMin!,
              max: widget.sliderMax!,
              divisions: widget.sliderDivisions,
              activeColor: theme.accent,
              onChanged: (value) =>
                  widget.onChanged(widget.isInt ? value.round() : value),
            ),
          if (hint != null)
            Text(
              hint,
              style: TextStyle(fontSize: 11, color: theme.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _PresetUnsetRow extends StatelessWidget {
  final String label;
  final PresetParameterSpec spec;
  final ThemePack themePack;
  final VoidCallback onEnable;

  const _PresetUnsetRow({
    required this.label,
    required this.spec,
    required this.themePack,
    required this.onEnable,
  });

  @override
  Widget build(BuildContext context) {
    final supported = spec.supported;
    final status = supported
        ? _ParamStatus('未设置', themePack.textSecondary)
        : _ParamStatus('未生效', themePack.textSecondary);
    final hint = supported
        ? null
        : (spec.unsupportedHint ?? '当前连接不发送此字段，数值仅保留在预设中');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: themePack.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    LunaBadge(
                      label: status.label,
                      color: status.color,
                      fontSize: 10,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onEnable,
                icon: Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: themePack.accent,
                ),
                label: Text(
                  '启用',
                  style: TextStyle(color: themePack.accent, fontSize: 12),
                ),
              ),
            ],
          ),
          if (hint != null)
            Text(
              hint,
              style: TextStyle(fontSize: 11, color: themePack.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _PresetStreamRow extends StatelessWidget {
  final bool value;
  final PresetParameterSpec spec;
  final ThemePack themePack;
  final ValueChanged<bool> onChanged;

  const _PresetStreamRow({
    required this.value,
    required this.spec,
    required this.themePack,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final status = _statusFor(spec: spec, value: null, themePack: themePack);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PresetParameter.stream.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: themePack.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              LunaBadge(label: status.label, color: status.color, fontSize: 10),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: themePack.accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
