import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' // ignore: implementation_imports
    as diag;
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/rules/architecture_imports.dart';
import 'package:app_lints/src/rules/avoid_single_child_scroll_view_column.dart';
import 'package:app_lints/src/rules/hardcoded_font_sizes.dart';
import 'package:app_lints/src/rules/hardcoded_ui_colors.dart';
import 'package:app_lints/src/rules/hardcoded_ui_strings.dart';
import 'package:app_lints/src/rules/motion_tokens.dart';
import 'package:app_lints/src/rules/overflow_tooltip_text.dart';
import 'package:app_lints/src/rules/radius_tokens.dart';
import 'package:app_lints/src/rules/restricted_imports.dart';
import 'package:app_lints/src/rules/route_string_literals.dart';
import 'package:app_lints/src/rules/spacing_tokens.dart';
import 'package:test/test.dart';

class _RuleHarness extends AnalysisRuleTest {
  _RuleHarness(this._ruleFactory);

  final AbstractAnalysisRule Function() _ruleFactory;

  @override
  List<DiagnosticCode> get ignoredDiagnosticCodes => [
    ...super.ignoredDiagnosticCodes,
    diag.unusedImport,
  ];

  void _addMockPackages() {
    newPackage('flutter').addFile('lib/widgets.dart', '''
class BuildContext {}
class Key {}
class Widget { const Widget({Key? key}); }
class StatelessWidget extends Widget { const StatelessWidget({super.key}); }
enum Axis { horizontal, vertical }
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
class Column extends Widget { const Column({super.key, List<Widget> children = const []}); }
class Row extends Widget { const Row({super.key, List<Widget> children = const []}); }
class Padding extends Widget { const Padding({super.key, required EdgeInsets padding, Widget? child}); }
class Center extends Widget { const Center({super.key, Widget? child}); }
class ListView extends Widget { const ListView({super.key, List<Widget> children = const []}); }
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
export 'package:flutter/widgets.dart';
class Color { const Color(int value); }
abstract final class Colors {
  static const Color red = Color(0xFFFF0000);
  static const Color transparent = Color(0x00000000);
}
class InputDecoration {
  const InputDecoration({String? labelText, String? hintText});
}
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

    test('blocks get_it and dio outside allowed folders', () async {
      final badPage = harness.newFile(
        '${harness.testPackageRootPath}/lib/features/auth/presentation/login_page.dart',
        '''
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
''',
      );
      await harness.assertDiagnosticsInFile(badPage.path, [
        harness.lint(0, 36),
        harness.lint(37, 30),
      ]);
    });

    test('allows get_it in DI/navigation and dio in core/network', () async {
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
}
