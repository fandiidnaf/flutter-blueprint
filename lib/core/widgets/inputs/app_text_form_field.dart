import 'package:flutter/services.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Single shared Material 3 [TextFormField] across the application.
///
/// Visual styling and interaction states (unfocused, focused, disabled, error,
/// focused-error, auto-unfocus on tap outside, clear button, and password
/// visibility toggle) are unified inside core without per-caller visual overrides.
class AppTextFormField extends StatefulWidget {
  const AppTextFormField({
    required this.hintText,
    this.labelText = '',
    this.isRequired = false,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.onClear,
    this.clearTooltip,
    this.validator,
    this.autoValidate = false,
    this.errorText,
    this.showErrorText = true,
    this.hasError = false,
    this.textInputAction = TextInputAction.done,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.minLines = 1,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.isObscure = false,
    this.showClearButton = false,
    this.textAlign = TextAlign.start,
    this.prefixIcon,
    this.suffixIcon,
    super.key,
  }) : _isSearch = false,
       _isCompact = false;

  /// Unified Material 3 search field variant with leading search icon,
  /// reactive clear button, and `TextInputAction.search`.
  const AppTextFormField.search({
    required this.hintText,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    ValueChanged<String>? onSubmitted,
    this.onClear,
    this.clearTooltip,
    this.enabled = true,
    super.key,
  }) : _isSearch = true,
       _isCompact = false,
       labelText = '',
       isRequired = false,
       onFieldSubmitted = onSubmitted,
       onTap = null,
       validator = null,
       autoValidate = false,
       errorText = null,
       showErrorText = true,
       hasError = false,
       textInputAction = TextInputAction.search,
       keyboardType = TextInputType.text,
       inputFormatters = null,
       minLines = 1,
       maxLines = 1,
       readOnly = false,
       isObscure = false,
       showClearButton = true,
       textAlign = TextAlign.start,
       prefixIcon = null,
       suffixIcon = null;

  /// Compact Material 3 inline field preset (`isDense: true`, tight padding,
  /// `bodySmall` typography) for narrow controls such as `QuantityStepper`.
  const AppTextFormField.compact({
    required this.hintText,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onFieldSubmitted,
    this.textInputAction = TextInputAction.done,
    this.keyboardType = TextInputType.number,
    this.inputFormatters,
    this.enabled = true,
    this.textAlign = TextAlign.center,
    super.key,
  }) : _isSearch = false,
       _isCompact = true,
       labelText = '',
       isRequired = false,
       onTap = null,
       onClear = null,
       clearTooltip = null,
       validator = null,
       autoValidate = false,
       errorText = null,
       showErrorText = true,
       hasError = false,
       minLines = 1,
       maxLines = 1,
       readOnly = false,
       isObscure = false,
       showClearButton = false,
       prefixIcon = null,
       suffixIcon = null;

  final String hintText;
  final String labelText;
  final bool isRequired;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final String? clearTooltip;
  final FormFieldValidator<String>? validator;
  final bool autoValidate;
  final String? errorText;
  final bool showErrorText;
  final bool hasError;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int minLines;
  final int maxLines;
  final bool enabled;
  final bool readOnly;
  final bool isObscure;
  final bool showClearButton;
  final TextAlign textAlign;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool _isSearch;
  final bool _isCompact;

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late bool _obscure;
  late bool _hasText;
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_internalController ??= TextEditingController(
        text: widget.initialValue ?? '',
      ));

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscure = widget.isObscure;
    _hasText = _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isObscure != oldWidget.isObscure) {
      _obscure = widget.isObscure;
    }

    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller != null) {
        oldWidget.controller!.removeListener(_handleControllerChanged);
      } else {
        _internalController?.removeListener(_handleControllerChanged);
      }
      _effectiveController.addListener(_handleControllerChanged);
      _hasText = _effectiveController.text.isNotEmpty;
    }

    if (widget.focusNode != null && oldWidget.focusNode == null) {
      _internalFocusNode?.dispose();
      _internalFocusNode = null;
    }
  }

  @override
  void dispose() {
    if (widget.controller != null) {
      widget.controller!.removeListener(_handleControllerChanged);
    } else {
      _internalController?.removeListener(_handleControllerChanged);
      _internalController?.dispose();
    }
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    final nextHasText = _effectiveController.text.isNotEmpty;
    if (nextHasText != _hasText && mounted) {
      setState(() => _hasText = nextHasText);
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  void _handleTapOutside(PointerDownEvent _) {
    if (_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.unfocus();
    }
  }

  OutlineInputBorder _buildBorder(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.smallBorder,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget? _buildPrefixIcon(BuildContext context) {
    final iconWidget = widget._isSearch
        ? Icon(
            Icons.search,
            color: widget.enabled
                ? context.colorScheme.primary
                : context.extendedColors.textMuted,
            size: AppSpacing.space250,
          )
        : widget.prefixIcon;
    if (iconWidget == null) return null;

    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.space150,
          right: AppSpacing.space100,
        ),
        child: iconWidget,
      ),
    );
  }

  Widget? _buildSuffixIcon(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final iconColor = widget.enabled
        ? colorScheme.onSurfaceVariant
        : context.extendedColors.textMuted;

    if (widget.isObscure) {
      return IconButton(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space100),
        constraints: const BoxConstraints(),
        tooltip: _obscure
            ? l10n.inputShowPasswordTooltip
            : l10n.inputHidePasswordTooltip,
        onPressed: widget.enabled
            ? () => setState(() => _obscure = !_obscure)
            : null,
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: AppSpacing.space250,
          color: iconColor,
        ),
      );
    }

    final isInteractive = widget.enabled && !widget.readOnly;
    if (widget.showClearButton && _hasText && isInteractive) {
      return IconButton(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space100),
        constraints: const BoxConstraints(),
        tooltip:
            widget.clearTooltip ??
            MaterialLocalizations.of(context).deleteButtonTooltip,
        onPressed: _handleClear,
        icon: Icon(
          Icons.close,
          size: AppSpacing.space200,
          color: colorScheme.onSurface,
        ),
      );
    }

    if (widget.suffixIcon == null) return null;

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.space100,
        right: AppSpacing.space150,
      ),
      child: widget.suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final enabledBorder = _buildBorder(colorScheme.outline);
    final focusedBorder = _buildBorder(colorScheme.primary, width: 1.5);
    final disabledBorder = _buildBorder(colorScheme.outline);
    final errorBorder = _buildBorder(colorScheme.error);
    final focusedErrorBorder = _buildBorder(colorScheme.error, width: 1.5);
    final isReadOnlyDisplay = widget.readOnly && widget.onTap == null;
    final hasVisualError = widget.hasError || widget.errorText != null;
    final effectiveEnabledBorder = hasVisualError ? errorBorder : enabledBorder;
    final effectiveFocusedBorder = hasVisualError
        ? focusedErrorBorder
        : focusedBorder;

    final textColor = widget.enabled
        ? extendedColors.textPrimary
        : extendedColors.textMuted;

    final fieldTextStyle = widget._isCompact
        ? context.textTheme.bodySmall?.withColor(textColor)
        : context.textTheme.bodyMedium?.withColor(textColor);
    final fieldHintStyle = widget._isCompact
        ? context.textTheme.bodySmall?.withColor(extendedColors.textSecondary)
        : context.textTheme.bodyMedium?.withColor(extendedColors.textSecondary);
    final resolvedPadding = widget._isCompact
        ? const EdgeInsets.symmetric(
            horizontal: AppSpacing.space75,
            vertical: AppSpacing.space50,
          )
        : const EdgeInsets.symmetric(
            horizontal: AppSpacing.space150,
            vertical: AppSpacing.space150,
          );

    final field = TextFormField(
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      onTap: widget.onTap,
      onTapOutside: _handleTapOutside,
      validator: widget.validator,
      autovalidateMode: widget.autoValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      textInputAction: widget.textInputAction,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      minLines: widget.minLines,
      maxLines: widget.isObscure ? 1 : widget.maxLines,
      enabled: widget.enabled,
      readOnly: widget.readOnly || widget.onTap != null,
      canRequestFocus: !isReadOnlyDisplay,
      enableInteractiveSelection: !isReadOnlyDisplay,
      showCursor: !isReadOnlyDisplay,
      obscureText: _obscure,
      textAlign: widget.textAlign,
      textAlignVertical: TextAlignVertical.center,
      style: fieldTextStyle,
      decoration: InputDecoration(
        filled: true,
        fillColor: widget.enabled
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainerLow,
        isDense: widget._isCompact,
        contentPadding: resolvedPadding,
        hintText: widget.hintText,
        hintStyle: fieldHintStyle,
        errorText: widget.showErrorText ? widget.errorText : null,
        errorMaxLines: 2,
        prefixIconConstraints: const BoxConstraints(),
        prefixIcon: _buildPrefixIcon(context),
        suffixIconConstraints: const BoxConstraints(),
        suffixIcon: _buildSuffixIcon(context),
        border: effectiveEnabledBorder,
        enabledBorder: effectiveEnabledBorder,
        focusedBorder: effectiveFocusedBorder,
        disabledBorder: disabledBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: focusedErrorBorder,
      ),
    );

    if (widget.labelText.isEmpty) {
      return field;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: widget.labelText,
            children: <InlineSpan>[
              if (widget.isRequired)
                TextSpan(
                  text: ' *',
                  style: context.textTheme.labelMedium?.withColor(
                    colorScheme.error,
                  ),
                ),
            ],
          ),
          style: context.textTheme.labelMedium?.withColor(textColor),
        ),
        const SizedBox(height: AppSpacing.space100),
        field,
      ],
    );
  }
}
