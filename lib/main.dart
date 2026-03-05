import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/notifications/background_fetch_worker.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/news/presentation/pages/home_page.dart';
import 'features/news/presentation/providers/notification_provider.dart';
import 'injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await initializeDependencies();

  await NotificationService.instance.initialize();

  await BackgroundFetchWorker.initialize();

  runApp(const ProviderScope(child: DailyLedger()));
}

class DailyLedger extends ConsumerWidget {
  const DailyLedger({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<NotificationSettings>(notificationSettingsProvider, (
      previous,
      next,
    ) {
      if (previous == null && next.enabled) {
        BackgroundFetchWorker.registerPeriodicFetch(hours: next.intervalHours);
      }
    });

    return MaterialApp(
      title: 'Daily Ledger',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
