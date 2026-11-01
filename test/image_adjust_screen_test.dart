import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:microzed/l10n/app_localizations.dart';
import 'package:microzed/screens/image_adjust_screen.dart';

Future<Uint8List> _redImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, 64, 64),
    Paint()..color = const Color(0xFFFF0000),
  );
  final image = await recorder.endRecording().toImage(64, 64);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('편집기 확인 버튼으로 조절된 이미지(PNG)를 반환한다', (tester) async {
    // 이미지 디코드/렌더는 실제 엔진 비동기라 FakeAsync를 우회해야 한다.
    final imageBytes = (await tester.runAsync(_redImage))!;
    Uint8List? popped;

    late final BuildContext buttonContext;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          buttonContext = context;
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  popped = await Navigator.of(buttonContext).push<Uint8List>(
                    MaterialPageRoute(
                      builder: (_) => ImageAdjustScreen(
                        imageBytes: imageBytes,
                        initialAspect: 1,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pump();
    // 편집기 내부의 이미지 디코드가 끝나길 실제 비동기로 잠깐 기다린 뒤 프레임을 돌린다.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ImageAdjustScreen), findsOneWidget);

    // 확인 버튼(ElevatedButton) 탭 → 프레임 영역을 PNG로 렌더링해 반환.
    await tester.tap(find.byType(ElevatedButton));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();
    await tester.pump();

    expect(popped, isNotNull);
    expect(popped!.lengthInBytes, greaterThan(0));
    // PNG 시그니처
    expect(popped!.sublist(0, 4), const [137, 80, 78, 71]);
  }, timeout: const Timeout(Duration(seconds: 60)));
}
