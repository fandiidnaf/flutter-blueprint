import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/extensions/build_context_ext.dart';
import 'package:flutter_blueprint/core/extensions/text_style_ext.dart';
import 'package:flutter_blueprint/core/theme/app_breakpoints.dart';
import 'package:flutter_blueprint/core/theme/app_radius.dart';
import 'package:flutter_blueprint/core/theme/app_spacing.dart';
import 'package:flutter_blueprint/core/utils/currency_formatter.dart';
import 'package:flutter_blueprint/core/widgets/buttons/app_button.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_error_view.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_counter.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_entrance.dart';
import 'package:flutter_blueprint/core/widgets/motion/app_animated_switcher.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_state.dart';
import 'package:material_ui/material_ui.dart';

/// Reference Clean Architecture page demonstrating Cubit, Repository, and friendly Error UI.
class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExampleCubit>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.examplePageTitle)),
      body: BlocConsumer<ExampleCubit, ExampleState>(
        listenWhen: (prev, curr) =>
            curr.snackBarFailure != null &&
            curr.snackBarFailure != prev.snackBarFailure,
        listener: (context, state) {
          final failure = state.snackBarFailure;
          if (failure == null) return;
          showAppErrorSnackBar(context, failure, onRetry: cubit.loadSample);
          cubit.clearSnackBarError();
        },
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding =
                  AppBreakpoints.readableHorizontalPadding(
                    constraints.maxWidth,
                    minPadding: AppSpacing.space200,
                  );

              return ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: AppSpacing.space200,
                ),
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.space100,
                    runSpacing: AppSpacing.space100,
                    children: <Widget>[
                      AppButton.filled(
                        label: l10n.exampleLoadSuccess,
                        size: AppButtonSize.small,
                        ensureMinTapTarget: true,
                        onPressed: cubit.loadSample,
                      ),
                      AppButton.outlined(
                        label: l10n.exampleLoadError,
                        size: AppButtonSize.small,
                        ensureMinTapTarget: true,
                        onPressed: cubit.simulateError,
                      ),
                      AppButton.outlined(
                        label: l10n.exampleSimulateSchemaError,
                        size: AppButtonSize.small,
                        ensureMinTapTarget: true,
                        onPressed: cubit.simulateSchemaError,
                      ),
                      AppButton.text(
                        label: l10n.exampleShowSnackBar,
                        size: AppButtonSize.small,
                        ensureMinTapTarget: true,
                        onPressed: cubit.triggerSnackBarError,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space200),
                  AppAnimatedSwitcher(
                    alignment: Alignment.topCenter,
                    child: KeyedSubtree(
                      key: ValueKey<ExampleStatus>(state.status),
                      child: switch (state.status) {
                        ExampleStatus.initial => Card(
                          color: context.colorScheme.surfaceContainerLow,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.mediumBorder,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space200),
                            child: Text(
                              l10n.exampleEmptyHint,
                              style: context.textTheme.bodyMedium?.withColor(
                                context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        ExampleStatus.loading => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.space300),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        ExampleStatus.failure when state.failure != null =>
                          AppErrorView.inline(
                            failure: state.failure!,
                            onRetry: cubit.loadSample,
                          ),
                        ExampleStatus.failure => const SizedBox.shrink(),
                        ExampleStatus.success => Column(
                          children: <Widget>[
                            for (var i = 0; i < state.items.length; i++)
                              AppAnimatedEntrance(
                                index: i,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.space100,
                                  ),
                                  child: Card(
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: AppRadius.mediumBorder,
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        state.items[i].name,
                                        style: context.textTheme.titleSmall,
                                      ),
                                      subtitle: state.items[i].subtitle == null
                                          ? null
                                          : Text(
                                              state.items[i].subtitle!,
                                              style: context
                                                  .textTheme
                                                  .bodySmall
                                                  ?.withColor(
                                                    context
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                      trailing: AppAnimatedCounter(
                                        value: state.items[i].price,
                                        builder: (context, animatedPrice) =>
                                            Text(
                                              l10n.exampleItemValue(
                                                value:
                                                    CurrencyFormatter.formatRupiah(
                                                      animatedPrice.round(),
                                                    ),
                                              ),
                                              style: context
                                                  .textTheme
                                                  .labelLarge
                                                  ?.withWeight(FontWeight.w600)
                                                  .withColor(
                                                    context.colorScheme.primary,
                                                  ),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
