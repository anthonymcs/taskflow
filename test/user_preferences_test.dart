import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

class _FakeUserPreferences implements UserPreferences {
  String? _storedName;

  @override
  Future<String> readName() async => _storedName ?? 'Estudiante';

  @override
  Future<void> saveName(String name) async {
    _storedName = name.trim();
  }
}

void main() {
  testWidgets('SettingsScreen muestra nombre inicial y guarda preferencia', (
    tester,
  ) async {
    final fakePrefs = _FakeUserPreferences();

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: fakePrefs)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estudiante'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Anthony');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Nombre guardado'), findsOneWidget);
    expect(await fakePrefs.readName(), 'Anthony');
  });
}
