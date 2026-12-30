import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pijat_kita/widgets/pk_logo.dart';

/// Merender master app icon (1024x1024) dari logo vektor PijatKita.
///
/// Jalankan `flutter test --update-goldens test/icon_test.dart` untuk
/// memperbarui `test/goldens/app_icon.png`, lalu turunkan ukurannya ke
/// mipmap Android & ikon web.
void main() {
  testWidgets('render app icon master', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          key: const Key('icon-root'),
          color: const Color(0xFF0B121F),
          alignment: Alignment.center,
          child: const PkLogoTile(size: 760, glow: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(const Key('icon-root')),
      matchesGoldenFile('goldens/app_icon.png'),
    );
  });
}
