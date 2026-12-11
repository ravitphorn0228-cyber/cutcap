import 'package:flutter/material.dart';

class CutCapTheme {
  static const Color bgApp = Color(0xFF0D0E11);
  static const Color bgPanel = Color(0xFF15171C);
  static const Color bgCard = Color(0xFF1E2028);
  static const Color accent = Color(0xFF00E5E0);
  static const Color border = Color(0xFF2C2F3A);

  static ThemeData get darkTheme => ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bgApp,
        cardColor: bgCard,
        dividerColor: border,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: Color(0xFF3B82F6),
          surface: bgPanel,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgPanel,
          elevation: 0,
          centerTitle: false,
        ),
      );
}
