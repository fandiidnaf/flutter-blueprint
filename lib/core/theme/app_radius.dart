import 'package:material_ui/material_ui.dart';

/// Official Material Design 3 shape / corner radius scale tokens.
abstract final class AppRadius {
  static const double none = 0;
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double largeIncreased = 20;
  static const double extraLarge = 28;
  static const double extraLargeIncreased = 32;
  static const double extraExtraLarge = 48;
  static const double full = 9999;

  static const BorderRadius noneBorder = BorderRadius.zero;
  static const BorderRadius extraSmallBorder = BorderRadius.all(
    Radius.circular(extraSmall),
  );
  static const BorderRadius smallBorder = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius mediumBorder = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius largeBorder = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius extraLargeBorder = BorderRadius.all(
    Radius.circular(extraLarge),
  );
  static const BorderRadius fullBorder = BorderRadius.all(
    Radius.circular(full),
  );
}
