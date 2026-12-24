import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picora/app/app.dart';
import 'package:picora/app/providers/app_providers.dart';
import 'package:picora/core/widgets/picora_empty_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PicoraEmptyState displays title, message, and triggers action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PicoraEmptyState(
            icon: Icons.photo_library_outlined,
            title: 'No photos yet',
            message: 'Add a shot to begin.',
            actionLabel: 'Import',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No photos yet'), findsOneWidget);
    expect(find.text('Add a shot to begin.'), findsOneWidget);
    await tester.tap(find.text('Import'));
    expect(tapped, isTrue);
  });

  testWidgets('PicoraApp renders Gallery and switches across primary tabs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const PicoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Picora'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    expect(find.text('Botanical & Still'), findsOneWidget);
    expect(find.text('Quiet Architecture'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Browse by tag'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Grid columns'), findsOneWidget);
  });
}
