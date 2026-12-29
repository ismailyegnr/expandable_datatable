// ignore_for_file: constant_identifier_names

class GeneralConstants {
  /// Matches digits anywhere and a minus sign only at the start.
  static const INT_REGEXP = r'^-|\d';
  static const DOUBLE_REGEXP = r'^-?\d*\.?\d*';

  static const double titlePadding = 8;

  static const double defaultEditIconSize = 16;
  static const double defaultExpansionIconSize = 20;
  static const double leadingRightPadding = 16;

  static const double imageColumnHeightTitle = 36.0;
  static const double imageColumnHeightExpansion = 64.0;
}
