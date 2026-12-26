import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duo_artes/main.dart' as app;
import 'package:duo_artes/atlas.dart';

void main() {
  test('All guards and techniques have complete illustrations', () {
    final selected = entries.where((e) => e.kind != 'Принципы');
    expect(selected.length, 24);
    for (final e in selected) {
      expect(app.plates[e.name]!.length, e.kind == 'Стойки' ? 1 : 3);
    }
  });
  testWidgets('View the plates and change frame', (t) async {
    final e = entries.firstWhere((a) => a.name == 'Winden');
    await t.pumpWidget(MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: app.Gallery(e)))));
    await t.pumpAndSettle();
    await t.tap(find.byType(app.Plate).first);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Следующий кадр'));
    await t.pumpAndSettle();
    expect(find.text('Winden   ·   2 / 3'), findsOneWidget);
    await t.tap(find.byTooltip('Предыдущий кадр'));
    await t.pumpAndSettle();
    expect(find.text('Winden   ·   1 / 3'), findsOneWidget);
  });
  test('Every print is present and all 52 frames fit', () async {
    final frames = app.plates.values.expand((row) => row).toList();
    expect(frames.length, 52);
    for (final sheet in frames.map((f) => f.asset).toSet()) {
      final data = await rootBundle.load(sheet);
      final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      final image = (await codec.getNextFrame()).image;
      for (final f in frames.where((f) => f.asset == sheet)) {
        expect(f.area.right, lessThanOrEqualTo(image.width));
        expect(f.area.bottom, lessThanOrEqualTo(image.height));
        expect(f.area.shortestSide, greaterThan(350));
      }
      image.dispose();
      codec.dispose();
    }
  });
}
