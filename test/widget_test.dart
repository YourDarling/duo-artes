import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:duo_artes/main.dart' as app;
import 'package:duo_artes/content.dart';

void main() {
  for (int a = 0; a < 3; a++) {
    testWidgets('choice $a', (t) async {
      t.view.physicalSize = const Size(360, 740);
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

      await tap('Узнать за шесть вопросов');
      await tap('Оба близки');
      await tap('Вернуться на шаг');
      for (final q in quiz) {
        await tap(a == 0 ? 'Оба близки' : q[a]);
      }
      expect(
          find.text([
            'Тебе близки обе школы',
            'Начни с Лихтенауэра',
            'Начни с Фиоре'
          ][a]),
          findsOneWidget);
      for (final i in [1, 2]) {
        await tap('${roman[i - 1]}   ·   ${schools[i]}');
        expect(find.text(laws[i].last), findsOneWidget);
        await t.tap(find.byTooltip('Назад'));
        await t.pumpAndSettle();
      }
      await tap('Пройти заново');
      expect(find.text(quiz[0][0]), findsOneWidget);
    });
  }
}

