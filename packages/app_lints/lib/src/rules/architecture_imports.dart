import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Enforces Clean Architecture layer & feature boundaries:
/// - `features/*/domain/**` must remain pure Dart (no Flutter, Dio, GetIt, GoRouter, Bloc, or `data`/`presentation`/`di`).
/// - `core/**` must not import `features/**` or `navigation/**`.
/// - `features/<f>/**` must not import `features/<other>/**`.
class ArchitectureImportsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'architecture_imports',
    'Import violates Clean Architecture layer or feature boundaries ({0}).',
    correctionMessage:
        'Move shared contracts to lib/core/ or keep domain/ pure Dart.',
    severity: DiagnosticSeverity.ERROR,
  );

  ArchitectureImportsRule()
    : super(
        name: 'architecture_imports',
        description:
            'Enforces domain purity, no core->features, and no feature->feature imports.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (relPath == null) return;

    final libUri = context.libraryElement?.uri;
    final packageName =
        libUri != null &&
            libUri.isScheme('package') &&
            libUri.pathSegments.isNotEmpty
        ? libUri.pathSegments.first
        : context.package?.root.shortName;
    registry.addImportDirective(
      this,
      _Visitor(this, relPath: relPath, packageName: packageName),
    );
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, {required this.relPath, required this.packageName});

  final ArchitectureImportsRule rule;
  final String relPath;
  final String? packageName;

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    if (uri == null || uri.isEmpty) return;

    final currentFeature = featureNameFromPath(relPath);
    final isDomain =
        currentFeature != null &&
        relPath.startsWith('lib/features/$currentFeature/domain/');

    if (isDomain) {
      const forbiddenDomainPackages = <String>[
        'package:flutter/',
        'package:material_ui/',
        'package:dio/',
        'package:get_it/',
        'package:go_router/',
        'package:flutter_bloc/',
        'package:bloc/',
      ];
      for (final prefix in forbiddenDomainPackages) {
        if (uri.startsWith(prefix)) {
          rule.reportAtNode(node, arguments: <Object>['domain purity: $uri']);
          return;
        }
      }
    }

    final internalPath = resolveInternalLibImport(
      uri: uri,
      currentRelPath: relPath,
      packageName: packageName,
    );
    if (internalPath == null) return;

    if (isDomain) {
      if (internalPath.startsWith('lib/navigation/') ||
          internalPath.contains('/data/') ||
          internalPath.contains('/presentation/') ||
          internalPath.contains('/di/')) {
        rule.reportAtNode(
          node,
          arguments: <Object>['domain cannot import $internalPath'],
        );
        return;
      }
    }

    if (relPath.startsWith('lib/core/') &&
        (internalPath.startsWith('lib/features/') ||
            internalPath.startsWith('lib/navigation/'))) {
      rule.reportAtNode(
        node,
        arguments: <Object>['core cannot depend on $internalPath'],
      );
      return;
    }

    final targetFeature = featureNameFromPath(internalPath);
    if (currentFeature != null &&
        targetFeature != null &&
        targetFeature != currentFeature) {
      rule.reportAtNode(
        node,
        arguments: <Object>[
          'feature "$currentFeature" cannot import feature "$targetFeature"',
        ],
      );
    }
  }
}
