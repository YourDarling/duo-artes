import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duo_artes/main.dart' as app;

void main() {
  testWidgets('Sixteen illustrated chapters and links', (t) async {
    t.view.physicalSize = const Size(320, 680);
    t.view.devicePixelRatio = 1;
    expect(app.ideas.length, 16);
    for (int i = 0; i < 16; i++) {
      await t
          .pumpWidget(MaterialApp(home: app.Book(100 + i, key: ValueKey(i))));
      await t.pumpAndSettle();
      expect(find.text(app.ideas[i].question), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      final b = find.textContaining('Из энциклопедии');
      await t.ensureVisible(b);
      await t.pumpAndSettle();
      await t.tap(b);
      await t.pumpAndSettle();
      expect(find.text('Чему учит'), findsOneWidget);
      await t.tap(find.byTooltip('Назад'));
      await t.pumpAndSettle();
    }
  });
  testWidgets('Topic search and sequential reading', (t) async {
    app.main();
    await t.pumpAndSettle();
    Future<void> tap(String s) async {
      final f = find.text(s);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('База знаний · 16 наставлений');
    await t.enterText(find.byType(TextField), 'Фаррелл');
    await t.pumpAndSettle();
    expect(find.text('Честь и долг'), findsNothing);
    await tap('Различать через касание');
    await tap('Далее · Быстрота восприятия');
    await tap('К указателю идей');
    expect(find.text('Фаррелл'), findsOneWidget);
    await tap('Указатель источников');
    expect(find.byType(SelectableText), findsNWidgets(11));
  });
}
