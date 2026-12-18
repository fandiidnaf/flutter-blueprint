/// Validates email syntax according to practical RFC 5321/5322 bounds without
/// catastrophic backtracking regexes.
abstract final class EmailValidator {
  static const int _maxEmailLength = 254;
  static const int _maxLocalLength = 64;
  static const int _maxDomainLabelLength = 63;

  static final RegExp _localPartPattern = RegExp(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*$",
  );
  static final RegExp _domainLabelPattern = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?$',
  );
  static final RegExp _tldPattern = RegExp(r'^[A-Za-z]{2,}$');

  /// Returns `true` when [raw] (trimmed) is a syntactically valid email address
  /// with a valid domain and at least a 2-letter TLD.
  static bool isValid(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.length > _maxEmailLength ||
        trimmed.contains(RegExp(r'\s'))) {
      return false;
    }

    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 0 || atIndex != trimmed.lastIndexOf('@')) {
      return false;
    }

    final local = trimmed.substring(0, atIndex);
    final domain = trimmed.substring(atIndex + 1);
    if (local.length > _maxLocalLength || !_localPartPattern.hasMatch(local)) {
      return false;
    }

    final labels = domain.split('.');
    if (labels.length < 2) return false;
    for (final label in labels) {
      if (label.isEmpty ||
          label.length > _maxDomainLabelLength ||
          !_domainLabelPattern.hasMatch(label)) {
        return false;
      }
    }

    return _tldPattern.hasMatch(labels.last);
  }
}
