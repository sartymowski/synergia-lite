// Generator ikon, grafik Google Play i zrzutów ekranu (docs/google-play/store-assets.md).
//
//   flutter test tool/store_assets/generate_store_assets_test.dart
//
// Zrzuty to prawdziwe ekrany aplikacji (te same widżety) renderowane przez
// silnik Fluttera w trybie DEMO — wyłącznie fikcyjne dane, bez sieci. Czcionki
// Roboto i Material Icons pochodzą z SDK Fluttera (Apache 2.0), więc obraz
// odpowiada temu, co wyświetla telefon z Androidem.
//
// Wynik:
//   android/app/src/main/res/mipmap-*/ic_launcher*.png   ikona aplikacji
//   dist/google-play/store-listing/graphics/              ikona 512, feature graphic
//   dist/google-play/store-listing/screenshots/           zrzuty telefonu 1080×2160
@Tags(['store-assets'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synergia_lite/app/app.dart';
import 'package:synergia_lite/app/build_config.dart';
import 'package:synergia_lite/app/providers.dart';
import 'package:synergia_lite/features/demo/demo_mode.dart';

/// Nazwa na grafice promocyjnej — zmień tutaj, jeśli właściciel wybierze
/// inną nazwę w Google Play (docs/google-play/policy-review.md).
const storeName = 'Synergia Lite';

const _blue = Color(0xFF2E6BD8);
const _blueDark = Color(0xFF173E8C);
const _accent = Color(0xFFFFB74D);

final _root = Directory.current.path;
String _out(String relative) => '$_root/$relative';

Future<void> _loadFonts() async {
  final sdk = File(
    Platform.resolvedExecutable,
  ).parent.parent.parent.parent.parent.parent;
  final candidates = [
    '${sdk.path}/bin/cache/artifacts/material_fonts',
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts',
  ];
  final dir = candidates
      .map(Directory.new)
      .firstWhere(
        (d) => d.existsSync(),
        orElse: () => throw StateError(
          'Nie znaleziono material_fonts w SDK: $candidates',
        ),
      );
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('${dir.path}/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-light.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey key,
  String path, {
  required double pixelRatio,
}) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(_out(path))..parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Znak aplikacji: książka z zakładką na niebieskim tle (bez elementów
/// identyfikacji Librusa). [foregroundOnly] — warstwa przednia ikony
/// adaptacyjnej (przezroczyste tło, bezpieczna strefa 66/108).
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.foregroundOnly = false, this.rounded = false});

  final bool foregroundOnly;
  final bool rounded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final s = c.biggest.shortestSide;
      final glyph = Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: s * (foregroundOnly ? 0.42 : 0.6),
            color: Colors.white,
          ),
          Positioned(
            right: s * (foregroundOnly ? 0.30 : 0.2),
            top: s * (foregroundOnly ? 0.30 : 0.2),
            child: Container(
              width: s * (foregroundOnly ? 0.10 : 0.14),
              height: s * (foregroundOnly ? 0.10 : 0.14),
              decoration: const BoxDecoration(
                color: _accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: s * (foregroundOnly ? 0.08 : 0.11),
                color: _blueDark,
              ),
            ),
          ),
        ],
      );
      if (foregroundOnly) return glyph;
      return Container(
        decoration: BoxDecoration(
          borderRadius: rounded ? BorderRadius.circular(s * 0.22) : null,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_blue, _blueDark],
          ),
        ),
        child: glyph,
      );
    },
  );
}

class FeatureGraphic extends StatelessWidget {
  const FeatureGraphic({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_blue, _blueDark],
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 72),
    child: Row(
      children: [
        const SizedBox.square(dimension: 200, child: AppMark(rounded: true)),
        const SizedBox(width: 56),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                storeName,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Oceny, plan lekcji, wiadomości\ni e-Usprawiedliwienia w jednym miejscu',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 30,
                  height: 1.3,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Nieoficjalna aplikacja dla rodziców · niezwiązana z firmą Librus',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 20,
                  color: Color(0xCCFFFFFF),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Future<void> _renderStatic(
  WidgetTester tester,
  Widget child, {
  required Size size,
  required String path,
}) async {
  final key = GlobalKey();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: key,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _capture(tester, key, path, pixelRatio: 1);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('ikona aplikacji i grafiki Google Play', (tester) async {
    addTearDown(tester.view.reset);
    const legacy = {
      'mdpi': 48.0,
      'hdpi': 72.0,
      'xhdpi': 96.0,
      'xxhdpi': 144.0,
      'xxxhdpi': 192.0,
    };
    for (final MapEntry(key: density, value: px) in legacy.entries) {
      const res = 'android/app/src/main/res';
      await _renderStatic(
        tester,
        const AppMark(rounded: true),
        size: Size(px, px),
        path: '$res/mipmap-$density/ic_launcher.png',
      );
      // Adaptacyjna: warstwa przednia 108 dp.
      final fg = px * 108 / 48;
      await _renderStatic(
        tester,
        const AppMark(foregroundOnly: true),
        size: Size(fg, fg),
        path: '$res/mipmap-$density/ic_launcher_foreground.png',
      );
    }
    await _renderStatic(
      tester,
      const AppMark(),
      size: const Size(512, 512),
      path: 'dist/google-play/store-listing/graphics/icon-512.png',
    );
    await _renderStatic(
      tester,
      const FeatureGraphic(),
      size: const Size(1024, 500),
      path:
          'dist/google-play/store-listing/graphics/feature-graphic-1024x500.png',
    );
  });

  testWidgets('zrzuty ekranu telefonu (tryb DEMO)', (tester) async {
    addTearDown(tester.view.reset);
    const dpr = 2.625; // 1080×2160 px (proporcje 2:1 — limit Google Play)
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = dpr;
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [
            ...demoOverrides(exit: () {}),
            // Zrzuty pokazują wersję release (bez narzędzi programisty).
            buildConfigProvider.overrideWithValue(
              const BuildConfig(
                debugBuild: false,
                diagnosticsDefine: false,
                backgroundSync: false,
                nativeExcuseSubmit: false,
                version: '1.0.0-beta.2+3',
              ),
            ),
          ],
          child: const SynergiaLiteApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const dir = 'dist/google-play/store-listing/screenshots';
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await _capture(tester, key, '$dir/$name.png', pixelRatio: dpr);
    }

    await shot('01-oceny');
    await tester.tap(find.text('Plan lekcji'));
    await shot('02-plan-lekcji');
    await tester.tap(find.text('Wiadomości'));
    await shot('03-wiadomosci');
    await tester.tap(find.textContaining('Wycieczka klasowa — zgody'));
    await shot('04-wiadomosc');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usprawiedliwienia'));
    await shot('05-usprawiedliwienia');
    await tester.tap(find.byTooltip('Ustawienia'));
    await shot('06-ustawienia');
  });
}
