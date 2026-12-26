import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duo_artes/main.dart' as app;
import 'package:duo_artes/atlas.dart';

void main() {
  testWidgets('Engravings on the reader page', (t) async {
    final e = entries.firstWhere((a) => a.name == 'Zornhau');
    final key = GlobalKey();
    t.view.physicalSize = const Size(400, 1100);
    t.view.devicePixelRatio = 1;
    if (Platform.environment.containsKey('PROOF')) {
      await t.runAsync(() async {
        final loader = FontLoader('serif')
          ..addFont(File('C:/Windows/Fonts/times.ttf')
              .readAsBytes()
              .then((b) => ByteData.sublistView(b)));
        await loader.load();
      });
    }
    await t.pumpWidget(MaterialApp(
        theme: ThemeData(fontFamily: 'serif'),
        home: Scaffold(
            backgroundColor: app.paper,
            body: SingleChildScrollView(
                child: RepaintBoundary(
                    key: key,
                    child: ColoredBox(
                        color: app.paper,
                        child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: app.Gallery(e))))))));
    await t.runAsync(() async {
      await precacheImage(
          AssetImage(app.plates[e.name]!.first.asset), key.currentContext!);
    });
    await t.pumpAndSettle();
    final box = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    await t.runAsync(() async {
      final img = await box.toImage(pixelRatio: 1.5);
      final bytes = (await img.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
      expect(bytes.length, greaterThan(100000));
      if (Platform.environment.containsKey('PROOF'))
        File('Zornhau-1.4.png').writeAsBytesSync(bytes);
      img.dispose();
    });
  });
}
