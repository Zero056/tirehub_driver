import 'package:material_ui/material_ui.dart';

/// Road-signage palette: yellow = the next action, blue = information, green = done, red = stop.
abstract final class Road {
  static const asphalt = Color(0xFF26323D);
  static const lane = Color(0xFFFFC629);
  static const ink = Color(0xFF1B252E);
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF1A5DAB),
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFD9E7F7),
  onPrimaryContainer: Color(0xFF0E3463),
  secondary: Road.asphalt,
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFFFEBB0),
  onSecondaryContainer: Color(0xFF3D2F00),
  tertiary: Color(0xFF1B7A48),
  onTertiary: Colors.white,
  tertiaryContainer: Color(0xFFD5EFE0),
  onTertiaryContainer: Color(0xFF0B3F24),
  error: Color(0xFFBF2B2B),
  onError: Colors.white,
  errorContainer: Color(0xFFFBE0DE),
  onErrorContainer: Color(0xFF5F1412),
  surface: Colors.white,
  onSurface: Road.ink,
  onSurfaceVariant: Color(0xFF55636F),
  outline: Color(0xFF7D8B96),
  outlineVariant: Color(0xFFD3DADF),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFF6F8F9),
  surfaceContainer: Color(0xFFEDF0F2),
  surfaceContainerHigh: Color(0xFFE5E9EC),
  surfaceContainerHighest: Color(0xFFDCE2E6),
  inverseSurface: Road.asphalt,
  onInverseSurface: Colors.white,
  inversePrimary: Road.lane,
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF93C0F2),
  onPrimary: Color(0xFF08294D),
  primaryContainer: Color(0xFF1E4470),
  onPrimaryContainer: Color(0xFFD9E7F7),
  secondary: Color(0xFFC4D0D9),
  onSecondary: Road.ink,
  secondaryContainer: Color(0xFF4A3B0B),
  onSecondaryContainer: Color(0xFFFFE7A3),
  tertiary: Color(0xFF7FD3A5),
  onTertiary: Color(0xFF06301A),
  tertiaryContainer: Color(0xFF14492D),
  onTertiaryContainer: Color(0xFFD5EFE0),
  error: Color(0xFFFF9A94),
  onError: Color(0xFF4A0B0A),
  errorContainer: Color(0xFF6B2220),
  onErrorContainer: Color(0xFFFBE0DE),
  surface: Color(0xFF1F2931),
  onSurface: Color(0xFFE8EDF0),
  onSurfaceVariant: Color(0xFFABB8C2),
  outline: Color(0xFF7D8B96),
  outlineVariant: Color(0xFF3A4751),
  surfaceContainerLowest: Color(0xFF11171C),
  surfaceContainerLow: Color(0xFF1A232A),
  surfaceContainer: Color(0xFF26313A),
  surfaceContainerHigh: Color(0xFF2D3943),
  surfaceContainerHighest: Color(0xFF35434E),
  inverseSurface: Color(0xFFE8EDF0),
  onInverseSurface: Road.ink,
  inversePrimary: Color(0xFF1A5DAB),
);

ThemeData buildTheme(Brightness b) {
  final light = b == Brightness.light;
  final c = light ? _light : _dark;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: c,
    fontFamily: 'Overpass',
    fontFamilyFallback: const ['Cairo'],
  );
  final text = base.textTheme;
  // Sizes are explicit: component themes below copy these styles before Flutter fills in defaults.
  final t = text.copyWith(
    headlineMedium: text.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -.4),
    headlineSmall: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -.3),
    titleLarge: text.titleLarge?.copyWith(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.2),
    titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0),
    titleSmall: text.titleSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0),
    bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, letterSpacing: 0),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, letterSpacing: 0),
    bodySmall: text.bodySmall?.copyWith(fontSize: 13, letterSpacing: 0, color: c.onSurfaceVariant),
    labelLarge: text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0),
  );
  const button = Size(48, 52);
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: color, width: width));

  return base.copyWith(
    textTheme: t,
    scaffoldBackgroundColor: light ? const Color(0xFFEDF0F2) : const Color(0xFF151C22),
    appBarTheme: AppBarTheme(
      backgroundColor: light ? const Color(0xFFEDF0F2) : const Color(0xFF151C22),
      foregroundColor: c.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: t.titleLarge?.copyWith(color: c.onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: c.surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Road.lane,
        foregroundColor: Road.ink,
        disabledBackgroundColor: c.surfaceContainerHighest,
        disabledForegroundColor: c.onSurfaceVariant,
        minimumSize: button,
        shape: buttonShape,
        textStyle: t.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.onSurface,
        backgroundColor: c.surface,
        side: BorderSide(color: c.outlineVariant, width: 1.5),
        minimumSize: button,
        shape: buttonShape,
        textStyle: t.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: buttonShape, textStyle: t.labelLarge),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(c.outlineVariant),
      enabledBorder: border(c.outlineVariant),
      focusedBorder: border(c.primary, 2),
      errorBorder: border(c.error),
      focusedErrorBorder: border(c.error, 2),
      labelStyle: TextStyle(color: c.onSurfaceVariant),
      hintStyle: TextStyle(color: c.onSurfaceVariant),
      prefixIconColor: c.onSurfaceVariant,
      suffixIconColor: c.onSurfaceVariant,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.onSurfaceVariant,
      titleTextStyle: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: c.onSurface),
      subtitleTextStyle: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Road.lane,
      iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Road.ink : c.onSurfaceVariant)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => t.bodySmall?.copyWith(
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant,
          )),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.onSurface,
      unselectedLabelColor: c.onSurfaceVariant,
      labelStyle: t.titleSmall,
      unselectedLabelStyle: t.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      indicatorColor: Road.lane,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: const UnderlineTabIndicator(borderSide: BorderSide(color: Road.lane, width: 4)),
      dividerColor: c.outlineVariant,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: Road.lane,
      checkmarkColor: Road.ink,
      side: BorderSide(color: c.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: c.onSurface),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: WidgetStatePropertyAll(buttonShape),
        side: WidgetStatePropertyAll(BorderSide(color: c.outlineVariant)),
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Road.lane : c.surface),
        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Road.ink : c.onSurface),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.tertiary : null),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Road.lane,
      foregroundColor: Road.ink,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      extendedTextStyle: t.labelLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: t.titleLarge?.copyWith(color: c.onSurface),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Road.asphalt,
      contentTextStyle: t.bodyMedium?.copyWith(color: Colors.white),
      actionTextColor: Road.lane,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1, thickness: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
  );
}
