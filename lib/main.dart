import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/lock_screen.dart';
import 'screens/splash_screen.dart';
import 'services/ads_service.dart';
import 'services/storage_service.dart';
import 'state/game_controller.dart';
import 'state/online_controller.dart';
import 'state/settings_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('SinPlay: initializing SystemChrome...');
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.night,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  debugPrint('SinPlay: loading StorageService...');
  final storage = await StorageService.create();
  debugPrint('SinPlay: launching runApp...');
  runApp(SinPlayApp(storage: storage));

  // Ads start after the first frame so they never delay app launch.
  // Only starts once the user is 18+ confirmed.
  if (storage.ageConfirmed) {
    AdsService.instance.init();
  }
}

class SinPlayApp extends StatelessWidget {
  const SinPlayApp({super.key, required this.storage});

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController(storage),
        ),
        ChangeNotifierProvider<GameController>(
          create: (_) => GameController(),
        ),
        ChangeNotifierProvider<OnlineGameController>(
          create: (ctx) => OnlineGameController(ctx.read<SettingsController>()),
        ),
      ],
      child: MaterialApp(
        title: 'SinPlay',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final clampedScale = mq.textScaler.clamp(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.15,
          );
          return MediaQuery(
            data: mq.copyWith(textScaler: clampedScale),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const _Root(),
      ),
    );
  }
}

/// Age gate, then PIN lock, then home. Re-locks when the app goes to background.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final online = context.read<OnlineGameController>();
    if (state == AppLifecycleState.resumed) {
      // Back from the Telegram call: make sure the room connection is alive.
      online.onResumed();
    }
    // Don't lock because of a full-screen ad, or while a Long Distance room
    // is open (you are probably just checking the Telegram call).
    if (state == AppLifecycleState.paused &&
        !AdsService.instance.adShowing &&
        !online.active) {
      context.read<SettingsController>().lockNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    if (settings.hasPin && !settings.unlocked) {
      return LockScreen(onUnlocked: () {});
    }
    // Starts with Screen 1: Red/Maroon Splash Screen
    return const SplashScreen();
  }
}
