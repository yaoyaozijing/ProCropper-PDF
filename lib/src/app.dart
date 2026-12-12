import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'models/app_theme_settings.dart';
import 'pdf_crop_app.dart';
import 'state/theme_controller.dart';

class ProCropperPdfApp extends StatelessWidget {
  const ProCropperPdfApp({
    required this.themeController,
    this.initialPdfPath,
    super.key,
  });

  final ThemeController themeController;
  final String? initialPdfPath;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, child) {
        return MaterialApp(
          title: 'ProCropper PDF',
          locale: themeController.appLocale,
          supportedLocales: const [
            Locale('zh', 'CN'),
            Locale('en'),
            Locale('ja'),
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale == null) {
              return const Locale('en');
            }
            if (locale.languageCode.toLowerCase().startsWith('zh')) {
              return const Locale('zh', 'CN');
            }
            if (locale.languageCode.toLowerCase().startsWith('ja')) {
              return const Locale('ja');
            }
            return const Locale('en');
          },
          localizationsDelegates: const [
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          themeAnimationDuration: _disableThemeAnimations(themeController)
              ? Duration.zero
              : kThemeAnimationDuration,
          themeAnimationCurve: Curves.linear,
          themeMode: themeController.materialThemeMode,
          theme: _buildTheme(
            brightness: Brightness.light,
            settings: themeController.settings,
          ),
          darkTheme: _buildTheme(
            brightness: Brightness.dark,
            settings: themeController.settings,
          ),
          builder: (context, child) {
            final content = child ?? const SizedBox.shrink();
            if (!Platform.isMacOS) {
              return content;
            }
            final mediaQuery = MediaQuery.of(context);
            final topInset = math.max(28.0, mediaQuery.viewPadding.top);
            return MediaQuery(
              data: mediaQuery.copyWith(
                padding: EdgeInsets.fromLTRB(
                  mediaQuery.padding.left,
                  topInset,
                  mediaQuery.padding.right,
                  mediaQuery.padding.bottom,
                ),
                viewPadding: EdgeInsets.fromLTRB(
                  mediaQuery.viewPadding.left,
                  topInset,
                  mediaQuery.viewPadding.right,
                  mediaQuery.viewPadding.bottom,
                ),
              ),
              child: content,
            );
          },
          home: PdfCropApp(
            themeController: themeController,
            initialPdfPath: initialPdfPath,
          ),
        );
      },
    );
  }

  ThemeData _buildTheme({
    required Brightness brightness,
    required AppThemeSettings settings,
  }) {
    final eInkOptimized =
        brightness == Brightness.light && settings.eInkOptimized;
    final seedColor = eInkOptimized
        ? Colors.black
        : _resolveSeedColor(settings.accentMode, brightness);
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final oledOptimized =
        brightness == Brightness.dark && settings.oledOptimized;
    final colorScheme = eInkOptimized
        ? baseColorScheme.copyWith(
            primary: Colors.black,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFF2F2F2),
            onPrimaryContainer: Colors.black,
            secondary: Colors.black,
            onSecondary: Colors.white,
            secondaryContainer: const Color(0xFFCCCCCC),
            onSecondaryContainer: Colors.black,
            tertiary: Colors.black,
            onTertiary: Colors.white,
            tertiaryContainer: const Color(0xFFAAAAAA),
            onTertiaryContainer: Colors.black,
            surface: Colors.white,
            onSurface: Colors.black,
            surfaceDim: Colors.white,
            surfaceBright: Colors.white,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Colors.white,
            surfaceContainer: const Color(0xFFF8F8F8),
            surfaceContainerHigh: const Color(0xFFF2F2F2),
            surfaceContainerHighest: const Color(0xFFEDEDED),
            onSurfaceVariant: Colors.black87,
            outline: Colors.black54,
            outlineVariant: Colors.black26,
            shadow: Colors.black,
            scrim: Colors.black,
          )
        : oledOptimized
        ? baseColorScheme.copyWith(
            surface: const Color(0xFF000000),
            surfaceDim: const Color(0xFF000000),
            surfaceBright: const Color(0xFF141414),
            surfaceContainerLowest: const Color(0xFF000000),
            surfaceContainerLow: const Color(0xFF050505),
            surfaceContainer: const Color(0xFF090909),
            surfaceContainerHigh: const Color(0xFF101010),
            surfaceContainerHighest: const Color(0xFF181818),
          )
        : baseColorScheme;
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(
            colorScheme.surfaceContainerLow,
          ),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
        ),
      ),
      fontFamilyFallback: const [
        'Microsoft YaHei',
        'PingFang SC',
        'Noto Sans CJK SC',
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      pageTransitionsTheme: _disableThemeAnimationsForSettings(
        settings,
        brightness,
      )
          ? const PageTransitionsTheme(
              builders: <TargetPlatform, PageTransitionsBuilder>{
                TargetPlatform.android: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.iOS: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.macOS: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.windows: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.linux: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.fuchsia: _NoAnimationPageTransitionsBuilder(),
              },
            )
          : const PageTransitionsTheme(),
    );
  }

  bool _disableThemeAnimations(ThemeController controller) {
    final mode = controller.settings.themeMode;
    return controller.settings.eInkOptimized &&
        mode != AppThemeMode.dark;
  }

  bool _disableThemeAnimationsForSettings(
    AppThemeSettings settings,
    Brightness brightness,
  ) {
    return settings.eInkOptimized && brightness == Brightness.light;
  }

  Color _resolveSeedColor(AppAccentMode accentMode, Brightness brightness) {
    switch (accentMode) {
      case AppAccentMode.system:
        return brightness == Brightness.dark ? const Color(0xFF7BC4B3) : const Color(0xFF0E6B5C);
      case AppAccentMode.jade:
        return const Color(0xFF0E6B5C);
      case AppAccentMode.amber:
        return const Color(0xFF9A6A14);
      case AppAccentMode.ocean:
        return const Color(0xFF0B6E8A);
      case AppAccentMode.coral:
        return const Color(0xFFB85C38);
      case AppAccentMode.ruby:
        return const Color(0xFF9F2F4F);
      case AppAccentMode.graphite:
        return const Color(0xFF4A5568);
    }
  }
}

class _NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
