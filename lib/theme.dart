import 'package:material_ui/material_ui.dart';
import 'package:aktivizam/data/vocabulary.dart';

/// Design tokens from DESIGN.md ("Signalizacija"): signal white and ink,
/// six line colours (one per way, carried by the data), square corners,
/// Big Shoulders for signs and Atkinson Hyperlegible Next for reading.
///
/// Widgets read colours from `Theme.of(context).colorScheme` and
/// `context.signage`, and text from `Theme.of(context).textTheme`.
/// Never hard-code a colour or a font size in a widget.
abstract final class Palette {
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF000000);
  static const inkSoft = Color(0xFF222222);
  static const greyText = Color(0xFF4A4A4A); // 8.9:1 on white
  static const rule = Color(0xFFD6D6D6);
  static const brand = Color(0xFF1E50A0); // 8.0:1 on white

  static const darkGreyText = Color(0xFFB5B5B5); // 10.3:1 on black
  static const darkRule = Color(0xFF3A3A3A);
  static const darkBrand = Color(0xFF8FB4F0); // 9.8:1 on black
}

/// Fallback line colours, used only when catalog data lacks a way's colour.
const fallbackLineColor = Palette.brand;

const displayFamily = 'BigShoulders';
const bodyFamily = 'AtkinsonHyperlegibleNext';

/// Both families are variable fonts: Flutter only moves the `wght` axis
/// through [FontVariation], so every weight change goes through this.
TextStyle weighted(TextStyle style, FontWeight weight) => style.copyWith(
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
    );

TextStyle _display(double size, FontWeight weight, double height) => weighted(
      TextStyle(
        fontFamily: displayFamily,
        fontSize: size,
        height: height,
        letterSpacing: 0,
      ),
      weight,
    );

TextStyle _body(double size, FontWeight weight, double height) => weighted(
      TextStyle(
        fontFamily: bodyFamily,
        fontSize: size,
        height: height,
        letterSpacing: 0,
      ),
      weight,
    );

/// Type roles. Sizes are logical pixels and scale with the system text size.
/// Nothing smaller than 13 is used anywhere.
TextTheme _textTheme(Color onSurface) {
  final t = TextTheme(
    // Board destination ("saznati") on phones; scale up on wide windows.
    displayLarge: _display(72, FontWeight.w800, 0.95),
    displayMedium: _display(56, FontWeight.w800, 0.95),
    displaySmall: _display(42, FontWeight.w800, 0.95),
    // Page titles (detail screen, notes).
    headlineLarge: _display(40, FontWeight.w800, 1.0),
    headlineMedium: _display(32, FontWeight.w800, 1.0),
    // Board lead ("Želim").
    headlineSmall: _display(24, FontWeight.w600, 1.0),
    // Stop title (a listing's name in the list).
    titleLarge: _display(26, FontWeight.w800, 1.05),
    // Section title.
    titleMedium: _display(22, FontWeight.w800, 1.0),
    // Small heading in body face.
    titleSmall: _body(16, FontWeight.w700, 1.25),
    // Lede, body, secondary body.
    bodyLarge: _body(17, FontWeight.w400, 1.55),
    bodyMedium: _body(16, FontWeight.w400, 1.5),
    bodySmall: _body(14, FontWeight.w400, 1.45),
    // Labels: buttons, chips, meta.
    labelLarge: _body(16, FontWeight.w600, 1.2),
    labelMedium: _body(14, FontWeight.w600, 1.2),
    labelSmall: _body(13, FontWeight.w600, 1.2),
  );
  return t.apply(bodyColor: onSurface, displayColor: onSurface);
}

/// Signage tokens Material's ColorScheme has no slot for.
@immutable
class Signage extends ThemeExtension<Signage> {
  /// The departure board: ink in light, inverted to white in dark.
  final Color boardBackground;
  final Color boardForeground;

  /// "Želim" on the board: quieter than the destination.
  final Color boardLead;

  /// Hairline rules between stops; decorative only, never a control edge.
  final Color rule;

  /// Secondary text (meta, counts): passes 4.5:1 on the page.
  final Color greyText;

  const Signage({
    required this.boardBackground,
    required this.boardForeground,
    required this.boardLead,
    required this.rule,
    required this.greyText,
  });

  static const light = Signage(
    boardBackground: Palette.ink,
    boardForeground: Palette.white,
    boardLead: Color(0xFFD6D6D6), // 14.8:1 on ink
    rule: Palette.rule,
    greyText: Palette.greyText,
  );

  static const dark = Signage(
    boardBackground: Palette.white,
    boardForeground: Palette.ink,
    boardLead: Color(0xFF4A4A4A), // 8.9:1 on white
    rule: Palette.darkRule,
    greyText: Palette.darkGreyText,
  );

  @override
  Signage copyWith({
    Color? boardBackground,
    Color? boardForeground,
    Color? boardLead,
    Color? rule,
    Color? greyText,
  }) =>
      Signage(
        boardBackground: boardBackground ?? this.boardBackground,
        boardForeground: boardForeground ?? this.boardForeground,
        boardLead: boardLead ?? this.boardLead,
        rule: rule ?? this.rule,
        greyText: greyText ?? this.greyText,
      );

  @override
  Signage lerp(Signage? other, double t) {
    if (other == null) return this;
    return Signage(
      boardBackground: Color.lerp(boardBackground, other.boardBackground, t)!,
      boardForeground: Color.lerp(boardForeground, other.boardForeground, t)!,
      boardLead: Color.lerp(boardLead, other.boardLead, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      greyText: Color.lerp(greyText, other.greyText, t)!,
    );
  }
}

extension SignageContext on BuildContext {
  Signage get signage => Theme.of(this).extension<Signage>()!;
}

/// Spacing scale (DESIGN.md `spacing`).
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

/// Minimum touch target on Android.
const minTarget = 48.0;

/// Line square beside a way's name (DESIGN.md `line-square`).
const lineSquare = 44.0;

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final page = dark ? Palette.ink : Palette.white;
  final text = dark ? Palette.white : Palette.ink;
  final signage = dark ? Signage.dark : Signage.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? Palette.darkBrand : Palette.brand,
    onPrimary: dark ? Palette.ink : Palette.white,
    primaryContainer: dark ? const Color(0xFF14315F) : const Color(0xFFDCE6F7),
    onPrimaryContainer: text,
    // Ink buttons: the primary action is an ink sign (white in dark).
    secondary: text,
    onSecondary: page,
    secondaryContainer: dark ? Palette.inkSoft : const Color(0xFFF0F0F0),
    onSecondaryContainer: text,
    tertiary: dark ? Palette.darkBrand : Palette.brand,
    onTertiary: dark ? Palette.ink : Palette.white,
    error: dark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E),
    onError: dark ? Palette.ink : Palette.white,
    surface: page,
    onSurface: text,
    onSurfaceVariant: signage.greyText,
    surfaceContainerLowest: page,
    surfaceContainerLow: dark ? const Color(0xFF0E0E0E) : const Color(0xFFF7F7F7),
    surfaceContainer: dark ? const Color(0xFF161616) : const Color(0xFFF0F0F0),
    surfaceContainerHigh: dark ? Palette.inkSoft : const Color(0xFFEAEAEA),
    surfaceContainerHighest: dark ? const Color(0xFF2C2C2C) : const Color(0xFFE2E2E2),
    // Control boundaries: inputs and outlined buttons are ink-edged signs.
    outline: dark ? const Color(0xFF9A9A9A) : Palette.ink,
    outlineVariant: signage.rule,
    inverseSurface: text,
    onInverseSurface: page,
    inversePrimary: dark ? Palette.brand : Palette.darkBrand,
    shadow: Palette.ink,
    scrim: Palette.ink,
  );

  final textTheme = _textTheme(text);
  const square = RoundedRectangleBorder(borderRadius: BorderRadius.zero);
  final label = textTheme.labelLarge!;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: page,
    canvasColor: page,
    fontFamily: bodyFamily,
    textTheme: textTheme,
    extensions: [signage],
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: signage.rule, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: page,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleMedium,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: text,
        foregroundColor: page,
        minimumSize: const Size(minTarget, 52),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        shape: square,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(minTarget, minTarget),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        side: BorderSide(color: text, width: 2),
        shape: square,
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(minTarget, minTarget),
        shape: square,
        textStyle: label,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(minTarget, minTarget),
        shape: square,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: signage.rule, width: 2),
      ),
      side: BorderSide(color: signage.rule, width: 2),
      backgroundColor: page,
      selectedColor: page,
      labelStyle: textTheme.labelLarge,
      showCheckmark: false,
      padding: EdgeInsets.zero,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      side: BorderSide(color: text, width: 2),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? text : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(page),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: page,
      hintStyle: textTheme.bodyMedium!.copyWith(color: signage.greyText),
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: scheme.outline, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: scheme.outline, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: scheme.primary, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: page,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      showDragHandle: true,
      dragHandleColor: signage.greyText,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: page,
      surfaceTintColor: Colors.transparent,
      shape: square,
      titleTextStyle: textTheme.titleMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: text,
      contentTextStyle: textTheme.bodyMedium!.copyWith(color: page),
      actionTextColor: dark ? Palette.brand : Palette.darkBrand,
      shape: square,
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: text),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}

/// Parses `#RRGGBB` from catalog data; null when absent or malformed.
Color? parseHexColor(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

// ---------------------------------------------------------------------------
// Legacy constants from the previous look. Being removed widget by widget;
// do not use in new code.
@Deprecated('Use Theme.of(context).colorScheme.primary')
const primaryColor = Palette.brand;
@Deprecated('Use Theme.of(context).colorScheme.surface')
const bgColor = Palette.white;
@Deprecated('Use context.signage.rule')
const cardBorderColor = Palette.rule;
@Deprecated('Use Theme.of(context).colorScheme.surfaceContainer')
const chipBgColor = Color(0xFFF0F0F0);
@Deprecated('Use Theme.of(context).colorScheme.onSurface')
const textPrimary = Palette.ink;
@Deprecated('Use context.signage.greyText')
const textSecondary = Palette.greyText;

/// A way's line colours and pictogram, read from catalog data.
extension WayLine on Way {
  Color get lineColor => parseHexColor(color) ?? fallbackLineColor;

  Color get onLineColor => parseHexColor(onColor) ?? Palette.white;

  /// Material outlined symbols standing in for the site's SVG pictograms
  /// (`scripts/templates/_icons.html`): same meaning, same 24 grid.
  IconData get pictogram => switch (icon) {
        'eye' => Icons.visibility_outlined,
        'magnifier-coin' => Icons.manage_search,
        'document-arrow' => Icons.outgoing_mail,
        'people' => Icons.groups_outlined,
        'book' => Icons.menu_book_outlined,
        'wrench' => Icons.build_outlined,
        _ => Icons.circle_outlined,
      };
}
