import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';
import 'package:flutter_blueprint/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:flutter_blueprint/core/widgets/widget_preview.dart';
import 'package:material_ui/material_ui.dart';

/// Option item displayed inside [showAppSelectionBottomSheet].
class AppSelectionOption<T> {
  const AppSelectionOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.trailingText,
    this.searchKeywords,
  });

  final T value;
  final String label;
  final String? subtitle;
  final Widget? leading;
  final String? trailingText;
  final String? searchKeywords;
}

/// Custom item builder signature for [showAppSelectionBottomSheet].
typedef AppSelectionItemBuilder<T> = Widget Function(
  BuildContext context,
  AppSelectionOption<T> option,
  bool isSelected,
  VoidCallback onSelect,
);

/// Opens a standardized single-selection modal bottom sheet with optional live
/// search filtering and uniform Material 3 chrome.
Future<T?> showAppSelectionBottomSheet<T>(
  BuildContext context, {
  required String title,
  required List<AppSelectionOption<T>> options,
  String? subtitle,
  Widget? subtitleWidget,
  T? selectedValue,
  bool searchable = false,
  String? searchHint,
  String? emptyMessage,
  String? routeName,
  AppBottomSheetTone tone = AppBottomSheetTone.secondary,
  double? listHeightFactor,
  AppSelectionItemBuilder<T>? itemBuilder,
}) {
  return showAppBottomSheet<T>(
    context,
    routeName: routeName,
    builder: (_) => _AppSelectionSheetContent<T>(
      title: title,
      subtitle: subtitle,
      subtitleWidget: subtitleWidget,
      options: options,
      selectedValue: selectedValue,
      searchable: searchable,
      searchHint: searchHint,
      emptyMessage: emptyMessage,
      tone: tone,
      listHeightFactor: listHeightFactor,
      itemBuilder: itemBuilder,
    ),
  );
}

class _AppSelectionSheetContent<T> extends StatefulWidget {
  const _AppSelectionSheetContent({
    required this.title,
    required this.options,
    required this.searchable,
    required this.tone,
    this.subtitle,
    this.subtitleWidget,
    this.selectedValue,
    this.searchHint,
    this.emptyMessage,
    this.listHeightFactor,
    this.itemBuilder,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final List<AppSelectionOption<T>> options;
  final T? selectedValue;
  final bool searchable;
  final String? searchHint;
  final String? emptyMessage;
  final AppBottomSheetTone tone;
  final double? listHeightFactor;
  final AppSelectionItemBuilder<T>? itemBuilder;

  @override
  State<_AppSelectionSheetContent<T>> createState() =>
      _AppSelectionSheetContentState<T>();
}

class _AppSelectionSheetContentState<T>
    extends State<_AppSelectionSheetContent<T>> {
  String _query = '';

  List<AppSelectionOption<T>> get _filteredOptions {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return widget.options;
    return widget.options
        .where((option) {
          final labelMatch = option.label.toLowerCase().contains(normalized);
          final subtitleMatch =
              option.subtitle?.toLowerCase().contains(normalized) ?? false;
          final keywordMatch =
              option.searchKeywords?.toLowerCase().contains(normalized) ??
              false;
          return labelMatch || subtitleMatch || keywordMatch;
        })
        .toList(growable: false);
  }

  void _selectOption(BuildContext context, AppSelectionOption<T> option) {
    AppUserActionTracker.trackTap(
      option.label,
      source: 'AppSelectionBottomSheet',
    );
    Navigator.of(context).pop(option.value);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final filtered = _filteredOptions;
    final effectiveEmpty = widget.emptyMessage ?? context.l10n.commonSearchEmpty;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final fixedBodyHeight = widget.listHeightFactor != null
        ? viewportHeight * widget.listHeightFactor!
        : (widget.searchable ? viewportHeight * 0.5 : null);

    Widget buildList() {
      if (filtered.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space300),
            child: Text(
              effectiveEmpty,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.withColor(
                extendedColors.textSecondary,
              ),
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: fixedBodyHeight == null,
        padding: EdgeInsets.zero,
        itemCount: filtered.length,
        separatorBuilder: (_, _) => Divider(
          height: AppSpacing.space100,
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
        itemBuilder: (itemContext, index) {
          final option = filtered[index];
          final isSelected = option.value == widget.selectedValue;
          if (widget.itemBuilder != null) {
            return widget.itemBuilder!(
              itemContext,
              option,
              isSelected,
              () => _selectOption(itemContext, option),
            );
          }

          return _DefaultSelectionTile(
            option: option,
            isSelected: isSelected,
            onTap: () => _selectOption(itemContext, option),
          );
        },
      );
    }

    final listWidget = buildList();

    return AppBottomSheet(
      title: widget.title,
      subtitle: widget.subtitle,
      subtitleWidget: widget.subtitleWidget,
      tone: widget.tone,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.searchable) ...<Widget>[
            AppTextFormField.search(
              hintText: widget.searchHint ?? context.l10n.commonSearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.space150),
          ],
          if (fixedBodyHeight != null)
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: fixedBodyHeight),
                child: listWidget,
              ),
            )
          else
            Flexible(child: listWidget),
        ],
      ),
    );
  }
}

class _DefaultSelectionTile<T> extends StatelessWidget {
  const _DefaultSelectionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AppSelectionOption<T> option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smallBorder,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space50,
              vertical: AppSpacing.space100,
            ),
            child: Row(
              children: <Widget>[
                if (option.leading != null) ...<Widget>[
                  option.leading!,
                  const SizedBox(width: AppSpacing.space150),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        option.label,
                        style: context.textTheme.bodyMedium?.withColor(
                          extendedColors.textPrimary,
                        ),
                      ),
                      if ((option.subtitle ?? '').isNotEmpty)
                        Text(
                          option.subtitle!,
                          style: context.textTheme.bodySmall?.withColor(
                            colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (option.trailingText != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.space100),
                  Text(
                    option.trailingText!,
                    style: context.textTheme.labelLarge?.withColor(
                      colorScheme.primary,
                    ),
                  ),
                ],
                if (isSelected) ...<Widget>[
                  const SizedBox(width: AppSpacing.space100),
                  ExcludeSemantics(
                    child: Icon(
                      Icons.check,
                      color: colorScheme.primary,
                      size: AppSpacing.space250,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@AppPreview(
  group: 'Core Overlays',
  name: 'AppSelectionBottomSheet (Light)',
  size: Size(412, 360),
)
Widget previewAppSelectionBottomSheet() {
  return const Align(
    alignment: Alignment.bottomCenter,
    child: _AppSelectionSheetContent<String>(
      title: 'Choose Option',
      searchable: true,
      selectedValue: 'a',
      tone: AppBottomSheetTone.secondary,
      options: <AppSelectionOption<String>>[
        AppSelectionOption<String>(
          value: 'a',
          label: 'Primary Location',
          subtitle: 'Downtown',
          trailingText: 'Active',
        ),
        AppSelectionOption<String>(
          value: 'b',
          label: 'Branch B',
          subtitle: 'West Side',
        ),
      ],
    ),
  );
}
