// TASK-151 · TC-T151-2, 3, 12 và phần kho của TC-T151-4: media-api v0.1.1 §2.1 → §2.3, tải thẳng lên kho.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/data/direct_uploader.dart';
import 'package:travel_connect/core/shared/media/data/media_api.dart';
import 'package:travel_connect/core/shared/media/data/remote_media_repository.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';

const _id = '01900000-0000-7000-8000-0000000f0101';

/// Mẫu của contract §2.1.
Map<String, dynamic> _media({String status = 'awaiting_upload', Map<String, dynamic> extra = const {}}) => {
  'mediaId': _id,
  'kind': 'avatar',
  'status': status,
  'moderation': 'pending',
  'rejectionReason': null,
  'failureReason': null,
  'contentType': 'image/jpeg',
  'sizeBytes': 2483201,
  'width': null,
  'height': null,
  'url': null,
  'thumbUrl': null,
  'createdAt': '2027-01-10T13:00:00Z',
  'readyAt': null,
  ...extra,
};

const _fields = {
  'api_key': '000000000000000',
  'timestamp': '1799845200',
  'signature': 'chu-ky-bi-mat',
  'public_id': 'tai-khoan/anh',
  'type': 'authenticated',
  'overwrite': 'false',
};

final _signed = _media(
  extra: {
    'upload': {
      'url': 'https://upload.example.test/image/upload',
      'method': 'POST',
      'fileField': 'file',
      'fields': _fields,
      'expiresAt': '2027-01-10T13:15:00Z',
    },
  },
);

final _ticket = MediaUploadTicket(
  url: 'https://upload.example.test/image/upload',
  method: 'POST',
  fileField: 'file',
  fields: _fields,
  expiresAt: DateTime.utc(2027, 1, 10, 13, 15),
);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    final bytes = <int>[];
    if (requestStream != null) await requestStream.forEach(bytes.addAll);
    bodies.add(latin1.decode(bytes));
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

ResponseBody _ok(Map<String, dynamic> data, {int status = 200}) =>
    _json({'success': true, 'data': data}, status: status);

({RemoteMediaRepository repo, _Adapter api, _Adapter store}) _rig({
  FutureOr<ResponseBody> Function(RequestOptions)? api,
  FutureOr<ResponseBody> Function(RequestOptions)? store,
  Duration timeout = const Duration(seconds: 60),
}) {
  final apiAdapter = _Adapter(api ?? (_) => _ok(_media()));
  final storeAdapter = _Adapter(store ?? (_) => ResponseBody.fromString('{}', 200));
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: apiAdapter,
  );
  final uploader = DirectUploader(adapter: storeAdapter, timeout: timeout);
  addTearDown(client.close);
  addTearDown(uploader.close);
  return (repo: RemoteMediaRepository(api: MediaApi(client), uploader: uploader), api: apiAdapter, store: storeAdapter);
}

void main() {
  test('TC-T151-2: xin chữ ký đúng path, ba field, Idempotency-Key; đọc đủ MediaObject và Upload', () async {
    final rig = _rig(api: (_) => _ok(_signed, status: 201));
    final key = generateUuidV7();

    final result = await rig.repo.requestUpload(
      kind: MediaKind.avatar,
      contentType: 'image/jpeg',
      sizeBytes: 2483201,
      idempotencyKey: key,
    );

    final request = rig.api.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/app/v1/media/uploads');
    expect(request.data, {'kind': 'avatar', 'contentType': 'image/jpeg', 'sizeBytes': 2483201});
    expect(request.headers[ApiHeaderInterceptor.idempotencyKeyHeader], key);

    final (:media, :ticket) = (result as Ok<({MediaObject media, MediaUploadTicket ticket})>).value;
    expect(media.mediaId, _id);
    expect(media.kind, MediaKind.avatar);
    expect(media.status, MediaStatus.awaitingUpload);
    expect(media.moderation, ModerationStatus.pending);
    expect([media.rejectionReason, media.failureReason, media.url, media.thumbUrl, media.width, media.height],
        everyElement(isNull));
    expect(ticket.url, 'https://upload.example.test/image/upload');
    expect(ticket.method, 'POST');
    expect(ticket.fileField, 'file');
    expect(ticket.fields.entries.map((e) => (e.key, e.value)), _fields.entries.map((e) => (e.key, e.value)));
    expect(ticket.expiresAt, DateTime.utc(2027, 1, 10, 13, 15));
  });

  test('phản hồi §2.1 thiếu upload: lỗi máy chủ, không ném', () async {
    final rig = _rig(api: (_) => _ok(_media(), status: 201));
    final result = await rig.repo.requestUpload(
      kind: MediaKind.receipt,
      contentType: 'image/jpeg',
      sizeBytes: 1,
      idempotencyKey: 'k',
    );
    expect((result as Err).failure, isA<ServerFailure>());
  });

  test('mọi MediaKind gửi đúng giá trị của contract §3.3', () {
    expect(MediaKind.values.map((k) => k.wire), [
      'trip_cover',
      'trip_memory',
      'receipt',
      'assistant_attachment',
      'checkin',
      'avatar',
      'chat_image',
      'contribution',
    ]);
  });

  test('TC-T151-3: tải thẳng gửi nguyên văn fields đúng thứ tự rồi tới tệp, không kèm header của app', () async {
    final rig = _rig();
    final bytes = Uint8List.fromList([0xFF, 0xD8, 1, 2, 3, 0xFF, 0xD9]);

    expect(await rig.repo.sendBytes(_ticket, bytes), isNull);

    final request = rig.store.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.toString(), _ticket.url);
    expect(request.headers[Headers.contentTypeHeader], startsWith('multipart/form-data'));
    final names = request.headers.keys.map((k) => k.toLowerCase());
    for (final header in ['authorization', 'x-correlation-id', 'idempotency-key', 'accept-language']) {
      expect(names, isNot(contains(header)));
    }
    final body = rig.store.bodies.single;
    final parts = RegExp(r'[ ;]name="([^"]+)"').allMatches(body).map((m) => m[1]).toList();
    expect(parts, [..._fields.keys, 'file']);
    for (final MapEntry(:key, :value) in _fields.entries) {
      expect(body, contains('name="$key"\r\n\r\n$value\r\n'));
    }
    expect(body, contains('filename="image.jpg"'));
    expect(body, contains('image/jpeg'));
    expect(body, contains(latin1.decode(bytes)));
    expect(rig.api.requests, isEmpty);
  });

  test('TC-T151-4: kho trả 4xx là storeRejected; 5xx, quá giờ là lỗi mạng; mất mạng là offline', () async {
    Future<MediaUploadError?> send(FutureOr<ResponseBody> Function(RequestOptions) store, {Duration? timeout}) =>
        _rig(store: store, timeout: timeout ?? const Duration(seconds: 60)).repo.sendBytes(_ticket, Uint8List(3));

    for (final status in [400, 401, 413]) {
      final error = await send((_) => ResponseBody.fromString('{"error":"x"}', status));
      expect((error! as MediaIssue).issue, MediaUploadIssue.storeRejected);
    }
    final server = await send((_) => ResponseBody.fromString('', 502));
    expect((server! as MediaRequestFailed).failure, isA<NetworkFailure>());

    final offline = await send((o) => throw DioException.connectionError(requestOptions: o, reason: 'mất mạng'));
    expect((offline! as MediaRequestFailed).failure, isA<OfflineFailure>());
    final socket = await send((_) => throw const SocketException('mất mạng'));
    expect((socket! as MediaRequestFailed).failure, isA<OfflineFailure>());

    final slow = await send(
      (_) => Completer<ResponseBody>().future,
      timeout: const Duration(milliseconds: 20),
    );
    expect((slow! as MediaRequestFailed).failure, isA<NetworkFailure>());
  });

  test('complete: đúng path, thân rỗng {}, key truyền vào; GET đúng path', () async {
    final rig = _rig(api: (_) => _ok(_media(status: 'processing')));

    final completed = await rig.repo.complete(_id, idempotencyKey: 'k-1') as Ok<MediaObject>;
    final fetched = await rig.repo.fetch(_id) as Ok<MediaObject>;

    expect(completed.value.status, MediaStatus.processing);
    expect(fetched.value.mediaId, _id);
    final [post, get] = rig.api.requests;
    expect((post.method, post.path), ('POST', '/api/app/v1/media/uploads/$_id/complete'));
    expect(post.data, isEmpty);
    expect(post.data, isA<Map<String, dynamic>>());
    expect(post.headers[ApiHeaderInterceptor.idempotencyKeyHeader], 'k-1');
    expect((get.method, get.path), ('GET', '/api/app/v1/media/$_id'));
  });

  test('ready mang URL, cỡ; giá trị enum lạ không làm hỏng phản hồi (§3.3)', () async {
    Future<MediaObject> read(Map<String, dynamic> body) async =>
        (await _rig(api: (_) => _ok(body)).repo.fetch(_id) as Ok<MediaObject>).value;

    final ready = await read(
      _media(
        status: 'ready',
        extra: {'moderation': 'passed', 'width': 2048, 'height': 1536, 'url': 'https://i.test/a', 'thumbUrl': 'https://i.test/b'},
      ),
    );
    expect((ready.url, ready.thumbUrl, ready.width, ready.height), ('https://i.test/a', 'https://i.test/b', 2048, 1536));

    final strange = await read(
      _media(status: 'queued', extra: {'kind': 'moi', 'moderation': 'moi', 'rejectionReason': 'moi', 'failureReason': 'moi'}),
    );
    expect(strange.status, MediaStatus.processing);
    expect([strange.kind, strange.moderation, strange.rejectionReason, strange.failureReason], everyElement(isNull));
  });

  test('TC-T151-12: nhật ký gỡ lỗi che upload.fields, giữ mediaId, status, method', () {
    final raw = jsonEncode({'success': true, 'data': _signed});

    final logged = const DebugLogRedactor().body(raw, isRequest: false)!;

    final data = (jsonDecode(logged) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final upload = data['upload'] as Map<String, dynamic>;
    expect(upload['fields'], '***');
    expect(upload['method'], 'POST');
    expect(data['mediaId'], _id);
    expect(data['status'], 'awaiting_upload');
    for (final secret in ['chu-ky-bi-mat', 'tai-khoan/anh', 'upload.example.test']) {
      expect(logged, isNot(contains(secret)));
    }
  });
}
