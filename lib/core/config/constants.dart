import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// TuncBT Design System v1 — "Forest & Bronze"
/// Primary = forest green, accent (tertiary) = bronze ("tunç").
/// Bronze is scarce: FAB, referral code, Admin badge, bubble tail/checks only.
class Constants {
  // Firestore koleksiyon isimleri
  static const String teamsCollection = 'teams';
  static const String usersCollection = 'users';
  static const String tasksCollection = 'tasks';

  // Takım sistemi sabitleri
  static const int maxTeamSize = 50;
  static const int referralCodeLength = 8;

  static const List<String> teamRoles = [
    'Admin',
    'Member',
  ];

  // Takım hata mesajları
  static const String teamNameRequired = 'Takım adı boş olamaz';
  static const String teamNameTooShort = 'Takım adı en az 3 karakter olmalıdır';
  static const String teamNameTooLong =
      'Takım adı en fazla 50 karakter olabilir';
  static const String teamNotFound = 'Takım bulunamadı';
  static const String teamFull = 'Takım maksimum kapasiteye ulaştı';
  static const String invalidReferralCode = 'Geçersiz referral kodu';
  static const String userAlreadyInTeam = 'Kullanıcı zaten bir takıma üye';
  static const String userNotFound = 'Kullanıcı bulunamadı';

  static List<String> taskCategoryList = [
    'Business',
    'Programming',
    'Information Technology',
    'Human resources',
    'Marketing',
    'Design',
    'Accounting',
  ];

  static List<String> jobsList = [
    'Manager',
    'Team Leader',
    'Designer',
    'Web designer',
    'Full stack developer',
    'Mobile developer',
    'Marketing',
    'Digital marketing',
  ];

  // ---------------------------------------------------------------------------
  // Light — M3 ColorScheme tokens
  // ---------------------------------------------------------------------------
  static const Color primaryColor = Color(0xFF266A48);
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color primaryContainerColor = Color(0xFFC2EFD3);
  static const Color onPrimaryContainerColor = Color(0xFF062D1A);

  static const Color secondaryColor = Color(0xFF4E6357);
  static const Color onSecondaryColor = Color(0xFFFFFFFF);
  static const Color secondaryContainerColor = Color(0xFFD3E8DA);
  static const Color onSecondaryContainerColor = Color(0xFF0B1F15);

  static const Color tertiaryColor = Color(0xFF96702A);
  static const Color onTertiaryColor = Color(0xFFFFFFFF);
  static const Color tertiaryContainerColor = Color(0xFFF5E0B8);
  static const Color onTertiaryContainerColor = Color(0xFF2F2306);

  static const Color surfaceColor = Color(0xFFF6F8F4);
  static const Color onSurfaceColor = Color(0xFF171D19);
  static const Color surfaceContainerLowestColor = Color(0xFFFDFEFC);
  static const Color surfaceContainerLowColor = Color(0xFFEFF3ED);
  static const Color surfaceContainerColor = Color(0xFFEAEFE8);
  static const Color surfaceContainerHighColor = Color(0xFFE7ECE5);
  static const Color surfaceContainerHighestColor = Color(0xFFDEE5DC);
  static const Color surfaceVariantColor = surfaceContainerHighestColor;
  static const Color onSurfaceVariantColor = Color(0xFF404944);

  static const Color backgroundColor = surfaceColor;
  static const Color onBackgroundColor = onSurfaceColor;

  static const Color errorColor = Color(0xFFBA1A1A);
  static const Color onErrorColor = Color(0xFFFFFFFF);
  static const Color errorContainerColor = Color(0xFFFFDAD6);
  static const Color onErrorContainerColor = Color(0xFF410002);

  static const Color outlineColor = Color(0xFF707973);
  static const Color outlineVariantColor = Color(0xFFC0C9C1);
  static const Color shadowColor = Color(0xFF000000);
  static const Color scrimColor = Color(0xFF000000);
  static const Color inverseSurfaceColor = Color(0xFF2C322E);
  static const Color inverseOnSurfaceColor = Color(0xFFF6F8F4);
  static const Color inversePrimaryColor = Color(0xFF8FD5AC);

  // ---------------------------------------------------------------------------
  // Dark — M3 ColorScheme tokens
  // ---------------------------------------------------------------------------
  static const Color darkPrimaryColor = Color(0xFF8FD5AC);
  static const Color darkOnPrimaryColor = Color(0xFF003920);
  static const Color darkPrimaryContainerColor = Color(0xFF075232);
  static const Color darkOnPrimaryContainerColor = Color(0xFFABF2C7);

  static const Color darkSecondaryColor = Color(0xFFB5CCBB);
  static const Color darkOnSecondaryColor = Color(0xFF21352A);
  static const Color darkSecondaryContainerColor = Color(0xFF374B3F);
  static const Color darkOnSecondaryContainerColor = Color(0xFFD1E8D6);

  static const Color darkTertiaryColor = Color(0xFFE8C57C);
  static const Color darkOnTertiaryColor = Color(0xFF402D00);
  static const Color darkTertiaryContainerColor = Color(0xFF5C4519);
  static const Color darkOnTertiaryContainerColor = Color(0xFFFFE2AE);

  static const Color darkSurfaceColor = Color(0xFF0F1411);
  static const Color darkOnSurfaceColor = Color(0xFFDFE4DD);
  static const Color darkSurfaceContainerLowestColor = Color(0xFF0A0F0B);
  static const Color darkSurfaceContainerLowColor = Color(0xFF171C18);
  static const Color darkSurfaceContainerColor = Color(0xFF1B211C);
  static const Color darkSurfaceContainerHighColor = Color(0xFF252B26);
  static const Color darkSurfaceContainerHighestColor = Color(0xFF303631);
  static const Color darkSurfaceVariantColor = darkSurfaceContainerHighestColor;
  static const Color darkOnSurfaceVariantColor = Color(0xFFC0C9C1);

  static const Color darkBackgroundColor = darkSurfaceColor;
  static const Color darkOnBackgroundColor = darkOnSurfaceColor;

  static const Color darkErrorColor = Color(0xFFFFB4AB);
  static const Color darkOnErrorColor = Color(0xFF690005);
  static const Color darkErrorContainerColor = Color(0xFF93000A);
  static const Color darkOnErrorContainerColor = Color(0xFFFFDAD6);

  static const Color darkOutlineColor = Color(0xFF8A938C);
  static const Color darkOutlineVariantColor = Color(0xFF404944);
  static const Color darkShadowColor = Color(0xFF000000);
  static const Color darkScrimColor = Color(0xFF000000);
  static const Color darkInverseSurfaceColor = Color(0xFFDFE4DD);
  static const Color darkInverseOnSurfaceColor = Color(0xFF2C322E);
  static const Color darkInversePrimaryColor = Color(0xFF266A48);

  // Legacy colors for backward compatibility
  static const Color darkBlue = Color(0xFF062D1A);
  static const Color accentColor = tertiaryColor;
  static const Color textColor = onSurfaceColor;
  static const Color lightTextColor = onSurfaceVariantColor;
  static const Color successColor = Color(0xFF157F6D);
  static const Color warningColor = Color(0xFFB4690E);
  static const Color teamAdminColor = tertiaryColor;
  static const Color teamMemberColor = secondaryColor;

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF266A48),
    Color(0xFF3E8B63),
  ];

  static const List<Color> secondaryGradient = [
    Color(0xFF4E6357),
    Color(0xFF6B8272),
  ];

  static const List<Color> backgroundGradient = [
    Color(0xFFF6F8F4),
    Color(0xFFEAEFE8),
  ];

  static const List<Color> darkPrimaryGradient = [
    Color(0xFF8FD5AC),
    Color(0xFF6FBE92),
  ];

  static const List<Color> darkSecondaryGradient = [
    Color(0xFFB5CCBB),
    Color(0xFF97B29F),
  ];

  static const List<Color> darkBackgroundGradient = [
    Color(0xFF0F1411),
    Color(0xFF1B211C),
  ];
}

/// Semantic tokens that fall outside ColorScheme: status colors, chat bubbles
/// and task category colors. Access via `TuncColors.of(context)`.
class TuncColors extends ThemeExtension<TuncColors> {
  final Color success;
  final Color warning;
  final Color sentBubble;
  final Color onSentBubble;
  final Color sentBubbleTime;
  final Color receivedBubble;
  final Color onReceivedBubble;
  final Color bubbleTail;
  final List<Color> categoryColors;

  const TuncColors({
    required this.success,
    required this.warning,
    required this.sentBubble,
    required this.onSentBubble,
    required this.sentBubbleTime,
    required this.receivedBubble,
    required this.onReceivedBubble,
    required this.bubbleTail,
    required this.categoryColors,
  });

  static const light = TuncColors(
    success: Color(0xFF157F6D),
    warning: Color(0xFFB4690E),
    sentBubble: Color(0xFFCDE9D6),
    onSentBubble: Color(0xFF0F2A1B),
    sentBubbleTime: Color(0xFF5B6B5F),
    receivedBubble: Color(0xFFEBF0E9),
    onReceivedBubble: Color(0xFF171D19),
    bubbleTail: Constants.tertiaryColor,
    categoryColors: [
      Color(0xFF4A7CB8), // Business
      Color(0xFF2E8F8A), // Programming
      Color(0xFF607891), // Information Technology
      Color(0xFFB85F86), // Human resources
      Color(0xFFC06B3E), // Marketing
      Color(0xFF8A67C0), // Design
      Color(0xFFA9821F), // Accounting
    ],
  );

  static const dark = TuncColors(
    success: Color(0xFF6FD3B8),
    warning: Color(0xFFEDB35A),
    sentBubble: Color(0xFF2C4A38),
    onSentBubble: Color(0xFFD5ECDC),
    sentBubbleTime: Color(0xFF9DBBA6),
    receivedBubble: Color(0xFF232A24),
    onReceivedBubble: Color(0xFFDFE4DD),
    bubbleTail: Constants.darkTertiaryColor,
    categoryColors: [
      Color(0xFF8FB4E0), // Business
      Color(0xFF6FCBC5), // Programming
      Color(0xFF9FB4C8), // Information Technology
      Color(0xFFE39AB8), // Human resources
      Color(0xFFE8A177), // Marketing
      Color(0xFFBBA0E6), // Design
      Color(0xFFD9B95C), // Accounting
    ],
  );

  static TuncColors of(BuildContext context) =>
      Theme.of(context).extension<TuncColors>() ?? light;

  /// Color for a task category from [Constants.taskCategoryList];
  /// falls back to the first color for unknown categories.
  Color categoryColor(String category) {
    final index = Constants.taskCategoryList.indexOf(category);
    return categoryColors[index < 0 ? 0 : index % categoryColors.length];
  }

  /// Chip fill: category color at 15% alpha blended over [surface].
  Color categoryChipFill(String category, Color surface) =>
      Color.alphaBlend(categoryColor(category).withValues(alpha: .15), surface);

  @override
  TuncColors copyWith({
    Color? success,
    Color? warning,
    Color? sentBubble,
    Color? onSentBubble,
    Color? sentBubbleTime,
    Color? receivedBubble,
    Color? onReceivedBubble,
    Color? bubbleTail,
    List<Color>? categoryColors,
  }) {
    return TuncColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      sentBubble: sentBubble ?? this.sentBubble,
      onSentBubble: onSentBubble ?? this.onSentBubble,
      sentBubbleTime: sentBubbleTime ?? this.sentBubbleTime,
      receivedBubble: receivedBubble ?? this.receivedBubble,
      onReceivedBubble: onReceivedBubble ?? this.onReceivedBubble,
      bubbleTail: bubbleTail ?? this.bubbleTail,
      categoryColors: categoryColors ?? this.categoryColors,
    );
  }

  @override
  TuncColors lerp(TuncColors? other, double t) {
    if (other == null) return this;
    return TuncColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      sentBubble: Color.lerp(sentBubble, other.sentBubble, t)!,
      onSentBubble: Color.lerp(onSentBubble, other.onSentBubble, t)!,
      sentBubbleTime: Color.lerp(sentBubbleTime, other.sentBubbleTime, t)!,
      receivedBubble: Color.lerp(receivedBubble, other.receivedBubble, t)!,
      onReceivedBubble:
          Color.lerp(onReceivedBubble, other.onReceivedBubble, t)!,
      bubbleTail: Color.lerp(bubbleTail, other.bubbleTail, t)!,
      categoryColors: [
        for (var i = 0; i < categoryColors.length; i++)
          Color.lerp(categoryColors[i],
              other.categoryColors[i % other.categoryColors.length], t)!,
      ],
    );
  }
}

class AppTheme {
  // Legacy static mirror — screens still reference these directly.
  // New code should prefer Theme.of(context).colorScheme / TuncColors.of(context).
  static const Color primaryColor = Constants.primaryColor;
  static const Color onPrimaryColor = Constants.onPrimaryColor;
  static const Color primaryContainerColor = Constants.primaryContainerColor;
  static const Color onPrimaryContainerColor = Constants.onPrimaryContainerColor;

  static const Color secondaryColor = Constants.secondaryColor;
  static const Color onSecondaryColor = Constants.onSecondaryColor;
  static const Color secondaryContainerColor = Constants.secondaryContainerColor;
  static const Color onSecondaryContainerColor = Constants.onSecondaryContainerColor;

  static const Color tertiaryColor = Constants.tertiaryColor;
  static const Color onTertiaryColor = Constants.onTertiaryColor;
  static const Color tertiaryContainerColor = Constants.tertiaryContainerColor;
  static const Color onTertiaryContainerColor = Constants.onTertiaryContainerColor;

  static const Color surfaceColor = Constants.surfaceColor;
  static const Color onSurfaceColor = Constants.onSurfaceColor;
  static const Color surfaceVariantColor = Constants.surfaceVariantColor;
  static const Color onSurfaceVariantColor = Constants.onSurfaceVariantColor;

  static const Color backgroundColor = Constants.backgroundColor;
  static const Color onBackgroundColor = Constants.onBackgroundColor;

  static const Color errorColor = Constants.errorColor;
  static const Color onErrorColor = Constants.onErrorColor;
  static const Color errorContainerColor = Constants.errorContainerColor;
  static const Color onErrorContainerColor = Constants.onErrorContainerColor;

  static const Color outlineColor = Constants.outlineColor;
  static const Color outlineVariantColor = Constants.outlineVariantColor;
  static const Color shadowColor = Constants.shadowColor;
  static const Color scrimColor = Constants.scrimColor;
  static const Color inverseSurfaceColor = Constants.inverseSurfaceColor;
  static const Color inverseOnSurfaceColor = Constants.inverseOnSurfaceColor;
  static const Color inversePrimaryColor = Constants.inversePrimaryColor;

  static const Color accentColor = Constants.accentColor;
  static const Color textColor = Constants.textColor;
  static const Color lightTextColor = Constants.lightTextColor;
  static const Color successColor = Constants.successColor;
  static const Color warningColor = Constants.warningColor;
  static const Color teamAdminColor = Constants.teamAdminColor;
  static const Color teamMemberColor = Constants.teamMemberColor;

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Constants.primaryColor,
    onPrimary: Constants.onPrimaryColor,
    primaryContainer: Constants.primaryContainerColor,
    onPrimaryContainer: Constants.onPrimaryContainerColor,
    secondary: Constants.secondaryColor,
    onSecondary: Constants.onSecondaryColor,
    secondaryContainer: Constants.secondaryContainerColor,
    onSecondaryContainer: Constants.onSecondaryContainerColor,
    tertiary: Constants.tertiaryColor,
    onTertiary: Constants.onTertiaryColor,
    tertiaryContainer: Constants.tertiaryContainerColor,
    onTertiaryContainer: Constants.onTertiaryContainerColor,
    error: Constants.errorColor,
    onError: Constants.onErrorColor,
    errorContainer: Constants.errorContainerColor,
    onErrorContainer: Constants.onErrorContainerColor,
    surface: Constants.surfaceColor,
    onSurface: Constants.onSurfaceColor,
    surfaceContainerLowest: Constants.surfaceContainerLowestColor,
    surfaceContainerLow: Constants.surfaceContainerLowColor,
    surfaceContainer: Constants.surfaceContainerColor,
    surfaceContainerHigh: Constants.surfaceContainerHighColor,
    surfaceContainerHighest: Constants.surfaceContainerHighestColor,
    onSurfaceVariant: Constants.onSurfaceVariantColor,
    outline: Constants.outlineColor,
    outlineVariant: Constants.outlineVariantColor,
    shadow: Constants.shadowColor,
    scrim: Constants.scrimColor,
    inverseSurface: Constants.inverseSurfaceColor,
    onInverseSurface: Constants.inverseOnSurfaceColor,
    inversePrimary: Constants.inversePrimaryColor,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Constants.darkPrimaryColor,
    onPrimary: Constants.darkOnPrimaryColor,
    primaryContainer: Constants.darkPrimaryContainerColor,
    onPrimaryContainer: Constants.darkOnPrimaryContainerColor,
    secondary: Constants.darkSecondaryColor,
    onSecondary: Constants.darkOnSecondaryColor,
    secondaryContainer: Constants.darkSecondaryContainerColor,
    onSecondaryContainer: Constants.darkOnSecondaryContainerColor,
    tertiary: Constants.darkTertiaryColor,
    onTertiary: Constants.darkOnTertiaryColor,
    tertiaryContainer: Constants.darkTertiaryContainerColor,
    onTertiaryContainer: Constants.darkOnTertiaryContainerColor,
    error: Constants.darkErrorColor,
    onError: Constants.darkOnErrorColor,
    errorContainer: Constants.darkErrorContainerColor,
    onErrorContainer: Constants.darkOnErrorContainerColor,
    surface: Constants.darkSurfaceColor,
    onSurface: Constants.darkOnSurfaceColor,
    surfaceContainerLowest: Constants.darkSurfaceContainerLowestColor,
    surfaceContainerLow: Constants.darkSurfaceContainerLowColor,
    surfaceContainer: Constants.darkSurfaceContainerColor,
    surfaceContainerHigh: Constants.darkSurfaceContainerHighColor,
    surfaceContainerHighest: Constants.darkSurfaceContainerHighestColor,
    onSurfaceVariant: Constants.darkOnSurfaceVariantColor,
    outline: Constants.darkOutlineColor,
    outlineVariant: Constants.darkOutlineVariantColor,
    shadow: Constants.darkShadowColor,
    scrim: Constants.darkScrimColor,
    inverseSurface: Constants.darkInverseSurfaceColor,
    onInverseSurface: Constants.darkInverseOnSurfaceColor,
    inversePrimary: Constants.darkInversePrimaryColor,
  );

  static ThemeData get lightTheme => _buildTheme(_lightScheme, TuncColors.light);

  static ThemeData get darkTheme => _buildTheme(_darkScheme, TuncColors.dark);

  /// §2 — Manrope, weight-driven hierarchy (500 body / 700 emphasis / 800 brand).
  static TextTheme _textTheme(ColorScheme scheme) {
    final base = scheme.brightness == Brightness.light
        ? ThemeData.light().textTheme
        : ThemeData.dark().textTheme;
    TextStyle style(double size, FontWeight weight, double tracking,
            {Color? color}) =>
        GoogleFonts.manrope(
          fontSize: size,
          fontWeight: weight,
          letterSpacing: tracking,
          color: color ?? scheme.onSurface,
        );

    return GoogleFonts.manropeTextTheme(base).copyWith(
      displaySmall: style(36, FontWeight.w800, -0.5),
      headlineMedium: style(28, FontWeight.w800, -0.25),
      headlineSmall: style(24, FontWeight.w700, 0),
      titleLarge: style(20, FontWeight.w700, 0),
      titleMedium: style(16, FontWeight.w700, 0.1),
      titleSmall: style(14, FontWeight.w700, 0.1),
      bodyLarge: style(16, FontWeight.w500, 0.15),
      bodyMedium: style(14, FontWeight.w500, 0.2),
      bodySmall: style(12, FontWeight.w500, 0.3, color: scheme.onSurfaceVariant),
      labelLarge: style(14, FontWeight.w700, 0.2),
      labelMedium: style(12, FontWeight.w700, 0.4),
      labelSmall:
          style(11, FontWeight.w700, 0.4, color: scheme.onSurfaceVariant),
    );
  }

  static ThemeData _buildTheme(ColorScheme scheme, TuncColors tuncColors) {
    final textTheme = _textTheme(scheme);
    final bool isLight = scheme.brightness == Brightness.light;
    // §3 — L1 resting cards: Lowest (light) / Low (dark), no shadow, no border.
    final Color cardColor = isLight
        ? scheme.surfaceContainerLowest
        : scheme.surfaceContainerLow;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      extensions: [tuncColors],
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      appBarTheme: AppBarTheme(
        toolbarHeight: 64,
        backgroundColor: scheme.surface,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: scheme.surfaceContainer,
        shadowColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: .10),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: .38),
          minimumSize: const Size(64, 48),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: .10),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: .38),
          minimumSize: const Size(64, 48),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(64, 48),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outline, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(64, 44),
          textStyle: textTheme.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        labelStyle: textTheme.bodyMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      // §4 — the bronze moment: FAB only.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.tertiary,
        foregroundColor: scheme.onTertiary,
        elevation: 3,
        extendedTextStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: Colors.transparent,
        selectedColor: scheme.primary,
        labelStyle:
            textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 18),
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: textTheme.bodyMedium
            ?.copyWith(fontSize: 13, color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surface,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: textTheme.labelMedium,
        unselectedLabelStyle:
            textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        width: 300,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      // iOS keeps its default Cupertino transition.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
