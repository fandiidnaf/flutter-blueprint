import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:app_lints/src/rules/architecture_imports.dart';
import 'package:app_lints/src/rules/avoid_nested_scroll_column_or_width_wrapper.dart';
import 'package:app_lints/src/rules/avoid_raw_logging_calls.dart';
import 'package:app_lints/src/rules/avoid_raw_modals_and_snackbars.dart';
import 'package:app_lints/src/rules/avoid_single_child_scroll_view_column.dart';
import 'package:app_lints/src/rules/avoid_unsafe_emit_after_await.dart';
import 'package:app_lints/src/rules/hardcoded_font_sizes.dart';
import 'package:app_lints/src/rules/hardcoded_ui_colors.dart';
import 'package:app_lints/src/rules/hardcoded_ui_strings.dart';
import 'package:app_lints/src/rules/log_fields_convertible.dart';
import 'package:app_lints/src/rules/motion_tokens.dart';
import 'package:app_lints/src/rules/numeric_input_validation.dart';
import 'package:app_lints/src/rules/overflow_tooltip_text.dart';
import 'package:app_lints/src/rules/prefer_api_envelope.dart';
import 'package:app_lints/src/rules/prefer_app_paged_list_view.dart';
import 'package:app_lints/src/rules/radius_tokens.dart';
import 'package:app_lints/src/rules/restricted_imports.dart';
import 'package:app_lints/src/rules/route_string_literals.dart';
import 'package:app_lints/src/rules/spacing_tokens.dart';
import 'package:app_lints/src/rules/text_field_input_action.dart';

final plugin = AppLintsPlugin();

/// Native Dart analyzer plugin enforcing flutter_blueprint architecture,
/// Material 3 tokens, l10n, routing, logging, safety, and responsive UI rules.
class AppLintsPlugin extends Plugin {
  @override
  String get name => 'app_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(ArchitectureImportsRule());
    registry.registerWarningRule(RestrictedImportsRule());
    registry.registerWarningRule(HardcodedUiColorsRule());
    registry.registerWarningRule(HardcodedFontSizesRule());
    registry.registerWarningRule(SpacingTokensRule());
    registry.registerWarningRule(RadiusTokensRule());
    registry.registerWarningRule(AvoidSingleChildScrollViewColumnRule());
    registry.registerWarningRule(AvoidNestedScrollColumnOrWidthWrapperRule());
    registry.registerWarningRule(HardcodedUiStringsRule());
    registry.registerWarningRule(RouteStringLiteralsRule());
    registry.registerWarningRule(MotionTokensRule());
    registry.registerWarningRule(OverflowTooltipTextRule());
    registry.registerWarningRule(AvoidRawLoggingCallsRule());
    registry.registerWarningRule(AvoidRawModalsAndSnackbarsRule());
    registry.registerWarningRule(LogFieldsConvertibleRule());
    registry.registerWarningRule(AvoidUnsafeEmitAfterAwaitRule());
    registry.registerWarningRule(TextFieldInputActionRule());
    registry.registerWarningRule(NumericInputValidationRule());
    registry.registerWarningRule(PreferApiEnvelopeRule());
    registry.registerWarningRule(PreferAppPagedListViewRule());
  }
}
