import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable quantity stepper (`-`, editable [AppTextFormField.compact], `+`)
/// supporting compact inline layout (`expand: false`) and full-width row
/// layout (`expand: true`).
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    required this.quantity,
    required this.decrementTooltip,
    required this.incrementTooltip,
    this.onDecrement,
    this.onIncrement,
    this.onQuantityChanged,
    this.maxQuantity,
    this.quantitySemanticsLabel,
    this.enabled = true,
    this.expand = false,
    this.buttonSize = _defaultButtonSize,
    this.compactSpacing = AppSpacing.space100,
    super.key,
  });

  final int quantity;
  final String decrementTooltip;
  final String incrementTooltip;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final ValueChanged<int>? onQuantityChanged;
  final int? maxQuantity;
  final String? quantitySemanticsLabel;
  final bool enabled;
  final bool expand;
  final double buttonSize;
  final double compactSpacing;

  static const double _defaultButtonSize = 24;
  static const double _compactFieldWidth = 44;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  String _formatQuantity(int value) => value <= 0 ? '' : '$value';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatQuantity(widget.quantity));
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final rawText = _controller.text.trim();
    final currentParsed = int.tryParse(rawText) ?? 0;
    if (currentParsed != widget.quantity) {
      _syncControllerText(_formatQuantity(widget.quantity));
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _syncControllerText(String nextText) {
    _controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      final expected = _formatQuantity(widget.quantity);
      if (_controller.text != expected) {
        _syncControllerText(expected);
      }
    }
  }

  void _handleTextChanged(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      widget.onQuantityChanged?.call(0);
      return;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return;
    widget.onQuantityChanged?.call(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolveDuration(context, AppMotion.fast);
    final canDecrement =
        widget.enabled && widget.onDecrement != null && widget.quantity > 0;
    final canIncrement =
        widget.enabled &&
        widget.onIncrement != null &&
        (widget.maxQuantity == null || widget.quantity < widget.maxQuantity!);

    final fieldWidget = Semantics(
      label: widget.quantitySemanticsLabel,
      value: '${widget.quantity}',
      child: AppTextFormField.compact(
        controller: _controller,
        focusNode: _focusNode,
        hintText: '0',
        enabled: widget.enabled,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          _QuantityInputFormatter(maxQuantity: widget.maxQuantity),
        ],
        onChanged: widget.onQuantityChanged != null ? _handleTextChanged : null,
        onFieldSubmitted: (_) {
          final expected = _formatQuantity(widget.quantity);
          if (_controller.text != expected) {
            _syncControllerText(expected);
          }
        },
      ),
    );

    return GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: widget.expand
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: <Widget>[
          _StepperActionButton(
            icon: Icons.remove,
            tooltip: widget.decrementTooltip,
            enabled: canDecrement,
            onTap: canDecrement ? widget.onDecrement : null,
            size: widget.buttonSize,
            duration: duration,
          ),
          SizedBox(width: widget.compactSpacing),
          if (widget.expand)
            Expanded(child: fieldWidget)
          else
            SizedBox(
              width: QuantityStepper._compactFieldWidth,
              child: fieldWidget,
            ),
          SizedBox(width: widget.compactSpacing),
          _StepperActionButton(
            icon: Icons.add,
            tooltip: widget.incrementTooltip,
            enabled: canIncrement,
            onTap: canIncrement ? widget.onIncrement : null,
            size: widget.buttonSize,
            duration: duration,
          ),
        ],
      ),
    );
  }
}

class _QuantityInputFormatter extends TextInputFormatter {
  const _QuantityInputFormatter({required this.maxQuantity});

  final int? maxQuantity;

  static final RegExp _leadingZerosRegex = RegExp('^0+');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) {
      return newValue;
    }

    final normalized = text.replaceFirst(_leadingZerosRegex, '');
    if (normalized.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final parsed = int.tryParse(normalized);
    if (parsed == null) {
      return oldValue;
    }
    if (maxQuantity != null && parsed > maxQuantity!) {
      return oldValue;
    }

    if (normalized == text) {
      return newValue;
    }
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}

class _StepperActionButton extends StatelessWidget {
  const _StepperActionButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    required this.size,
    required this.duration,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onTap;
  final double size;
  final Duration duration;

  static const double _iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final colors = AppButtonColors.resolve(
      context,
      variant: AppButtonVariant.filled,
      tone: AppButtonTone.secondary,
      enabled: enabled,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadius.extraSmallBorder,
            onTap: enabled ? onTap : null,
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.standard,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: AppRadius.extraSmallBorder,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: _iconSize,
                color: colors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
