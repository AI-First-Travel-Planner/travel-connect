// TASK-041 · TC-05, TC-16 và phần chia sẻ của seam `lib/core/export/`.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/export/pdf_document_builder.dart';
import 'package:travel_connect/core/result/result.dart';

PdfPageSpec _spec({required int days, required int stopsPerDay}) => PdfPageSpec(
  header: const [
    PdfLine('Lịch trình Đà Nẵng', style: PdfLineStyle.title),
    PdfLine('12/12 – 16/12/2026 · 2 người'),
  ],
  columns: const [
    PdfColumn('Giờ', flex: 15),
    PdfColumn('Điểm dừng', flex: 50),
    PdfColumn('Chi phí ước tính', flex: 35, alignEnd: true),
  ],
  rows: [
    for (var d = 1; d <= days; d++) ...[
      PdfGroupRow('Ngày $d · ${11 + d}/12'),
      for (var s = 0; s < stopsPerDay; s++)
        PdfCellRow([
          const PdfCell('08:00'),
          PdfCell('Bún chả cá Ông Tư, Ngũ Hành Sơn, đường Nguyễn Tất Thành $s'),
          s.isEven ? const PdfCell('100.000 đ') : const PdfCell('chưa gồm', italic: true),
        ]),
    ],
  ],
  footer: const [
    PdfLine('Tổng ước tính 700.000 đ', style: PdfLineStyle.strong),
    PdfLine('Ước tính chưa đủ'),
  ],
);

int _pages(Uint8List bytes) =>
    RegExp(r'/Type\s*/Page(?![s\w])').allMatches(String.fromCharCodes(bytes)).length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  group('TC-05 · buildA4Pdf với phông thật từ asset', () {
    late PdfFonts fonts;
    setUpAll(() async => fonts = await PdfFonts.load());

    test('5 ngày, 30 dòng tiếng Việt: ra tệp PDF', () async {
      final bytes = await buildA4Pdf(_spec(days: 5, stopsPerDay: 6), fonts);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(_pages(bytes), greaterThanOrEqualTo(1));
    });

    test('bảng dài: tự sang trang', () async {
      final bytes = await buildA4Pdf(_spec(days: 30, stopsPerDay: 30), fonts);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(_pages(bytes), greaterThan(20));
    });
  });

  group('TC-16 · save qua kênh hệ thống', () {
    const channel = MethodChannel('vn.travelconnect.app/files');
    final bytes = Uint8List.fromList([1, 2, 3]);
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('hệ thống đổi tên: Saved với tên thật, gửi đủ tên, bytes, MIME', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return 'Lich-trinh-Da-Nang (1).pdf';
      });
      final outcome = await const FileExportService().save('Lich-trinh-Da-Nang.pdf', bytes, 'application/pdf');
      expect(outcome, isA<Saved>().having((s) => s.fileName, 'fileName', 'Lich-trinh-Da-Nang (1).pdf'));
      expect(calls.single.method, 'save');
      expect(calls.single.arguments, {
        'fileName': 'Lich-trinh-Da-Nang.pdf',
        'bytes': bytes,
        'mimeType': 'application/pdf',
      });
    });

    test('người dùng thoát hộp thoại: SaveCancelled', () async {
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      expect(await const FileExportService().save('a.pdf', bytes, 'application/pdf'), isA<SaveCancelled>());
    });

    test('PlatformException: SaveFailed', () async {
      messenger.setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: 'write_failed'));
      expect(await const FileExportService().save('a.pdf', bytes, 'application/pdf'), isA<SaveFailed>());
    });

    test('MissingPluginException: SaveFailed', () async {
      expect(await const FileExportService().save('a.pdf', bytes, 'application/pdf'), isA<SaveFailed>());
    });
  });

  group('share · ghi tệp tạm rồi mở bảng chia sẻ', () {
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
    late Directory temp;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('tc041');
      messenger.setMockMethodCallHandler(paths, (_) async => temp.path);
    });
    tearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(shareChannel, null);
      temp.deleteSync(recursive: true);
    });

    test('tệp đúng tên và nội dung; lần sau dọn tệp lần trước, không đụng tệp khác trong vùng tạm', () async {
      final shared = <String>[];
      final mimeTypes = <String>[];
      messenger.setMockMethodCallHandler(shareChannel, (call) async {
        final args = call.arguments as Map;
        shared.add((args['paths'] as List).single as String);
        mimeTypes.add((args['mimeTypes'] as List).single as String);
        return 'dev.fluttercommunity.plus/share/unavailable';
      });
      final other = File('${temp.path}/khac.txt')..writeAsStringSync('giữ');

      final first = await const FileExportService().share('mot.pdf', Uint8List.fromList([1]), 'application/pdf');
      expect(first, isA<Ok<void>>());
      expect(shared.single.replaceAll(r'\', '/'), endsWith('/mot.pdf'));
      expect(File(shared.single).readAsBytesSync(), [1]);
      expect(mimeTypes, ['application/pdf']);

      await const FileExportService().share('hai.pdf', Uint8List.fromList([2]), 'application/pdf');
      expect(File(shared.first).existsSync(), isFalse);
      expect(File(shared.last).readAsBytesSync(), [2]);
      expect(other.existsSync(), isTrue);
    });

    test('không mở được bảng chia sẻ: Err, không ném lỗi', () async {
      messenger.setMockMethodCallHandler(shareChannel, (_) async => throw PlatformException(code: 'x'));
      expect(await const FileExportService().share('a.pdf', Uint8List(1), 'application/pdf'), isA<Err<void>>());
    });
  });
}
