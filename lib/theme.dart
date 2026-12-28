import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'models/qr_payload.dart';

abstract final class AppColors {
  static const navy = Color(0xFF131524);
  static const blue = Color(0xFF567DF4);
  static const pink = Color(0xFFFF2269);
  static const surface = Color(0xFFF7F7F8);
  static const muted = Color(0xFF8A8C99);
}

extension QrTypeStyle on QrType {
  IconData get icon => switch (this) {
    QrType.text => Icons.notes_rounded,
    QrType.url => Icons.language_rounded,
    QrType.wifi => Icons.wifi_rounded,
    QrType.phone => Icons.phone_rounded,
    QrType.email => Icons.mail_outline_rounded,
    QrType.sms => Icons.sms_outlined,
  };

  Color get color => switch (this) {
    QrType.text => const Color(0xFFF89A4C),
    QrType.url => const Color(0xFF68B5FD),
    QrType.wifi => const Color(0xFFEE6E8D),
    QrType.phone => const Color(0xFF5FE3C0),
    QrType.email => const Color(0xFFEE6B6B),
    QrType.sms => const Color(0xFFBB94F5),
  };
}

ThemeData buildTheme({bool useGoogleFonts = true}) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.surface,
  );

  return base.copyWith(
    textTheme: useGoogleFonts
        ? GoogleFonts.bitterTextTheme(base.textTheme)
        : base.textTheme,
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    ),
  );
}
