import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'themes/app_theme.dart';
import 'config/app_router.dart';
import 'modules/settings/viewmodels/theme_viewmodel.dart';
import 'modules/settings/viewmodels/locale_viewmodel.dart';
import 'modules/dashboard/viewmodels/calculator_viewmodel.dart';
import 'widgets/draggable_calculator.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final fontFamily = ref.watch(fontFamilyProvider);
    final locale = ref.watch(localeProvider);
    final calculatorState = ref.watch(globalCalculatorProvider);

    return MaterialApp.router(
      title: 'Enterprise POS',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.lightTheme(locale.languageCode == 'ur' ? 'Noto Nastaliq Urdu' : fontFamily),
      darkTheme: AppTheme.darkTheme(locale.languageCode == 'ur' ? 'Noto Nastaliq Urdu' : fontFamily),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => Stack(
        children: [
          ResponsiveBreakpoints.builder(
            child: child!,
            breakpoints: [
              const Breakpoint(start: 0, end: 450, name: MOBILE),
              const Breakpoint(start: 451, end: 800, name: TABLET),
              const Breakpoint(start: 801, end: 1920, name: DESKTOP),
              const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
            ],
          ),
          if (calculatorState.isVisible)
            DraggableCalculator(
              initialPosition: const Offset(50, 100),
              onClose: () => ref.read(globalCalculatorProvider.notifier).hide(),
            ),
          _GlobalCalculatorTrigger(),
        ],
      ),
    );
  }
}

class _GlobalCalculatorTrigger extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      right: 16,
      bottom: 100,
      child: FloatingActionButton.small(
        onPressed: () => ref.read(globalCalculatorProvider.notifier).toggle(),
        child: const Icon(Icons.calculate_rounded),
      ),
    );
  }
}
