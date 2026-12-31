import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/ast_utils.dart';
import 'package:app_lints/src/utils/path_utils.dart';

/// Warns when `lib/features/**` or `lib/navigation/**` implements ad-hoc
/// infinite scrolling with `NotificationListener<ScrollNotification>` or
/// `ListView.builder` referencing pagination flags (`isLoadingMore`, `hasMore`,
/// `loadMore`) instead of reusing `AppPagedListView` / `SliverPagedFooter`.
class PreferAppPagedListViewRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'prefer_app_paged_list_view',
    'Avoid manual infinite-scroll wiring in features; reuse AppPagedListView or SliverPagedFooter.',
    correctionMessage:
        'Use AppPagedListView<T> with AppPagingState<T> (or SliverPagedFooter for CustomScrollView/GridView) from lib/core/widgets/pagination/.',
    severity: DiagnosticSeverity.WARNING,
  );

  PreferAppPagedListViewRule()
    : super(
        name: 'prefer_app_paged_list_view',
        description:
            'Encourages reusing AppPagedListView / SliverPagedFooter instead of ad-hoc pagination wiring.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final relPath = relativeLibPath(context);
    if (!isUiScopedPath(relPath)) return;

    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final PreferAppPagedListViewRule rule;

  static const Set<String> _pagingIdentifiers = <String>{
    'isLoadingMore',
    'hasMore',
    'loadMore',
    'onLoadMore',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    final ctorName = node.constructorName.name?.name;

    if (typeName == 'NotificationListener') {
      final typeArgs = node.constructorName.type.typeArguments?.arguments;
      if (typeArgs != null && typeArgs.isNotEmpty) {
        final argText = typeArgs.first.toSource();
        if (argText == 'ScrollNotification' ||
            argText == 'ScrollEndNotification' ||
            argText == 'ScrollUpdateNotification') {
          rule.reportAtNode(node);
          return;
        }
      }
      return;
    }

    if (typeName == 'ListView' &&
        (ctorName == 'builder' || ctorName == 'separated')) {
      final itemBuilderArg = findNamedArgument(node.argumentList, 'itemBuilder');
      if (itemBuilderArg == null) return;
      final finder = _PagingIdentifierFinder(_pagingIdentifiers);
      itemBuilderArg.argumentExpression.accept(finder);
      if (finder.found) {
        rule.reportAtNode(node);
      }
    }
  }
}

class _PagingIdentifierFinder extends RecursiveAstVisitor<void> {
  _PagingIdentifierFinder(this.targets);

  final Set<String> targets;
  bool found = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (targets.contains(node.name)) {
      found = true;
      return;
    }
    super.visitSimpleIdentifier(node);
  }
}
