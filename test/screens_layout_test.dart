import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinplay/screens/age_gate_screen.dart';
import 'package:sinplay/screens/game_category_screen.dart';
import 'package:sinplay/screens/game_mode_screen.dart';
import 'package:sinplay/services/storage_service.dart';
import 'package:sinplay/state/game_controller.dart';
import 'package:sinplay/state/settings_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    storage = StorageService(prefs);
  });

  testWidgets('AgeGateScreen renders all cards, checkboxes, and buttons', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: MaterialApp(
          home: AgeGateScreen(onPassed: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A LITTLE PLAY. A LOT OF SPARK.'), findsOneWidget);
    expect(find.text('18+'), findsOneWidget);
    expect(find.text('BEFORE WE BEGIN'), findsOneWidget);
    expect(find.text('Date of birth'), findsOneWidget);
    expect(find.text('DAY'), findsOneWidget);
    expect(find.text('MONTH'), findsOneWidget);
    expect(find.text('YEAR'), findsOneWidget);
    expect(find.text('Confirm & continue'), findsOneWidget);
  });

  testWidgets('GameModeSelectScreen renders all 3 modes and continue button', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: GameModeSelectScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SAATH BAITHE'), findsOneWidget);
    expect(find.text('LONG DISTANCE'), findsOneWidget);
    expect(find.text('Unknown Player'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('GameCategoryScreen renders all 3 categories and CTA button', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsController>(
            create: (_) => SettingsController(storage),
          ),
          ChangeNotifierProvider<GameController>(
            create: (_) => GameController(),
          ),
        ],
        child: const MaterialApp(
          home: GameCategoryScreen(gameMode: AppGameMode.together),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Truth & Dare'), findsOneWidget);
    expect(find.text('Jenga Challenge'), findsOneWidget);
    expect(find.text('Roleplay'), findsOneWidget);
    expect(find.text("Let’s play Truth & Dare"), findsOneWidget);
  });
}
