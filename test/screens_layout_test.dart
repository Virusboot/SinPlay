import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinplay/screens/age_gate_screen.dart';
import 'package:sinplay/screens/game_category_screen.dart';
import 'package:sinplay/screens/game_mode_screen.dart';
import 'package:sinplay/screens/game_summary_screen.dart';
import 'package:sinplay/screens/jenga_game_screen.dart';
import 'package:sinplay/screens/roleplay_game_screen.dart';
import 'package:sinplay/screens/start_game_screen.dart';
import 'package:sinplay/screens/truth_dare_screen.dart';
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

  testWidgets('StartGameScreen renders headline, dice image, and Start Game CTA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: StartGameScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A LITTLE PLAY. A LOT OF SPARK.'), findsOneWidget);
    expect(find.text('18+'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('TOGETHER OR MILES APART'), findsOneWidget);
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

  testWidgets('GameModeSelectScreen renders all 3 modes without continue button', (tester) async {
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
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('GameCategoryScreen renders all 3 categories without CTA button', (tester) async {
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
    expect(find.text("Let’s play Truth & Dare"), findsNothing);
  });

  testWidgets('TruthDareScreen starts on roll view and renders challenge view', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: TruthDareScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Truth & Dare'), findsOneWidget);
    expect(find.text('ROUND 01 / 10'), findsOneWidget);
    expect(find.text('Truth or Dare?'), findsOneWidget);
    expect(find.text('Roll Dice'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: TruthDareScreen(
            key: ValueKey('challenge'),
            initialView: TruthDareView.challenge,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DARE'), findsOneWidget);
    expect(find.text('+20 POINTS'), findsOneWidget);
    expect(find.text('Challenge complete'), findsOneWidget);
    expect(find.text('Skip — no pressure'), findsOneWidget);
    expect(find.text('End game'), findsOneWidget);
  });

  testWidgets('JengaGameScreen renders header, tower sticker, number pill, and CTA button', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: JengaGameScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jenga Challenge'), findsOneWidget);
    expect(find.text('ROUND 04 / 10'), findsOneWidget);
    expect(find.text('Saath Baithe'), findsOneWidget);
    expect(find.text('Your turn, Aanya'), findsOneWidget);
    expect(find.text('Aanya • 120 pts'), findsOneWidget);
    expect(find.text('Rohan • 100 pts'), findsOneWidget);
    expect(find.text('YOU ROLLED A 5'), findsOneWidget);
    expect(find.text('A little courage?'), findsOneWidget);
    expect(find.text('Write Number 1 to 100 :'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('Pull block any number'), findsOneWidget);
    expect(find.text('End game'), findsOneWidget);
  });

  testWidgets('JengaGameScreen challenge view renders kiss dare, timer, and challenge complete', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: JengaGameScreen(initialView: JengaGameView.challenge),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jenga Challenge'), findsOneWidget);
    expect(find.text('ROUND 04 / 10'), findsOneWidget);
    expect(find.text('Saath Baithe'), findsOneWidget);
    expect(find.text('Your turn, Aanya'), findsOneWidget);
    expect(find.text('Aanya • 120 pts'), findsOneWidget);
    expect(find.text('Rohan • 100 pts'), findsOneWidget);
    expect(find.text('DARE'), findsOneWidget);
    expect(find.text('+20 POINTS'), findsOneWidget);
    expect(find.text('Kiss each other for 2 minutes'), findsOneWidget);
    expect(find.text('Timer running'), findsOneWidget);
    expect(find.text('Challenge complete'), findsOneWidget);
    expect(find.text('Skip — no pressure'), findsOneWidget);
    expect(find.text('End game'), findsOneWidget);
  });

  testWidgets('RoleplayGameScreen renders header, masks sticker, role pills, and Start Story CTA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: RoleplayGameScreen(initialView: RoleplayScreenView.setup),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Roleplay'), findsOneWidget);
    expect(find.text('ROUND 04 / 10'), findsOneWidget);
    expect(find.text('Saath Baithe'), findsOneWidget);
    expect(find.text('Your turn, Aanya'), findsOneWidget);
    expect(find.text('Aanya • 120 pts'), findsOneWidget);
    expect(find.text('Rohan • 100 pts'), findsOneWidget);
    expect(find.text('Select Role'), findsOneWidget);
    expect(find.text('Doctor'), findsOneWidget);
    expect(find.text('Nurse'), findsOneWidget);
    expect(find.text('Start Story'), findsOneWidget);
    expect(find.text('End game'), findsOneWidget);
  });

  testWidgets('RoleplayGameScreen storyPlay view renders Doctor & Nurse header, story script, 02:00 timer, and Finish story CTA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: RoleplayGameScreen(initialView: RoleplayScreenView.storyPlay),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Roleplay'), findsOneWidget);
    expect(find.text('ROUND 04 / 10'), findsOneWidget);
    expect(find.text('Saath Baithe'), findsOneWidget);
    expect(find.text('Your turn, Aanya'), findsOneWidget);
    expect(find.text('Aanya • 120 pts'), findsOneWidget);
    expect(find.text('Rohan • 100 pts'), findsOneWidget);
    expect(find.text('Doctor'), findsOneWidget);
    expect(find.text('Nurse'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('Start story'), findsOneWidget);
    expect(find.text('Finish story'), findsOneWidget);
    expect(find.text('Skip — no pressure'), findsOneWidget);
    expect(find.text('End game'), findsOneWidget);
  });

  testWidgets('GameSummaryScreen renders SinPlay logo, trophy, stats card, and Play Again CTA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(storage),
        child: const MaterialApp(
          home: GameSummaryScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Well played,'), findsOneWidget);
    expect(find.text('great company.'), findsOneWidget);
    expect(find.text('The best part? The stories you made.'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('TURNS'), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
    expect(find.text('POINTS'), findsOneWidget);
    expect(find.text('18m'), findsOneWidget);
    expect(find.text('PLAYED'), findsOneWidget);
    expect(find.text("TONIGHT'S SPARK"), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
    expect(find.text('Aanya'), findsOneWidget);
    expect(find.text('140 pts'), findsOneWidget);
    expect(find.text('02'), findsOneWidget);
    expect(find.text('Rohan'), findsOneWidget);
    expect(find.text('100 pts'), findsOneWidget);
    expect(find.text('Play Again'), findsOneWidget);
    expect(find.text('Try another game'), findsOneWidget);
    expect(find.text('Back home'), findsOneWidget);
  });
}
