// TASK-178 · TC-T178-1 → 3: mức quyền, cờ đã từ chối, tham số gửi `photo_manager`; đọc trang, ảnh nhỏ, ảnh gốc, dọn cache.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/storage/flag_store.dart';

import '../../support/fake_photo_library.dart';

const _channel = MethodChannel('com.fluttercandies/photo_manager');
const _flag = 'photos.permissionDenied';

// Số của `PermissionState` trên kênh.
const _denied = 2;
const _authorized = 3;
const _limited = 4;

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late Map<String, Object? Function(Map<Object?, Object?> args)> replies;
  late List<MethodCall> calls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    replies = {};
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      final reply = replies[call.method];
      return reply == null ? null : reply((call.arguments as Map?) ?? const {});
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  Map<Object?, Object?> argsOf(String method) => calls.singleWhere((c) => c.method == method).arguments as Map;
  Object? thrown(_) => throw PlatformException(code: 'x');
  Future<String?> flag() async => (await FlagStore.open())!.getString(_flag);
  Map<String, Object?> asset(String id) => {'id': id, 'type': 1, 'width': 0, 'height': 0};
  void answerAlbum(int count, List<Map<String, Object?>> Function(int page) page) {
    replies['getAssetPathList'] = (_) => {
      'data': [
        {'id': 'isAll', 'name': 'Recent', 'assetCount': count, 'isAll': true},
      ],
    };
    replies['getAssetCountFromPath'] = (_) => count;
    replies['getAssetListPaged'] = (args) => {'data': page(args['page']! as int)};
  }

  group('TC-T178-1 · đọc mức quyền, không mở hộp nào', () {
    Future<PhotoAccess> read(Object? Function(Map<Object?, Object?>) reply, {bool denied = false}) async {
      SharedPreferences.setMockInitialValues(denied ? {_flag: '1'} : {});
      replies['getPermissionState'] = reply;
      final access = await DevicePhotoLibrary().access();
      expect(calls.map((c) => c.method).toSet(), {'getPermissionState'});
      return access;
    }

    test('từ chối, chưa có cờ: chưa hỏi', () async => expect(await read((_) => _denied), PhotoAccess.notAsked));
    test('từ chối, có cờ: bị từ chối', () async {
      expect(await read((_) => _denied, denied: true), PhotoAccess.denied);
    });
    test('một số ảnh', () async => expect(await read((_) => _limited), PhotoAccess.limited));
    test('tất cả', () async => expect(await read((_) => _authorized), PhotoAccess.all));
    test('ném lỗi: bị từ chối', () async => expect(await read(thrown), PhotoAccess.denied));
  });

  group('TC-T178-2 · xin quyền và cờ', () {
    test('bị từ chối thì ghi cờ', () async {
      replies['requestPermissionExtend'] = (_) => _denied;
      expect(await DevicePhotoLibrary().request(), PhotoAccess.denied);
      expect(await flag(), '1');
    });

    test('được phép thì không ghi cờ', () async {
      for (final (state, access) in [(_authorized, PhotoAccess.all), (_limited, PhotoAccess.limited)]) {
        replies['requestPermissionExtend'] = (_) => state;
        expect(await DevicePhotoLibrary().request(), access);
        expect(await flag(), isNull);
      }
    });

    test('hộp của Android lỗi: coi là từ chối, không ghi cờ', () async {
      replies['requestPermissionExtend'] = thrown;
      expect(await DevicePhotoLibrary().request(), PhotoAccess.denied);
      expect(await flag(), isNull);
    });

    test('có cờ nhưng quyền đã bật trong Cài đặt: tất cả', () async {
      SharedPreferences.setMockInitialValues({_flag: '1'});
      replies['getPermissionState'] = (_) => _authorized;
      expect(await DevicePhotoLibrary().access(), PhotoAccess.all);
    });

    test('không mở được kho cờ: chưa hỏi; từ chối vẫn trả từ chối', () async {
      final library = DevicePhotoLibrary(openFlags: () async => null);
      replies['getPermissionState'] = (_) => _denied;
      replies['requestPermissionExtend'] = (_) => _denied;
      expect(await library.access(), PhotoAccess.notAsked);
      expect(await library.request(), PhotoAccess.denied);
    });

    test('§6 mục 9: mất quyền khi đang ở lưới thì ghi cờ', () async {
      await DevicePhotoLibrary().markDenied();
      expect(await flag(), '1');
    });
  });

  group('TC-T178-3 · tham số', () {
    test('đọc mức và xin quyền: chỉ ảnh, không vị trí', () async {
      replies['getPermissionState'] = (_) => _authorized;
      replies['requestPermissionExtend'] = (_) => _authorized;
      final library = DevicePhotoLibrary();
      await library.access();
      await library.request();
      for (final method in ['getPermissionState', 'requestPermissionExtend']) {
        expect(argsOf(method)['androidPermission'], {'type': 1, 'mediaLocation': false}, reason: method);
      }
    });

    test('danh sách: ngày thêm giảm dần, chỉ ảnh, không có điều kiện nào khác', () async {
      answerAlbum(1, (_) => [asset('a')]);
      await DevicePhotoLibrary().read(0);
      for (final method in ['getAssetPathList', 'getAssetCountFromPath', 'getAssetListPaged']) {
        final args = argsOf(method);
        final option = (args['option']! as Map)['child'] as Map;
        expect(args['type'], 1, reason: method);
        expect(option['where'], '', reason: method);
        expect(option['orderBy'], [
          {'column': 'date_added', 'isAsc': false},
        ], reason: method);
      }
      expect(argsOf('getAssetPathList')['onlyAll'], isTrue);
      expect((argsOf('getAssetListPaged')['page'], argsOf('getAssetListPaged')['size']), (0, photoPageSize));
    });
  });

  group('đọc ảnh', () {
    test('trang sau dùng lại danh sách đã mở, giữ tổng số', () async {
      answerAlbum(61, (page) => page == 0 ? [asset('a'), asset('b')] : [asset('c')]);
      final library = DevicePhotoLibrary();
      final first = (await library.read(0))!;
      expect(first.total, 61);
      expect(first.photos.map((p) => p.id), ['a', 'b']);
      final second = (await library.read(1))!;
      expect((second.total, second.photos.single.id), (61, 'c'));
      expect(calls.where((c) => c.method == 'getAssetPathList'), hasLength(1));
    });

    test('máy không có ảnh: tổng 0', () async {
      answerAlbum(0, (_) => []);
      final page = (await DevicePhotoLibrary().read(0))!;
      expect(page.total, 0);
      expect(page.photos, isEmpty);
    });

    test('lỗi thì trả null, không ném', () async {
      for (final method in ['getAssetPathList', 'getThumb', 'clearFileCache']) {
        replies[method] = thrown;
      }
      final library = DevicePhotoLibrary(originFile: (_) async => throw PlatformException(code: 'x'));
      expect(await library.read(0), isNull);
      expect(await library.thumbnail(const LibraryPhoto('a')), isNull);
      expect(await library.originPath(const LibraryPhoto('a')), isNull);
      await library.clearCache();
      await library.selectMore();
    });

    test('ảnh nhỏ 256 px', () async {
      replies['getThumb'] = (_) => Uint8List.fromList([7]);
      expect(await DevicePhotoLibrary().thumbnail(const LibraryPhoto('a')), [7]);
      final args = argsOf('getThumb');
      expect((args['id'], (args['option']! as Map)['width'], (args['option']! as Map)['height']), ('a', 256, 256));
    });

    test('ảnh gốc: trả đường dẫn khi còn tệp, tệp đã mất thì null', () async {
      final dir = Directory.systemTemp.createTempSync('photo_library_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/a.jpg')..writeAsBytesSync([1]);
      final ids = <String>[];
      final library = DevicePhotoLibrary(
        originFile: (id) async {
          ids.add(id);
          return file;
        },
      );
      expect(await library.originPath(const LibraryPhoto('a')), file.path);
      expect(ids, ['a']);

      file.deleteSync();
      expect(await library.originPath(const LibraryPhoto('a')), isNull);
    });
  });

  group('§6 mục 6 · dọn cache', () {
    test('không ai giữ thì dọn ngay', () {
      final library = FakePhotoLibrary();
      PhotoCache(library).clear();
      expect(library.clears, 1);
    });

    test('còn người giữ thì người cuối thả mới dọn, đúng một lần', () {
      final library = FakePhotoLibrary();
      final cache = PhotoCache(library)
        ..hold()
        ..hold()
        ..clear()
        ..release();
      expect(library.clears, 0);
      cache.release();
      expect(library.clears, 1);
    });

    test('thả mà không ai xin dọn thì giữ cache cho lưới còn mở', () {
      final library = FakePhotoLibrary();
      PhotoCache(library)
        ..hold()
        ..release();
      expect(library.clears, 0);
    });
  });

  test('đọc lại từ đầu, lượt cũ về muộn: trang sau lấy tổng của lượt mới', () async {
    final late = Completer<int>();
    var count = 0;
    replies['getAssetPathList'] = (_) => {
      'data': [
        {'id': 'isAll', 'name': 'Recent', 'assetCount': 1, 'isAll': true},
      ],
    };
    replies['getAssetCountFromPath'] = (_) => count++ == 0 ? late.future : 90;
    replies['getAssetListPaged'] = (_) => {'data': <Object?>[]};
    final library = DevicePhotoLibrary();
    final old = library.read(0);
    await pumpEventQueue();
    await library.read(0);
    late.complete(5);
    await old;
    expect((await library.read(1))!.total, 90);
  });
}
