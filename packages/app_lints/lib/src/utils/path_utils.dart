import 'package:analyzer/analysis_rule/rule_context.dart';

/// Extracts the normalized project-relative path starting at `lib/` (e.g.
/// `lib/features/example/presentation/pages/example_page.dart`), or `null` if the
/// file is outside `lib/` or inside generated directories.
String? relativeLibPath(RuleContext context) {
  final raw = (context.currentUnit ?? context.definingUnit).file.path;

  final normalized = raw.replaceAll('\\', '/');
  final idx = normalized.lastIndexOf('/lib/');
  if (idx == -1) return null;

  final rel = normalized.substring(idx + 1);
  if (rel.startsWith('lib/l10n/gen/') || rel.startsWith('lib/core/generated/')) {
    return null;
  }
  return rel;
}

/// True when [relPath] is inside `lib/features/**` or `lib/navigation/**`.
bool isUiScopedPath(String? relPath) {
  if (relPath == null) return false;
  return relPath.startsWith('lib/features/') ||
      relPath.startsWith('lib/navigation/');
}

/// Extracts the feature name if [relPath] is inside `lib/features/<feature>/`.
String? featureNameFromPath(String relPath) {
  const prefix = 'lib/features/';
  if (!relPath.startsWith(prefix)) return null;
  final rest = relPath.substring(prefix.length);
  final slash = rest.indexOf('/');
  if (slash <= 0) return null;
  return rest.substring(0, slash);
}

/// Resolves an import [uri] (package or relative) into a normalized `lib/...`
/// path when it points to the current package, or `null` for external packages.
String? resolveInternalLibImport({
  required String uri,
  required String currentRelPath,
  String? packageName,
}) {
  if (uri.startsWith('dart:')) return null;
  if (uri.startsWith('package:')) {
    final slash = uri.indexOf('/');
    if (slash == -1) return null;
    final pkg = uri.substring('package:'.length, slash);
    if (packageName != null && pkg != packageName) return null;
    return 'lib/${uri.substring(slash + 1)}';
  }

  // Relative import resolved against current directory under lib/.
  final parts = currentRelPath.split('/')..removeLast();
  for (final segment in uri.split('/')) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(segment);
    }
  }
  final resolved = parts.join('/');
  return resolved.startsWith('lib/') ? resolved : null;
}
