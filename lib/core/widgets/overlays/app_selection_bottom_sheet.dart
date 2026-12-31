import 'dart:async';

import 'package:flutter_blueprint/core/error/app_failure.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/logging/observers/app_user_action_tracker.dart';
import 'package:flutter_blueprint/core/theme/app_motion.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_error_view.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_shimmer.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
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
/// search filtering, pull-to-refresh ([onRefresh]), loading/error retry states,
/// and uniform Material 3 chrome.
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
  bool isLoading = false,
  AppFailure? failure,
  Future<void> Function()? onRefresh,
  String? retryLabel,
  String? loadingLabel,
  WidgetBuilder? loadingBuilder,
  Duration minLoadingDuration = const Duration(milliseconds: 400),
}) {
  return showAppBottomSheet<T>(
    context,
    routeName: routeName,
    builder: (_) => AppSelectionSheetContent<T>(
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
      isLoading: isLoading,
      failure: failure,
      onRefresh: onRefresh,
      retryLabel: retryLabel,
      loadingLabel: loadingLabel,
      loadingBuilder: loadingBuilder,
      minLoadingDuration: minLoadingDuration,
    ),
  );
}

/// Reusable content widget for [showAppSelectionBottomSheet] that can also be
/// wrapped inside `BlocBuilder` inside [showAppBottomSheet] for live reactive
/// refreshes and retries without closing the sheet.
class AppSelectionSheetContent<T> extends StatefulWidget {
  const AppSelectionSheetContent({
    required this.title,
    required this.options,
    this.searchable = false,
    this.tone = AppBottomSheetTone.secondary,
    this.subtitle,
    this.subtitleWidget,
    this.selectedValue,
    this.searchHint,
    this.emptyMessage,
    this.listHeightFactor,
    this.itemBuilder,
    this.isLoading = false,
    this.failure,
    this.onRefresh,
    this.retryLabel,
    this.loadingLabel,
    this.loadingBuilder,
    this.minLoadingDuration = const Duration(milliseconds: 400),
    super.key,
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
  final bool isLoading;
  final AppFailure? failure;
  final Future<void> Function()? onRefresh;
  final String? retryLabel;
  final String? loadingLabel;
  final WidgetBuilder? loadingBuilder;
  final Duration minLoadingDuration;

  @override
  State<AppSelectionSheetContent<T>> createState() =>
      _AppSelectionSheetContentState<T>();
}

class _AppSelectionSheetContentState<T>
    extends State<AppSelectionSheetContent<T>> {
  String _query = '';
  DateTime? _loadingStartedAt;
  bool _holdLoading = false;
  Timer? _minLoadingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.isLoading && widget.options.isEmpty) {
      _loadingStartedAt = DateTime.now();
    }
  }

  @override
  void didUpdateWidget(covariant AppSelectionSheetContent<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasLoadingEmpty = oldWidget.isLoading && oldWidget.options.isEmpty;
    final isLoadingEmpty = widget.isLoading && widget.options.isEmpty;

    if (widget.options.isNotEmpty) {
      _minLoadingTimer?.cancel();
      _minLoadingTimer = null;
      _holdLoading = false;
      _loadingStartedAt = null;
      return;
    }

    if (!wasLoadingEmpty && isLoadingEmpty) {
      _minLoadingTimer?.cancel();
      _minLoadingTimer = null;
      _holdLoading = false;
      _loadingStartedAt = DateTime.now();
      return;
    }

    if (wasLoadingEmpty && !widget.isLoading) {
      final startedAt = _loadingStartedAt;
      if (startedAt == null || widget.minLoadingDuration <= Duration.zero) {
        return;
      }
      final elapsed = DateTime.now().difference(startedAt);
      final remaining = widget.minLoadingDuration - elapsed;
      if (remaining > Duration.zero) {
        _holdLoading = true;
        _minLoadingTimer?.cancel();
        _minLoadingTimer = Timer(remaining, () {
          if (!mounted) return;
          setState(() {
            _holdLoading = false;
            _loadingStartedAt = null;
          });
        });
      } else {
        _loadingStartedAt = null;
      }
    }
  }

  @override
  void dispose() {
    _minLoadingTimer?.cancel();
    super.dispose();
  }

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

  Widget _wrapRefresh(Widget scrollable) {
    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return scrollable;
    return RefreshIndicator(onRefresh: onRefresh, child: scrollable);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final l10n = context.l10n;
    final filtered = _filteredOptions;
    final effectiveEmpty = widget.emptyMessage ?? l10n.commonSearchEmpty;
    final effectiveRetryLabel = widget.retryLabel ?? l10n.commonRetry;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final fixedBodyHeight = widget.listHeightFactor != null
        ? viewportHeight * widget.listHeightFactor!
        : (widget.searchable ? viewportHeight * 0.5 : null);
    final showSearch = widget.searchable && widget.options.isNotEmpty;
    final showLoading =
        widget.options.isEmpty && (widget.isLoading || _holdLoading);
    final scrollPhysics = widget.onRefresh != null
        ? const AlwaysScrollableScrollPhysics()
        : null;

    Widget buildBodyContent() {
      if (showLoading) {
        final customLoader = widget.loadingBuilder?.call(context);
        if (customLoader != null) {
          return KeyedSubtree(
            key: const ValueKey<String>('loading'),
            child: customLoader,
          );
        }
        return _AppSelectionLoadingSkeleton(
          key: const ValueKey<String>('loading'),
          showSearchPlaceholder: widget.searchable,
          semanticLabel: widget.loadingLabel,
        );
      }

      if (widget.failure != null && widget.options.isEmpty) {
        final onRefresh = widget.onRefresh;
        final errorCard = AppErrorView.inline(
          failure: widget.failure!,
          onRetry: onRefresh == null ? null : () => onRefresh(),
          retryLabel: effectiveRetryLabel,
        );
        if (onRefresh == null) {
          return Center(
            key: const ValueKey<String>('error'),
            child: errorCard,
          );
        }
        return KeyedSubtree(
          key: const ValueKey<String>('error'),
          child: _wrapRefresh(
            ListView(
              shrinkWrap: fixedBodyHeight == null,
              physics: scrollPhysics,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.space100,
              ),
              children: <Widget>[errorCard],
            ),
          ),
        );
      }

      if (filtered.isEmpty) {
        final onRefresh = widget.onRefresh;
        final showEmptyRetry = widget.options.isEmpty && onRefresh != null;
        final emptyChildren = <Widget>[
          Text(
            effectiveEmpty,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.withColor(
              extendedColors.textSecondary,
            ),
          ),
          if (showEmptyRetry) ...<Widget>[
            const SizedBox(height: AppSpacing.space150),
            Center(
              child: AppButton.outlined(
                label: effectiveRetryLabel,
                ensureMinTapTarget: true,
                leadingIcon: const Icon(
                  Icons.refresh_rounded,
                  size: AppSpacing.space250,
                ),
                onPressed: () => onRefresh(),
              ),
            ),
          ],
        ];

        if (onRefresh == null) {
          return Center(
            key: const ValueKey<String>('empty'),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.space300,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: emptyChildren,
              ),
            ),
          );
        }
        return KeyedSubtree(
          key: const ValueKey<String>('empty'),
          child: _wrapRefresh(
            ListView(
              shrinkWrap: fixedBodyHeight == null,
              physics: scrollPhysics,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.space300,
              ),
              children: emptyChildren,
            ),
          ),
        );
      }

      return KeyedSubtree(
        key: const ValueKey<String>('list'),
        child: _wrapRefresh(
          ListView.separated(
            shrinkWrap: fixedBodyHeight == null,
            physics: scrollPhysics,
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
          ),
        ),
      );
    }

    final mediumDuration = AppMotion.resolveDuration(context, AppMotion.medium);
    final switcherContent = AppAnimatedSwitcher(
      alignment: Alignment.topCenter,
      child: buildBodyContent(),
    );
    final bodyContent = mediumDuration == Duration.zero
        ? switcherContent
        : AnimatedSize(
            duration: mediumDuration,
            curve: AppMotion.emphasizedDecelerate,
            alignment: Alignment.topCenter,
            child: switcherContent,
          );

    return AppBottomSheet(
      title: widget.title,
      subtitle: widget.subtitle,
      subtitleWidget: widget.subtitleWidget,
      tone: widget.tone,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (showSearch) ...<Widget>[
            AppTextFormField.search(
              hintText: widget.searchHint ?? l10n.commonSearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.space150),
          ],
          if (fixedBodyHeight != null)
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: fixedBodyHeight),
                child: bodyContent,
              ),
            )
          else
            Flexible(child: bodyContent),
        ],
      ),
    );
  }
}

class _AppSelectionLoadingSkeleton extends StatelessWidget {
  const _AppSelectionLoadingSkeleton({
    required this.showSearchPlaceholder,
    this.semanticLabel,
    super.key,
  });

  static const int _rowCount = 5;

  final bool showSearchPlaceholder;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final skeletonRows = <Widget>[
      if (showSearchPlaceholder) ...<Widget>[
        const AppShimmerBox(
          height: AppSpacing.space500,
          width: double.infinity,
          borderRadius: AppRadius.smallBorder,
        ),
        const SizedBox(height: AppSpacing.space150),
      ],
      for (var i = 0; i < _rowCount; i++) ...<Widget>[
        if (i > 0) const SizedBox(height: AppSpacing.space150),
        const Row(
          children: <Widget>[
            AppShimmerBox(
              width: AppSpacing.space400,
              height: AppSpacing.space400,
              borderRadius: AppRadius.smallBorder,
            ),
            SizedBox(width: AppSpacing.space150),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AppShimmerBox(
                    height: AppSpacing.space175,
                    width: double.infinity,
                    borderRadius: AppRadius.extraSmallBorder,
                  ),
                  SizedBox(height: AppSpacing.space75),
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: AppShimmerBox(
                      height: AppSpacing.space125,
                      width: double.infinity,
                      borderRadius: AppRadius.extraSmallBorder,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ];

    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AppShimmer(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space100),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: skeletonRows,
            ),
          ),
        ),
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
    child: AppSelectionSheetContent<String>(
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
