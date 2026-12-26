import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duo_artes/main.dart' as app;
import 'package:duo_artes/atlas.dart';

void main() {
  testWidgets('Directory, filter, search and return', (t) async {
    t.view.physicalSize = const Size(340, 700);
    t.view.devicePixelRatio = 1;
    app.main();
    await t.pumpAndSettle();
    Future<void> tap(String s) async {
      final f = find.text(s);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Энциклопедия школ');
    await tap('Стойки');
    expect(find.textContaining('Winden'), findsNothing);
    await t.enterText(find.byType(TextField), 'бык');
    await t.pumpAndSettle();
    await tap('Ochs\nБык');
    await tap('Далее · Pflug');
    expect(find.text('Плуг'), findsOneWidget);
    await tap('К списку');
    expect(find.text('бык'), findsOneWidget);
    await t.tap(find.byTooltip('Оглавление'));
    await t.pumpAndSettle();
    await tap('Один эпизод, два взгляда');
    for (final c in cases) {
      for (final n in [c.$3, c.$5]) {
        await tap(n);
        expect(find.text('Чему учит'), findsOneWidget);
        await t.tap(find.byTooltip('Назад'));
        await t.pumpAndSettle();
      }
    }
  });
  testWidgets('All 32 entries render', (t) async {
    expect(entries.length, 32);
    for (int i = 0; i < entries.length; i++) {
      await t.pumpWidget(MaterialApp(home: app.Book(i + 10, key: ValueKey(i))));
      expect(find.text(entries[i].lesson), findsOneWidget);
      expect(find.text(refs[entries[i].ref]), findsOneWidget);
    }
  });
}
