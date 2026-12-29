import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_facil/app.dart';
import 'package:qr_facil/data/app_store.dart';
import 'package:qr_facil/screens/result_screen.dart';
import 'package:qr_facil/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('histórico persiste e não duplica por padrão', () async {
    final store = await AppStore.open();
    store.add('a', EntrySource.scanned);
    store.add('b', EntrySource.scanned);
    store.add('a', EntrySource.scanned);
    expect(store.entries.map((e) => e.content), ['a', 'b']);

    final reopened = await AppStore.open();
    expect(reopened.entries.map((e) => e.content), ['a', 'b']);
  });

  test('limpar o histórico mantém os favoritos', () async {
    final store = await AppStore.open();
    final kept = store.add('a', EntrySource.generated);
    store.add('b', EntrySource.generated);
    store.toggleFavorite(kept);
    store.clearHistory();
    expect(store.entries, [kept]);
  });

  testWidgets('gerar um link salva no histórico', (tester) async {
    final store = await AppStore.open();
    await tester.pumpWidget(
      QrFacilApp(store: store, theme: buildTheme(useGoogleFonts: false)),
    );

    await tester.tap(find.text('Link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'exemplo.com');
    await tester.tap(find.text('Gerar QR Code'));
    await tester.pumpAndSettle();

    expect(find.byType(ResultScreen), findsOneWidget);
    expect(store.entries.single.content, 'https://exemplo.com');
  });

  testWidgets('a barra de status usa texto claro em todas as telas', (
    tester,
  ) async {
    final store = await AppStore.open();
    await tester.pumpWidget(
      QrFacilApp(store: store, theme: buildTheme(useGoogleFonts: false)),
    );
    await tester.pumpAndSettle();

    void expectLightStatusBar() {
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );
      expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);
      expect(
        SystemChrome.latestStyle?.systemNavigationBarColor,
        Colors.transparent,
      );
    }

    expectLightStatusBar();
    await tester.tap(find.text('Link'));
    await tester.pumpAndSettle();
    expectLightStatusBar();
  });

  testWidgets('a imagem exportada é um PNG', (tester) async {
    final bytes = await tester.runAsync(() => renderQrPng('teste'));
    expect(bytes!.sublist(1, 4), 'PNG'.codeUnits);
  });
}
