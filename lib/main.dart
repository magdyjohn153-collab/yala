import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/providers/app_provider.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await NotificationService.init();

  final provider = AppProvider();
  provider.loadAll();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const YallaDa7App(),
    ),
  );
}

class YallaDa7App extends StatelessWidget {
  const YallaDa7App({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return MaterialApp(
          title: 'Yalla Da7',
          debugShowCheckedModeBanner: false,
          theme: app.theme.toFlutterTheme(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: app.profile.onboardingDone
                ? const MainShell()
                : const OnboardingScreen(),
          ),
        );
      },
    );
  }
}
