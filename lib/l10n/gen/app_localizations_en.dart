// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Blueprint';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSave => 'Save';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonSearchHint => 'Search...';

  @override
  String get commonSearchEmpty => 'No matching results';

  @override
  String get commonLoadingMessage => 'Please wait...';

  @override
  String get paginationLoadingMore => 'Loading more items...';

  @override
  String get paginationLoadMoreFailed =>
      'Could not load more items. Please try again.';

  @override
  String get paginationEndOfList => 'All items have been displayed';

  @override
  String appVersionLabel({
    required String appName,
    required String version,
    required String buildNumber,
  }) {
    return '$appName v$version ($buildNumber)';
  }

  @override
  String appVersionLabelWithFlavor({
    required String appName,
    required String version,
    required String buildNumber,
    required String flavor,
  }) {
    return '$appName v$version ($buildNumber) · $flavor';
  }

  @override
  String get exitAppTitle => 'Exit application?';

  @override
  String exitAppMessage({required String appName}) {
    return 'Are you sure you want to leave $appName?';
  }

  @override
  String get exitAppCancel => 'Stay';

  @override
  String get exitAppConfirm => 'Exit';

  @override
  String get inputShowPasswordTooltip => 'Show password';

  @override
  String get inputHidePasswordTooltip => 'Hide password';

  @override
  String get errorTitleFriendly => 'Something needs attention';

  @override
  String errorCodeLabel({required String code}) {
    return 'Code: $code';
  }

  @override
  String get errorNetwork =>
      'Internet connection seems unstable. Please check your network and try again.';

  @override
  String get errorTimeout =>
      'The server took too long to respond. Please try again in a moment.';

  @override
  String get errorConnectionTimeout =>
      'Could not connect to the server in time. Please check your connection and try again.';

  @override
  String get errorSendTimeout =>
      'Sending your request took too long. Please check your connection and try again.';

  @override
  String get errorReceiveTimeout =>
      'The server took too long to reply. Please try again in a moment.';

  @override
  String get errorBadCertificate =>
      'A secure connection could not be verified. Please try again on a trusted network.';

  @override
  String get errorCancelled => 'The request was cancelled.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again to continue.';

  @override
  String get errorForbidden =>
      'You do not have permission to perform this action.';

  @override
  String get errorNotFound => 'The requested resource could not be found.';

  @override
  String get errorServer =>
      'Our server is currently busy. Please try again shortly.';

  @override
  String get errorDataFormat =>
      'Server data format could not be read properly. Please try again or contact support if this persists.';

  @override
  String get errorUnexpected =>
      'We couldn\'t complete this request right now. Please try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navExample => 'Architecture';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeHeroTitle => 'Flutter Blueprint';

  @override
  String homeHeroSubtitle({required String env}) {
    return 'Environment: $env';
  }

  @override
  String get homeSegmentShowcase => 'Showcase';

  @override
  String get homeSegmentLayout => 'Layout Guide';

  @override
  String get homeSearchHint => 'Search components or tokens...';

  @override
  String get homeCounterLabel => 'Interactive Counter';

  @override
  String get homeQuantityLabel => 'Sample Stepper';

  @override
  String get homeOverflowSample =>
      'This is a deliberately long label demonstrating AppOverflowTooltip hover and long-press truncation fallback.';

  @override
  String get homeStickyCta => 'Open Architecture Demo';

  @override
  String get homeLayoutSectionTitle => 'Edge-to-Edge & Adaptive Structure';

  @override
  String get homeLayoutSectionBody =>
      'Background gradients bleed edge-to-edge behind system bars while content respects inner SafeArea, AppBreakpoints.readableMaxWidth, and adaptive NavigationBar / NavigationRail.';

  @override
  String get examplePageTitle => 'Architecture Demo';

  @override
  String get exampleLoadSuccess => 'Load Sample Data';

  @override
  String get exampleLoadError => 'Simulate API Error';

  @override
  String get exampleSimulateSchemaError => 'Simulate Schema Drift';

  @override
  String get exampleShowSnackBar => 'Test Error SnackBar';

  @override
  String get exampleEmptyHint =>
      'Tap an action above to preview Cubit, Repository, and friendly Error UI.';

  @override
  String exampleItemValue({required String value}) {
    return '$value';
  }

  @override
  String get settingsTitle => 'Appearance & Locale';

  @override
  String get settingsThemeToggle => 'Switch Theme';

  @override
  String get settingsLocaleToggle => 'Switch Language';

  @override
  String settingsPlaceholderSubtitle({required String tab}) {
    return '$tab utilities and preferences live here.';
  }

  @override
  String get settingsOpenShowcase => 'Back to Showcase';
}
