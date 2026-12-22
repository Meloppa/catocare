import 'package:flutter/material.dart';

/// CatoCare design system: lavender, cream and deep purple.
class C {
  static const cream = Color(0xFFFBF7F0);
  static const surface = Color(0xFFFFFFFF);
  static const lavender = Color(0xFFE9E0F6);
  static const lavenderSoft = Color(0xFFF4EFFA);
  static const lilac = Color(0xFFB892D8);
  static const purple = Color(0xFF7B4AA3);
  static const deep = Color(0xFF3F2150);
  static const muted = Color(0xFF6D5D7B);
  static const line = Color(0xFFE3D9EE);
  static const track = Color(0xFFEFE8F6);
  static const warnBg = Color(0xFFF8EDD3);
  static const warnLine = Color(0xFFD9B968);
}

const double kRadius = 14; // one corner radius for cards and buttons
const double kPad = 20; // screen padding

class T {
  static const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.12, letterSpacing: -0.4, color: C.deep);
  static const h2 = TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.2, color: C.deep);
  static const title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.deep);
  static const body = TextStyle(fontSize: 15, height: 1.45, color: C.deep);
  static const small = TextStyle(fontSize: 13, height: 1.4, color: C.muted);
  static const label = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: C.muted);
}

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius));
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: C.cream,
    colorScheme: ColorScheme.fromSeed(seedColor: C.deep, brightness: Brightness.light).copyWith(
      primary: C.deep,
      onPrimary: C.cream,
      secondary: C.lilac,
      surface: C.cream,
      onSurface: C.deep,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.cream,
      foregroundColor: C.deep,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.deep),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.deep,
        foregroundColor: C.cream,
        minimumSize: const Size.fromHeight(56),
        shape: shape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.deep,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: C.deep, width: 1.3),
        shape: shape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: C.deep, minimumSize: const Size.fromHeight(48), textStyle: const TextStyle(fontWeight: FontWeight.w700)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: C.surface,
      selectedColor: C.lavender,
      checkmarkColor: C.deep,
      side: const BorderSide(color: C.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.deep),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: C.lavender,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
            color: states.contains(WidgetState.selected) ? C.deep : C.muted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? C.deep : C.muted)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: C.deep),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.deep,
      contentTextStyle: const TextStyle(color: C.cream),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

/// White card with a hairline border. Used everywhere for consistency.
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(color: color ?? C.surface, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: C.line)),
        child: child,
      );
}

class Wordmark extends StatelessWidget {
  final double size;
  const Wordmark({super.key, this.size = 24});
  @override
  Widget build(BuildContext context) => RichText(
        text: TextSpan(style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: C.deep), children: const [
          TextSpan(text: 'Cato'),
          TextSpan(text: 'Care', style: TextStyle(color: C.purple)),
        ]),
      );
}
