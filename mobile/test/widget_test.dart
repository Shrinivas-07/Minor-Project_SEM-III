import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clearpath_mobile/config/app_theme.dart';
import 'package:clearpath_mobile/main.dart';
import 'package:clearpath_mobile/screens/auth_screen.dart';
import 'package:clearpath_mobile/screens/career_detail_screen.dart';
import 'package:clearpath_mobile/services/local_data_repository.dart';
import 'package:clearpath_mobile/services/local_storage_service.dart';
import 'package:clearpath_mobile/state/app_state.dart';
import 'package:clearpath_mobile/widgets/formatted_ai_message.dart';

Future<AppState> _createBootstrappedState(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  late AppState state;
  await tester.runAsync(() async {
    final storage = await LocalStorageService.create();
    final repository = LocalDataRepository();
    state = AppState(repository: repository, storage: storage);
    await state.bootstrap(skipRemoteSync: true);
  });
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FormattedAiMessage strips raw markdown hashes and asterisks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FormattedAiMessage(
            content:
                '### Topic: Career Roadmap\n---\n- Build **real projects**\n1. Master `Python` first',
          ),
        ),
      ),
    );

    expect(find.textContaining('###'), findsNothing);
    expect(find.textContaining('**'), findsNothing);
    expect(find.textContaining('Topic: Career Roadmap'), findsOneWidget);
  });

  testWidgets('ClearPathApp loads catalog and navigates across all 5 tabs', (
    WidgetTester tester,
  ) async {
    final state = await _createBootstrappedState(tester);

    await tester.pumpWidget(ClearPathApp(appState: state));
    await tester.pump();

    expect(find.text('Start Assessment'), findsOneWidget);
    expect(find.text('AI Advisor'), findsOneWidget);

    await tester.tap(find.text('Matrix'));
    await tester.pump();
    expect(find.text('36-Trait Matrix Engine'), findsOneWidget);

    await tester.tap(find.text('Careers'));
    await tester.pump();
    expect(find.textContaining('Career Atlas (82/82)'), findsOneWidget);

    await tester.tap(find.text('Resources'));
    await tester.pump();
    expect(find.text('Resources & Roadmaps'), findsOneWidget);

    await tester.tap(find.text('Workspace'));
    await tester.pump();
    expect(find.text('Scholar Workspace'), findsOneWidget);
    expect(find.text('36-Trait Diagnostic'), findsOneWidget);
    expect(find.text('Credentials & Security'), findsOneWidget);
  });

  testWidgets('CareerDetailScreen renders full 4 editorial chapters', (
    WidgetTester tester,
  ) async {
    final state = await _createBootstrappedState(tester);
    final firstId = state.careers.first.id;

    await tester.pumpWidget(
      AppStateScope(
        notifier: state,
        child: MaterialApp(
          theme: AppTheme.buildTheme(),
          home: CareerDetailScreen(careerId: firstId),
        ),
      ),
    );
    await tester.pump();

    final verticalScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('The Daily Reality'),
      250,
      scrollable: verticalScroll,
    );
    expect(find.text('The Daily Reality'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cognitive Architecture'),
      250,
      scrollable: verticalScroll,
    );
    expect(find.text('Cognitive Architecture'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Civilizational Value'),
      250,
      scrollable: verticalScroll,
    );
    expect(find.text('Civilizational Value'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("The Master's Library"),
      250,
      scrollable: verticalScroll,
    );
    expect(find.text("The Master's Library"), findsOneWidget);
  });

  testWidgets('AuthScreen renders Sign In, Create, and Reset modes cleanly', (
    WidgetTester tester,
  ) async {
    final state = await _createBootstrappedState(tester);

    await tester.pumpWidget(
      AppStateScope(
        notifier: state,
        child: MaterialApp(
          theme: AppTheme.buildTheme(),
          home: const AuthScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Sign In to Workspace'), findsOneWidget);

    await tester.tap(find.text('Create'));
    await tester.pump();
    expect(find.text('Send 6-Digit Email OTP'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('Send Password Reset OTP'), findsOneWidget);
  });
}
