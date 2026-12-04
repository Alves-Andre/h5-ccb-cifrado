import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:h5_ccb_cifra/main.dart';

void main() {
  testWidgets('H5CcbCifraApp renders branded home screen and navigates to Acordes',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const H5CcbCifraApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('H5 CCB Cifra'), findsOneWidget);
    expect(find.text('Pesquisar'), findsOneWidget);
    expect(find.text('Hinário'), findsOneWidget);
    expect(find.text('Favoritos'), findsOneWidget);
    expect(find.text('Acordes'), findsOneWidget);

    // Navega para a aba Acordes
    await tester.tap(find.text('Acordes'));
    await tester.pumpAndSettle();

    expect(find.text('Principais acordes para violão'), findsOneWidget);
    expect(find.text('Maiores'), findsOneWidget);
    expect(find.text('Menores'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Dó Maior'), findsOneWidget);

    // Abre o modal de detalhes de um acorde sem overflow
    await tester.tap(find.text('Dó Maior'));
    await tester.pumpAndSettle();

    expect(find.text('Notas do acorde'), findsOneWidget);
    expect(find.text('Dó • Mi • Sol'), findsOneWidget);
  });
}
