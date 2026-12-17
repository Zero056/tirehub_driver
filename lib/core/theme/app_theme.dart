import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(Brightness b) => ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFFD32F2F),
      brightness: b,
    );
