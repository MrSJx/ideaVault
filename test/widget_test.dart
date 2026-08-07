import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:idea_vault/main.dart';

void main() {
  testWidgets('IdeaVault home screen renders', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const IdeaVaultApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('IdeaVault'), findsOneWidget);
    expect(find.text('Dictate Idea'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
