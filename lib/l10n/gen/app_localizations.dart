import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// Primary application title
  ///
  /// In en, this message translates to:
  /// **'Flutter Blueprint'**
  String get appTitle;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Close button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Save action label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Reset action label
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// Default search field hint
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get commonSearchHint;

  /// Empty state text for searchable selection lists
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get commonSearchEmpty;

  /// Default message shown inside blocking loading dialogs
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get commonLoadingMessage;

  /// Footer status text while fetching the next page
  ///
  /// In en, this message translates to:
  /// **'Loading more items...'**
  String get paginationLoadingMore;

  /// Fallback footer message when loading the next page fails
  ///
  /// In en, this message translates to:
  /// **'Could not load more items. Please try again.'**
  String get paginationLoadMoreFailed;

  /// Footer caption shown when no more pages are available
  ///
  /// In en, this message translates to:
  /// **'All items have been displayed'**
  String get paginationEndOfList;

  /// App version footer label on production builds
  ///
  /// In en, this message translates to:
  /// **'{appName} v{version} ({buildNumber})'**
  String appVersionLabel({
    required String appName,
    required String version,
    required String buildNumber,
  });

  /// App version footer label on non-production builds
  ///
  /// In en, this message translates to:
  /// **'{appName} v{version} ({buildNumber}) · {flavor}'**
  String appVersionLabelWithFlavor({
    required String appName,
    required String version,
    required String buildNumber,
    required String flavor,
  });

  /// Heading for the app exit confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Exit application?'**
  String get exitAppTitle;

  /// Confirmation message for leaving the app
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave {appName}?'**
  String exitAppMessage({required String appName});

  /// Cancel button label on exit confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get exitAppCancel;

  /// Confirm button label on exit confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitAppConfirm;

  /// Tooltip to reveal obscured input text
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get inputShowPasswordTooltip;

  /// Tooltip to obscure visible input text
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get inputHidePasswordTooltip;

  /// Friendly error view heading
  ///
  /// In en, this message translates to:
  /// **'Something needs attention'**
  String get errorTitleFriendly;

  /// Short reference code label for support
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String errorCodeLabel({required String code});

  /// Friendly network connectivity error message
  ///
  /// In en, this message translates to:
  /// **'Internet connection seems unstable. Please check your network and try again.'**
  String get errorNetwork;

  /// Friendly request timeout error message
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond. Please try again in a moment.'**
  String get errorTimeout;

  /// Friendly connection timeout error message
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server in time. Please check your connection and try again.'**
  String get errorConnectionTimeout;

  /// Friendly send timeout error message
  ///
  /// In en, this message translates to:
  /// **'Sending your request took too long. Please check your connection and try again.'**
  String get errorSendTimeout;

  /// Friendly receive timeout error message
  ///
  /// In en, this message translates to:
  /// **'The server took too long to reply. Please try again in a moment.'**
  String get errorReceiveTimeout;

  /// Friendly TLS certificate verification error message
  ///
  /// In en, this message translates to:
  /// **'A secure connection could not be verified. Please try again on a trusted network.'**
  String get errorBadCertificate;

  /// Friendly cancelled request message
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errorCancelled;

  /// Friendly unauthorized session error message
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again to continue.'**
  String get errorUnauthorized;

  /// Friendly forbidden error message
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorForbidden;

  /// Friendly not-found error message
  ///
  /// In en, this message translates to:
  /// **'The requested resource could not be found.'**
  String get errorNotFound;

  /// Friendly server error message
  ///
  /// In en, this message translates to:
  /// **'Our server is currently busy. Please try again shortly.'**
  String get errorServer;

  /// Friendly schema/parse mismatch error message
  ///
  /// In en, this message translates to:
  /// **'Server data format could not be read properly. Please try again or contact support if this persists.'**
  String get errorDataFormat;

  /// Friendly fallback unexpected error message
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete this request right now. Please try again.'**
  String get errorUnexpected;

  /// Home shell tab label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Architecture example shell tab label
  ///
  /// In en, this message translates to:
  /// **'Architecture'**
  String get navExample;

  /// Settings shell tab label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Layout showcase header title
  ///
  /// In en, this message translates to:
  /// **'Flutter Blueprint'**
  String get homeHeroTitle;

  /// Active environment label on showcase header
  ///
  /// In en, this message translates to:
  /// **'Environment: {env}'**
  String homeHeroSubtitle({required String env});

  /// Segmented tab label for UI components showcase
  ///
  /// In en, this message translates to:
  /// **'Showcase'**
  String get homeSegmentShowcase;

  /// Segmented tab label for layout structure guide
  ///
  /// In en, this message translates to:
  /// **'Layout Guide'**
  String get homeSegmentLayout;

  /// Search input placeholder in home showcase
  ///
  /// In en, this message translates to:
  /// **'Search components or tokens...'**
  String get homeSearchHint;

  /// Label above animated counter showcase
  ///
  /// In en, this message translates to:
  /// **'Interactive Counter'**
  String get homeCounterLabel;

  /// Label above quantity stepper showcase
  ///
  /// In en, this message translates to:
  /// **'Sample Stepper'**
  String get homeQuantityLabel;

  /// Sample long text for AppOverflowTooltip showcase
  ///
  /// In en, this message translates to:
  /// **'This is a deliberately long label demonstrating AppOverflowTooltip hover and long-press truncation fallback.'**
  String get homeOverflowSample;

  /// Sticky bottom bar CTA button label
  ///
  /// In en, this message translates to:
  /// **'Open Architecture Demo'**
  String get homeStickyCta;

  /// Heading for layout reference tab
  ///
  /// In en, this message translates to:
  /// **'Edge-to-Edge & Adaptive Structure'**
  String get homeLayoutSectionTitle;

  /// Explanation of layout conventions in blueprint
  ///
  /// In en, this message translates to:
  /// **'Background gradients bleed edge-to-edge behind system bars while content respects inner SafeArea, AppBreakpoints.readableMaxWidth, and adaptive NavigationBar / NavigationRail.'**
  String get homeLayoutSectionBody;

  /// Title of the Clean Architecture example page
  ///
  /// In en, this message translates to:
  /// **'Architecture Demo'**
  String get examplePageTitle;

  /// Trigger sample data load
  ///
  /// In en, this message translates to:
  /// **'Load Sample Data'**
  String get exampleLoadSuccess;

  /// Trigger friendly API error state
  ///
  /// In en, this message translates to:
  /// **'Simulate API Error'**
  String get exampleLoadError;

  /// Trigger DATA_FORMAT schema mismatch error
  ///
  /// In en, this message translates to:
  /// **'Simulate Schema Drift'**
  String get exampleSimulateSchemaError;

  /// Trigger AppErrorView SnackBar
  ///
  /// In en, this message translates to:
  /// **'Test Error SnackBar'**
  String get exampleShowSnackBar;

  /// Initial empty state hint on example page
  ///
  /// In en, this message translates to:
  /// **'Tap an action above to preview Cubit, Repository, and friendly Error UI.'**
  String get exampleEmptyHint;

  /// Formatted example item price
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String exampleItemValue({required String value});

  /// Settings tab heading
  ///
  /// In en, this message translates to:
  /// **'Appearance & Locale'**
  String get settingsTitle;

  /// Toggle Light/Dark theme button label
  ///
  /// In en, this message translates to:
  /// **'Switch Theme'**
  String get settingsThemeToggle;

  /// Toggle English/Indonesian language button label
  ///
  /// In en, this message translates to:
  /// **'Switch Language'**
  String get settingsLocaleToggle;

  /// Placeholder description for settings tab
  ///
  /// In en, this message translates to:
  /// **'{tab} utilities and preferences live here.'**
  String settingsPlaceholderSubtitle({required String tab});

  /// Button label inside settings placeholder
  ///
  /// In en, this message translates to:
  /// **'Back to Showcase'**
  String get settingsOpenShowcase;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
