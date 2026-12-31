import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' // ignore: implementation_imports
    as diag;
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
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
import 'package:test/test.dart';

class _RuleHarness extends AnalysisRuleTest {
  _RuleHarness(
    this._ruleFactory, {
    this.extraIgnored = const <DiagnosticCode>[],
  });

  final AbstractAnalysisRule Function() _ruleFactory;
  final List<DiagnosticCode> extraIgnored;

  @override
  List<DiagnosticCode> get ignoredDiagnosticCodes => [
    ...super.ignoredDiagnosticCodes,
    diag.unusedImport,
    ...extraIgnored,
  ];

  void _addMockPackages() {
    newPackage('flutter')
      ..addFile('lib/foundation.dart', '''
void debugPrint(String? message, {int? wrapWidth}) {}
void debugPrintSynchronously(String? message, {int? wrapWidth}) {}
void debugPrintThrottled(String? message, {int? wrapWidth}) {}
''')
      ..addFile('lib/widgets.dart', '''
class BuildContext {}
class Key {}
class Widget { const Widget({Key? key}); }
class StatelessWidget extends Widget { const StatelessWidget({super.key}); }
enum Axis { horizontal, vertical }
enum MainAxisSize { min, max }
class EdgeInsets {
  const EdgeInsets.all(double value);
  const EdgeInsets.only({double left = 0, double top = 0, double right = 0, double bottom = 0});
  const EdgeInsets.symmetric({double vertical = 0, double horizontal = 0});
}
class SizedBox extends Widget {
  const SizedBox({super.key, double? width, double? height, Widget? child});
  const SizedBox.shrink({super.key});
}
class Radius { const Radius.circular(double radius); }
class BorderRadius {
  BorderRadius.circular(double radius);
  const BorderRadius.all(Radius radius);
}
class SingleChildScrollView extends Widget {
  const SingleChildScrollView({super.key, Axis scrollDirection = Axis.vertical, Widget? child});
}
class SliverFillRemaining extends Widget {
  const SliverFillRemaining({super.key, bool hasScrollBody = true, Widget? child});
}
class Column extends Widget { const Column({super.key, MainAxisSize mainAxisSize = MainAxisSize.max, List<Widget> children = const []}); }
class Row extends Widget { const Row({super.key, List<Widget> children = const []}); }
class Padding extends Widget { const Padding({super.key, required EdgeInsets padding, Widget? child}); }
class Center extends Widget { const Center({super.key, Widget? child}); }
class BoxConstraints {
  const BoxConstraints({double minWidth = 0, double maxWidth = double.infinity, double minHeight = 0, double maxHeight = double.infinity});
}
class ConstrainedBox extends Widget {
  const ConstrainedBox({super.key, required BoxConstraints constraints, Widget? child});
}
class ListView extends Widget {
  const ListView({super.key, EdgeInsets? padding, List<Widget> children = const []});
  ListView.builder({super.key, required int itemCount, required Widget Function(BuildContext, int) itemBuilder});
  ListView.separated({super.key, required int itemCount, required Widget Function(BuildContext, int) itemBuilder, required Widget Function(BuildContext, int) separatorBuilder});
}
class ScrollNotification {}
class ScrollEndNotification extends ScrollNotification {}
class NotificationListener<T extends Object> extends Widget {
  const NotificationListener({super.key, bool Function(T)? onNotification, required Widget child});
}
enum TextOverflow { clip, fade, ellipsis, visible }
class Text extends Widget {
  const Text(String data, {super.key, TextStyle? style, int? maxLines, TextOverflow? overflow});
  const Text.rich(Object span, {super.key, TextStyle? style, int? maxLines, TextOverflow? overflow});
}
class Tooltip extends Widget {
  const Tooltip({super.key, required String message, Widget? child});
}
class FittedBox extends Widget {
  const FittedBox({super.key, Widget? child});
}
class AppOverflowTooltip extends Widget {
  const AppOverflowTooltip({super.key, required Text child});
}
class TextStyle {
  const TextStyle({double? fontSize});
  TextStyle copyWith({double? fontSize}) => const TextStyle();
}
abstract class Curve { const Curve(); }
class Cubic extends Curve { const Cubic(double a, double b, double c, double d); }
abstract final class Curves { static const Curve easeOut = Cubic(0, 0, 0.58, 1); }
class AnimatedContainer extends Widget {
  const AnimatedContainer({super.key, required Duration duration, Curve? curve, Widget? child});
}
class SnackBar extends Widget {
  const SnackBar({super.key, Duration duration = const Duration(seconds: 4), Widget? content});
}
''');

    newPackage('material_ui').addFile('lib/material_ui.dart', '''
import 'package:flutter/widgets.dart';
export 'package:flutter/widgets.dart';
class Color { const Color(int value); }
abstract final class Colors {
  static const Color red = Color(0xFFFF0000);
  static const Color transparent = Color(0x00000000);
}
class InputDecoration {
  const InputDecoration({String? labelText, String? hintText});
}
enum TextInputAction { none, done, next, search, newline }
class TextInputType {
  const TextInputType._();
  static const TextInputType text = TextInputType._();
  static const TextInputType emailAddress = TextInputType._();
  static const TextInputType number = TextInputType._();
  static const TextInputType phone = TextInputType._();
  static const TextInputType multiline = TextInputType._();
  const TextInputType.numberWithOptions({bool signed = false, bool decimal = false});
}
abstract class TextInputFormatter {}
class FilteringTextInputFormatter extends TextInputFormatter {
  static final TextInputFormatter digitsOnly = _DigitsFormatter();
}
class _DigitsFormatter extends TextInputFormatter {}
class TextFormField extends Widget {
  const TextFormField({
    super.key,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    InputDecoration? decoration,
    bool readOnly = false,
    void Function()? onTap,
  });
}
class Dialog extends Widget {
  const Dialog({super.key, Widget? child});
  const Dialog.fullscreen({super.key, Widget? child});
}
class AlertDialog extends Widget {
  const AlertDialog({super.key, Widget? title, Widget? content});
  const AlertDialog.adaptive({super.key, Widget? title, Widget? content});
}
class SimpleDialog extends Widget {
  const SimpleDialog({super.key, Widget? title});
}
class BottomSheet extends Widget {
  const BottomSheet({super.key, required Widget Function(BuildContext) builder});
}
class ScaffoldMessengerState {
  void hideCurrentSnackBar() {}
  void showSnackBar(SnackBar snackBar) {}
}
abstract final class ScaffoldMessenger {
  static ScaffoldMessengerState of(BuildContext context) => ScaffoldMessengerState();
  static ScaffoldMessengerState? maybeOf(BuildContext context) => null;
}
Future<T?> showModalBottomSheet<T>({required BuildContext context, required Widget Function(BuildContext) builder}) async => null;
Future<T?> showBottomSheet<T>({required BuildContext context, required Widget Function(BuildContext) builder}) async => null;
Future<T?> showDialog<T>({required BuildContext context, required Widget Function(BuildContext) builder}) async => null;
Future<T?> showAdaptiveDialog<T>({required BuildContext context, required Widget Function(BuildContext) builder}) async => null;
Future<T?> showGeneralDialog<T>({required BuildContext context, required Widget Function(BuildContext, Object, Object) pageBuilder}) async => null;
Future<void> showAboutDialog({required BuildContext context}) async {}
Future<DateTime?> showDatePicker({required BuildContext context}) async => null;
''');

    newPackage('go_router').addFile('lib/go_router.dart', '''
import 'package:flutter/widgets.dart';
extension GoRouterCtx on BuildContext {
  void go(String location) {}
  void push(String location) {}
  void goNamed(String name) {}
}
''');

    newPackage('get_it').addFile('lib/get_it.dart', 'class GetIt {}');
    newPackage('dio').addFile('lib/dio.dart', 'class Dio {}');
    newPackage('toastification').addFile('lib/toastification.dart', 'class ToastificationItem {}');
    newPackage('equatable').addFile('lib/equatable.dart', '''
abstract class Equatable {
  const Equatable();
  List<Object?> get props => const [];
}
''');
    newFile(
      '$testPackageRootPath/lib/core/logging/models/log_fields_convertible.dart',
      '''
abstract interface class LogFieldsConvertible {
  Map<String, Object?> toLogFields();
}
''',
    );
    newPackage('flutter_blueprint').addFile(
      'lib/core/widgets/inputs/app_text_form_field.dart',
      '''
import 'package:material_ui/material_ui.dart';

class AppTextFormField extends Widget {
  const AppTextFormField({
    super.key,
    String? hintText,
    String? labelText,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    String? errorText,
    bool readOnly = false,
    void Function()? onTap,
  });

  const AppTextFormField.search({
    super.key,
    String? hintText,
  });

  const AppTextFormField.compact({
    super.key,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  });
}
''',
    );
    newPackage('bloc').addFile('lib/bloc.dart', '''
import 'dart:async';

abstract class BlocBase<State> {
  BlocBase(State initialState);
  State get state => throw UnimplementedError();
  bool get isClosed => false;
  void emit(State state) {}
}
abstract class Cubit<State> extends BlocBase<State> {
  Cubit(super.initialState);
}
abstract class Emitter<State> {
  bool get isDone;
  void call(State state);
}
abstract class Bloc<Event, State> extends BlocBase<State> {
  Bloc(super.initialState);
  void on<E extends Event>(FutureOr<void> Function(E event, Emitter<State> emit) handler) {}
}
''');
    newFile('$testPackageRootPath/lib/core/bloc/safe_emit_mixin.dart', '''
import 'package:bloc/bloc.dart';
mixin SafeEmitMixin<S> on Cubit<S> {
  void safeEmit(S nextState) {
    if (isClosed) return;
    emit(nextState);
  }
}
''');
  }

  Future<void> init() async {
    rule = _ruleFactory();
    _addMockPackages();
    super.setUp();
  }

  Future<void> dispose() async {
    await super.tearDown();
  }
}

void main() {
  group('architecture_imports', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(ArchitectureImportsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags flutter import inside domain, core->features, and feature->feature', () async {
      harness.newFile('${harness.testPackageRootPath}/lib/features/auth/data/model.dart', '');
      harness.newFile('${harness.testPackageRootPath}/lib/features/kasir/domain/cart.dart', '');

      final domainFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/domain/entity.dart',
        '''
import 'package:flutter/widgets.dart';
import '../data/model.dart';
''',
      );
      await harness.assertDiagnosticsInFile(domainFile.path, [
        harness.lint(0, 38),
        harness.lint(39, 28),
      ]);

      final coreFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/bad.dart',
        '''
import 'package:test/features/auth/data/model.dart';
''',
      );
      await harness.assertDiagnosticsInFile(coreFile.path, [
        harness.lint(0, 52),
      ]);

      final crossFeatureFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/presentation/page.dart',
        '''
import 'package:test/features/kasir/domain/cart.dart';
''',
      );
      await harness.assertDiagnosticsInFile(crossFeatureFile.path, [
        harness.lint(0, 54),
      ]);
    });

    test('allows pure domain and same-feature imports', () async {
      harness.newFile('${harness.testPackageRootPath}/lib/core/failure.dart', '');
      harness.newFile('${harness.testPackageRootPath}/lib/features/auth/domain/user.dart', '');

      final domainRepo = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/domain/repo.dart',
        '''
import 'package:test/core/failure.dart';
import 'user.dart';
''',
      );
      await harness.assertNoDiagnosticsInFile(domainRepo.path);
    });
  });

  group('restricted_imports', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(RestrictedImportsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('blocks get_it, dio, and toastification outside allowed folders', () async {
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/presentation/login_page.dart',
        '''
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:toastification/toastification.dart';
''',
      );
      await harness.assertDiagnosticsInFile(badPage.path, [
        harness.lint(0, 36),
        harness.lint(37, 30),
        harness.lint(68, 52),
      ]);
    });

    test('allows get_it in DI/navigation, dio in core/network, and toastification in feedback/app.dart', () async {
      final goodAppDi = harness.newFile(
        '${harness.testPackageRootPath}/lib/di/injection.dart',
        "import 'package:get_it/get_it.dart';",
      );
      await harness.assertNoDiagnosticsInFile(goodAppDi.path);

      final goodDi = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/di/auth_module.dart',
        "import 'package:get_it/get_it.dart';",
      );
      await harness.assertNoDiagnosticsInFile(goodDi.path);

      final goodNet = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/network/api_client.dart',
        "import 'package:dio/dio.dart';",
      );
      await harness.assertNoDiagnosticsInFile(goodNet.path);

      final goodToast = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/feedback/app_toast.dart',
        "import 'package:toastification/toastification.dart';",
      );
      await harness.assertNoDiagnosticsInFile(goodToast.path);

      final goodApp = harness.newFile(
        '${harness.testPackageRootPath}/lib/app.dart',
        "import 'package:toastification/toastification.dart';",
      );
      await harness.assertNoDiagnosticsInFile(goodApp.path);
    });
  });

  group('hardcoded_ui_colors', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(HardcodedUiColorsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags Color(...) and Colors.red but allows Colors.transparent', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:material_ui/material_ui.dart';
const c1 = Color(0xFF112233);
const c2 = Colors.red;
const c3 = Colors.transparent;
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(58, 17),
        harness.lint(88, 10),
      ]);
    });
  });

  group('hardcoded_font_sizes', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(HardcodedFontSizesRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags TextStyle(fontSize:) and copyWith(fontSize:)', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
const s1 = TextStyle(fontSize: 16);
final s2 = const TextStyle().copyWith(fontSize: 14);
const s3 = TextStyle();
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(60, 12),
        harness.lint(113, 12),
      ]);
    });
  });

  group('spacing_tokens', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(SpacingTokensRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags non-zero raw numbers in EdgeInsets and spacer SizedBox', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
const e1 = EdgeInsets.all(16);
const e2 = EdgeInsets.all(0);
const s1 = SizedBox(height: 12);
const s2 = SizedBox(width: 100, child: SizedBox.shrink());
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(65, 2),
        harness.lint(120, 10),
      ]);
    });
  });

  group('radius_tokens', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(RadiusTokensRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags non-zero BorderRadius.circular and Radius.circular', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
final r1 = BorderRadius.circular(12);
const r2 = Radius.circular(8);
const r3 = Radius.circular(0);
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(50, 25),
        harness.lint(88, 18),
      ]);
    });
  });

  group('avoid_single_child_scroll_view_column', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(AvoidSingleChildScrollViewColumnRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags vertical SingleChildScrollView wrapping Column directly or via Padding', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
Widget bad1() => const SingleChildScrollView(child: Column());
Widget bad2() => const SingleChildScrollView(
  child: Padding(padding: EdgeInsets.all(0), child: Column()),
);
Widget goodList() => ListView(children: const []);
Widget goodHoriz() => const SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(),
);
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(56, 44),
        harness.lint(119, 93),
      ]);
    });
  });

  group('hardcoded_ui_strings', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(HardcodedUiStringsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags literal text with letters but allows symbols', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:material_ui/material_ui.dart';
Widget bad() => const Text('Simpan');
Widget badHint() => Text('Rp \${1000}');
Widget okSymbol() => const Text('/');
InputDecoration okInput() => const InputDecoration(labelText: 'Nama');
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(74, 8),
        harness.lint(110, 12),
        harness.lint(214, 17),
      ]);
    });
  });

  group('route_string_literals', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(RouteStringLiteralsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags raw string route arguments on context.go/push/goNamed', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
void nav(BuildContext context, String route) {
  context.go('/login');
  context.push('/detail');
  context.goNamed('home');
  context.go(route);
}
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(142, 8),
        harness.lint(168, 9),
        harness.lint(198, 6),
      ]);
    });
  });

  group('motion_tokens', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(MotionTokensRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags hardcoded motion Duration and Curves/Cubic in UI code but allows AppMotion, Duration.zero, and SnackBar', () async {
      harness.newFile(
        '${harness.testPackageRootPath}/lib/core/theme/app_motion.dart',
        '''
import 'package:flutter/widgets.dart';
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Curve standard = Cubic(0.2, 0, 0, 1);
}
''',
      );

      final content = '''
import 'package:flutter/widgets.dart';
import '../../../core/theme/app_motion.dart';
Widget badDuration() => const AnimatedContainer(duration: Duration(milliseconds: 200));
Widget badCurve() => const AnimatedContainer(duration: Duration.zero, curve: Curves.easeOut);
Widget badCubic() => const AnimatedContainer(duration: AppMotion.fast, curve: Cubic(0.1, 0.2, 0.3, 1.0));
Widget okToken() => const AnimatedContainer(duration: AppMotion.fast, curve: AppMotion.standard);
Widget okSnack() => const SnackBar(duration: Duration(seconds: 3));
''';

      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        content,
      );

      final d1 = 'duration: Duration(milliseconds: 200)';
      final c1 = 'Curves.easeOut';
      final c2 = 'Cubic(0.1, 0.2, 0.3, 1.0)';

      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(content.indexOf(d1), d1.length),
        harness.lint(content.indexOf(c1), c1.length),
        harness.lint(content.indexOf(c2), c2.length),
      ]);

      final coreFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/anim_ok.dart',
        '''
import 'package:flutter/widgets.dart';
Widget okInCore() => const AnimatedContainer(duration: Duration(milliseconds: 150), curve: Curves.easeOut);
''',
      );
      await harness.assertNoDiagnosticsInFile(coreFile.path);
    });
  });

  group('overflow_tooltip_text', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(OverflowTooltipTextRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags Text with maxLines or truncating overflow unless wrapped in AppOverflowTooltip, Tooltip, or FittedBox', () async {
      final content = '''
import 'package:flutter/widgets.dart';
Widget badMaxLines() => const Text('Produk', maxLines: 1);
Widget badOverflow() => const Text('Produk', overflow: TextOverflow.ellipsis);
Widget badBoth() => const Text('Produk', maxLines: 2, overflow: TextOverflow.fade);
Widget okPlain() => const Text('Produk');
Widget okVisible() => const Text('Produk', overflow: TextOverflow.visible);
Widget okWrapped() => const AppOverflowTooltip(child: Text('Produk', maxLines: 1, overflow: TextOverflow.ellipsis));
Widget okTooltip() => const Tooltip(message: 'Produk', child: Text('Produk', maxLines: 1));
Widget okFitted() => const FittedBox(child: Text('Produk', maxLines: 1));
''';

      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        content,
      );

      final bad1 = "const Text('Produk', maxLines: 1)";
      final bad2 = "const Text('Produk', overflow: TextOverflow.ellipsis)";
      final bad3 = "const Text('Produk', maxLines: 2, overflow: TextOverflow.fade)";

      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(content.indexOf(bad1), bad1.length),
        harness.lint(content.indexOf(bad2), bad2.length),
        harness.lint(content.indexOf(bad3), bad3.length),
      ]);

      final coreFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/button_ok.dart',
        '''
import 'package:flutter/widgets.dart';
Widget okInCore() => const Text('Simpan', maxLines: 1, overflow: TextOverflow.ellipsis);
''',
      );
      await harness.assertNoDiagnosticsInFile(coreFile.path);
    });
  });

  group('avoid_nested_scroll_column_or_width_wrapper', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(AvoidNestedScrollColumnOrWidthWrapperRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags single-Column ListView children and outer Center/ConstrainedBox around ListView', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/demo.dart',
        '''
import 'package:flutter/widgets.dart';
Widget badDirect() => ListView(children: const [Column()]);
Widget badWrapped() => ListView(
  children: [
    Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: Column())),
  ],
);
Widget badOuterCenter() => Center(
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 600),
    child: ListView(children: const []),
  ),
);
Widget badLocalVar() {
  final content = Padding(padding: const EdgeInsets.all(0), child: Column());
  return ListView(children: [Center(child: content)]);
}
Widget goodFlat() => ListView(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  children: const [SizedBox(height: 10), SizedBox(height: 20)],
);
Widget goodHeightConstrained() => ConstrainedBox(
  constraints: const BoxConstraints(maxHeight: 200),
  child: ListView(children: const []),
);
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(61, 36),
        harness.lint(122, 132),
        harness.lint(283, 128),
        harness.lint(523, 44),
      ]);
    });

    test('flags Column without MainAxisSize.min inside SliverFillRemaining(hasScrollBody: false)', () async {
      final uiFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/sliver_fill.dart',
        '''
import 'package:flutter/widgets.dart';
Widget badStretch() => const SliverFillRemaining(
  hasScrollBody: false,
  child: Center(child: Column()),
);
Widget goodHug() => const SliverFillRemaining(
  hasScrollBody: false,
  child: Center(child: Column(mainAxisSize: MainAxisSize.min)),
);
''',
      );
      await harness.assertDiagnosticsInFile(uiFile.path, [
        harness.lint(136, 8),
      ]);
    });
  });

  group('avoid_raw_logging_calls', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(
        AvoidRawLoggingCallsRule.new,
        extraIgnored: <DiagnosticCode>[diag.uriDoesNotExist],
      );
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags print, debugPrint, and dart:developer outside core/logging', () async {
      final badFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/demo_page.dart',
        '''
import 'dart:developer';
import 'package:flutter/foundation.dart';

void testFn() {
  print('hello');
  debugPrint('world');
}
''',
      );
      await harness.assertDiagnosticsInFile(badFile.path, [
        harness.lint(0, 24),
        harness.lint(86, 14),
        harness.lint(104, 19),
      ]);
    });

    test('allows raw logging inside lib/core/logging/', () async {
      final okFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/logging/log_printer.dart',
        '''
import 'dart:developer';
import 'package:flutter/foundation.dart';

void emit(String msg) {
  print(msg);
  debugPrint(msg);
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okFile.path);
    });
  });

  group('log_fields_convertible', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(LogFieldsConvertibleRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags Equatable entity and Bloc state missing LogFieldsConvertible', () async {
      final badEntity = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/domain/entity/user_entity.dart',
        '''
import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}
''',
      );
      await harness.assertDiagnosticsInFile(badEntity.path, [
        harness.lint(50, 10),
      ]);

      final badState = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/cubit/demo_state.dart',
        '''
import 'package:equatable/equatable.dart';

class DemoState extends Equatable {
  const DemoState();
}
''',
      );
      await harness.assertDiagnosticsInFile(badState.path, [
        harness.lint(50, 9),
      ]);
    });

    test('allows Equatable entity and Bloc event implementing LogFieldsConvertible', () async {
      final okEntity = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/domain/entity/sample_entity.dart',
        '''
import 'package:equatable/equatable.dart';
import 'package:test/core/logging/models/log_fields_convertible.dart';

class SampleEntity extends Equatable implements LogFieldsConvertible {
  const SampleEntity(this.id);
  final String id;

  @override
  Map<String, Object?> toLogFields() => {'id': id};
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okEntity.path);

      final okEvent = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/bloc/demo_event.dart',
        '''
import 'package:equatable/equatable.dart';
import 'package:test/core/logging/models/log_fields_convertible.dart';

sealed class DemoEvent extends Equatable implements LogFieldsConvertible {
  const DemoEvent();
}

final class DemoStarted extends DemoEvent {
  const DemoStarted();

  @override
  Map<String, Object?> toLogFields() => const {};
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okEvent.path);
    });
  });

  group('avoid_unsafe_emit_after_await', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(AvoidUnsafeEmitAfterAwaitRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags unguarded emit after await in Cubit and Bloc (including catch and .then)', () async {
      final badCubit = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/cubit/bad_cubit.dart',
        '''
import 'package:bloc/bloc.dart';

class BadCubit extends Cubit<int> {
  BadCubit() : super(0);

  Future<void> load() async {
    emit(1);
    try {
      await Future<void>.value();
      emit(2);
    } catch (_) {
      emit(-1);
    }
  }

  void fireAndForget() {
    Future<void>.value().then((_) => emit(3));
  }
}
''',
      );
      await harness.assertDiagnosticsInFile(badCubit.path, [
        harness.lint(189, 7),
        harness.lint(222, 8),
        harness.lint(305, 7),
      ]);

      final badBloc = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/bloc/bad_bloc.dart',
        '''
import 'package:bloc/bloc.dart';

class BadBloc extends Bloc<String, int> {
  BadBloc() : super(0) {
    on<String>((event, emit) async {
      await Future<void>.value();
      emit(1);
    });
  }
}
''',
      );
      await harness.assertDiagnosticsInFile(badBloc.path, [
        harness.lint(178, 7),
      ]);

      final multiAwait = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/cubit/multi_await_cubit.dart',
        '''
import 'package:bloc/bloc.dart';

class MultiAwaitCubit extends Cubit<int> {
  MultiAwaitCubit() : super(0);

  Future<void> run() async {
    await Future<void>.value();
    if (isClosed) return;
    await Future<void>.value();
    emit(2);
  }
}
''',
      );
      await harness.assertDiagnosticsInFile(multiAwait.path, [
        harness.lint(233, 7),
      ]);
    });

    test('allows safeEmit, isClosed guard, and Bloc emit.isDone guard', () async {
      final okCubit = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/cubit/ok_cubit.dart',
        '''
import 'package:bloc/bloc.dart';
import 'package:test/core/bloc/safe_emit_mixin.dart';

class OkCubit extends Cubit<int> with SafeEmitMixin<int> {
  OkCubit() : super(0);

  Future<void> loadWithSafeEmit() async {
    emit(1);
    try {
      await Future<void>.value();
      safeEmit(2);
    } catch (_) {
      safeEmit(-1);
    }
  }

  Future<void> loadWithGuard() async {
    await Future<void>.value();
    if (isClosed) return;
    emit(3);
  }
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okCubit.path);

      final okBloc = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/bloc/ok_bloc.dart',
        '''
import 'package:bloc/bloc.dart';

class OkBloc extends Bloc<String, int> {
  OkBloc() : super(0) {
    on<String>((event, emit) async {
      await Future<void>.value();
      if (emit.isDone || isClosed) return;
      emit(1);
    });
  }
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okBloc.path);
    });
  });

  group('avoid_raw_modals_and_snackbars', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(AvoidRawModalsAndSnackbarsRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags raw bottom sheet, dialog, and snackbar usages in features and navigation', () async {
      final badPageSource = '''
import 'package:material_ui/material_ui.dart';

void openModals(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => BottomSheet(builder: (_) => const SizedBox.shrink()),
  );
  showDialog<void>(
    context: context,
    builder: (_) => const AlertDialog(),
  );
  showGeneralDialog<void>(
    context: context,
    pageBuilder: (_, _, _) => const Dialog.fullscreen(),
  );
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('hi')));
}
''';
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/bad_page.dart',
        badPageSource,
      );
      final expected = [
        for (final needle in <String>[
          'showModalBottomSheet<void>(\n    context: context,\n    builder: (_) => BottomSheet(builder: (_) => const SizedBox.shrink()),\n  )',
          'BottomSheet(builder: (_) => const SizedBox.shrink())',
          'showDialog<void>(\n    context: context,\n    builder: (_) => const AlertDialog(),\n  )',
          'const AlertDialog()',
          'showGeneralDialog<void>(\n    context: context,\n    pageBuilder: (_, _, _) => const Dialog.fullscreen(),\n  )',
          'const Dialog.fullscreen()',
          'ScaffoldMessenger.of(context)',
          '..hideCurrentSnackBar()',
          "..showSnackBar(const SnackBar(content: Text('hi')))",
          "const SnackBar(content: Text('hi'))",
        ])
          harness.lint(badPageSource.indexOf(needle), needle.length),
      ];
      await harness.assertDiagnosticsInFile(badPage.path, expected);

      final badNavSource = '''
import 'package:material_ui/material_ui.dart';

void notify(BuildContext context) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('nav')));
}
''';
      final badNav = harness.newFile(
        '${harness.testPackageRootPath}/lib/navigation/pages/bad_nav.dart',
        badNavSource,
      );
      await harness.assertDiagnosticsInFile(badNav.path, [
        harness.lint(
          badNavSource.indexOf('ScaffoldMessenger.maybeOf(context)'),
          'ScaffoldMessenger.maybeOf(context)'.length,
        ),
        harness.lint(
          badNavSource.indexOf(
            "ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('nav')))",
          ),
          "ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('nav')))"
              .length,
        ),
        harness.lint(
          badNavSource.indexOf("const SnackBar(content: Text('nav'))"),
          "const SnackBar(content: Text('nav'))".length,
        ),
      ]);
    });

    test('allows raw modal inside lib/core/widgets/ but forbids raw SnackBar even in core/widgets', () async {
      final coreOverlay = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/overlays/app_dialog.dart',
        '''
import 'package:material_ui/material_ui.dart';

Future<void> showAppDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    pageBuilder: (_, _, _) => const Dialog(),
  );
}
''',
      );
      await harness.assertNoDiagnosticsInFile(coreOverlay.path);

      final badCoreSnackSource = '''
import 'package:material_ui/material_ui.dart';

void notify(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('core')));
}
''';
      final badCoreSnack = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/feedback/legacy_snack.dart',
        badCoreSnackSource,
      );
      await harness.assertDiagnosticsInFile(badCoreSnack.path, [
        harness.lint(
          badCoreSnackSource.indexOf('ScaffoldMessenger.of(context)'),
          'ScaffoldMessenger.of(context)'.length,
        ),
        harness.lint(
          badCoreSnackSource.indexOf(
            "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('core')))",
          ),
          "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('core')))"
              .length,
        ),
        harness.lint(
          badCoreSnackSource.indexOf("const SnackBar(content: Text('core'))"),
          "const SnackBar(content: Text('core'))".length,
        ),
      ]);

      final okFeature = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/ok_page.dart',
        '''
import 'package:material_ui/material_ui.dart';

Future<void> pickDate(BuildContext context) async {
  await showDatePicker(context: context);
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okFeature.path);
    });
  });

  group('text_field_input_action', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(TextFieldInputActionRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags editable fields missing explicit textInputAction in features and navigation', () async {
      final badPageSource = '''
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';

Widget buildFields() {
  return Column(
    children: <Widget>[
      AppTextFormField(hintText: 'a'),
      AppTextFormField(hintText: 'b', textInputAction: null),
      TextFormField(),
    ],
  );
}
''';
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/bad_form.dart',
        badPageSource,
      );
      await harness.assertDiagnosticsInFile(badPage.path, [
        for (final needle in <String>[
          "AppTextFormField(hintText: 'a')",
          "AppTextFormField(hintText: 'b', textInputAction: null)",
          'TextFormField()',
        ])
          harness.lint(badPageSource.indexOf(needle), needle.length),
      ]);
    });

    test('allows explicit textInputAction, search/compact variants, readOnly/onTap pickers, and core widgets', () async {
      final okPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/ok_form.dart',
        '''
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';

Widget buildFields(void Function()? onPick) {
  return Column(
    children: <Widget>[
      AppTextFormField(textInputAction: TextInputAction.next),
      TextFormField(textInputAction: TextInputAction.done),
      const AppTextFormField.search(hintText: 'Search'),
      const AppTextFormField.compact(),
      const AppTextFormField(readOnly: true),
      AppTextFormField(readOnly: true, onTap: onPick),
      AppTextFormField(onTap: onPick),
    ],
  );
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okPage.path);

      final okCore = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/widgets/inputs/sample.dart',
        '''
import 'package:material_ui/material_ui.dart';

Widget buildRaw() => const TextFormField();
''',
      );
      await harness.assertNoDiagnosticsInFile(okCore.path);
    });
  });

  group('numeric_input_validation', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(NumericInputValidationRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags numeric or phone inputs missing inputFormatters or validation', () async {
      final badPageSource = '''
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';

Widget buildNumeric(String? err) {
  return Column(
    children: <Widget>[
      AppTextFormField(keyboardType: TextInputType.phone),
      AppTextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
      ),
      AppTextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: const <TextInputFormatter>[],
        validator: (_) => null,
      ),
      TextFormField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (_) => null,
      ),
    ],
  );
}
''';
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/bad_numeric.dart',
        badPageSource,
      );
      final missingFormattersAndVal =
          'AppTextFormField(keyboardType: TextInputType.phone)';
      final missingValidator = '''AppTextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
      )''';
      final emptyFormatters = '''AppTextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: const <TextInputFormatter>[],
        validator: (_) => null,
      )''';
      final missingFormattersOptions = '''TextFormField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (_) => null,
      )''';

      await harness.assertDiagnosticsInFile(badPage.path, [
        harness.lint(
          badPageSource.indexOf(missingFormattersAndVal),
          missingFormattersAndVal.length,
        ),
        harness.lint(
          badPageSource.indexOf(missingValidator),
          missingValidator.length,
        ),
        harness.lint(
          badPageSource.indexOf(emptyFormatters),
          emptyFormatters.length,
        ),
        harness.lint(
          badPageSource.indexOf(missingFormattersOptions),
          missingFormattersOptions.length,
        ),
      ]);
    });

    test('allows validated numeric/phone fields, non-numeric keyboards, compact fields, and pickers', () async {
      final okPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/demo/presentation/pages/ok_numeric.dart',
        '''
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blueprint/core/widgets/inputs/app_text_form_field.dart';

Widget buildOk(String? phoneError) {
  return Column(
    children: <Widget>[
      AppTextFormField(
        keyboardType: TextInputType.phone,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
        errorText: phoneError,
      ),
      AppTextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
        validator: (_) => null,
      ),
      AppTextFormField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
        validator: (_) => null,
      ),
      AppTextFormField(keyboardType: TextInputType.emailAddress),
      const AppTextFormField.compact(keyboardType: TextInputType.number),
      const AppTextFormField(readOnly: true, keyboardType: TextInputType.number),
    ],
  );
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okPage.path);
    });
  });

  group('prefer_app_paged_list_view', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(PreferAppPagedListViewRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('warns on manual NotificationListener<ScrollNotification> and paging ListView.builder', () async {
      final scrollListenerExpr = '''NotificationListener<ScrollNotification>(
        onNotification: (_) => false,
        child: const SizedBox.shrink(),
      )''';
      final manualBuilderExpr = '''ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          if (hasMore && !isLoadingMore) loadMore();
          return const SizedBox.shrink();
        },
      )''';
      final source = '''
import 'package:material_ui/material_ui.dart';

Widget buildBad(bool hasMore, bool isLoadingMore, void Function() loadMore) {
  return Column(
    children: <Widget>[
      $scrollListenerExpr,
      $manualBuilderExpr,
    ],
  );
}
''';
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/reports/presentation/pages/bad_paged.dart',
        source,
      );

      await harness.assertDiagnosticsInFile(badPage.path, [
        harness.lint(
          source.indexOf(scrollListenerExpr),
          scrollListenerExpr.length,
        ),
        harness.lint(
          source.indexOf(manualBuilderExpr),
          manualBuilderExpr.length,
        ),
      ]);
    });

    test('allows plain ListView.builder without paging flags', () async {
      final okPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/reports/presentation/pages/ok_paged.dart',
        '''
import 'package:material_ui/material_ui.dart';

Widget buildOk() {
  return ListView.builder(
    itemCount: 5,
    itemBuilder: (context, index) => const SizedBox.shrink(),
  );
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okPage.path);
    });
  });

  group('prefer_api_envelope', () {
    late _RuleHarness harness;

    setUp(() async {
      harness = _RuleHarness(PreferApiEnvelopeRule.new);
      await harness.init();
    });

    tearDown(() => harness.dispose());

    test('flags duplicated _unwrap/_asMap helpers and raw data indexing in datasources', () async {
      const unwrapName = '_unwrap';
      const asMapName = '_asMap';
      const rawIndex = "body['data']";
      final source = '''
class FooRemoteDatasource {
  dynamic $unwrapName(Map<String, dynamic> body) => $rawIndex;
  Map<String, dynamic> $asMapName(Object? raw) => <String, dynamic>{};
}
''';
      final badFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/foo/data/datasource/foo_remote_datasource.dart',
        source,
      );

      await harness.assertDiagnosticsInFile(badFile.path, [
        harness.lint(source.indexOf(unwrapName), unwrapName.length),
        harness.lint(source.indexOf(rawIndex), rawIndex.length),
        harness.lint(source.indexOf(asMapName), asMapName.length),
      ]);
    });

    test('allows raw data indexing inside lib/core/network/api_envelope.dart', () async {
      final okFile = harness.newFile(
        '${harness.testPackageRootPath}/lib/core/network/api_envelope.dart',
        '''
abstract final class ApiEnvelope {
  static dynamic unwrap(Map<String, dynamic> body) => body['data'];
}
''',
      );
      await harness.assertNoDiagnosticsInFile(okFile.path);
    });
  });
}
