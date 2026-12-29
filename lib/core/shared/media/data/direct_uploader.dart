import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../result/failure.dart';
import '../domain/media_object.dart';

/// Tải byte ảnh thẳng lên kho (ngoại lệ của ADR-E11). `Dio` riêng: không token, không header của app và không
/// đi qua nhật ký gỡ lỗi, vì `fields` là bí mật (`media-api.md` §2.1).
class DirectUploader {
  DirectUploader({HttpClientAdapter? adapter, this.timeout = const Duration(seconds: 60)})
    : _dio = Dio(BaseOptions(responseType: ResponseType.plain, validateStatus: (_) => true)) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;

  /// Hạn của cả lần tải.
  final Duration timeout;

  /// `null` là kho đã nhận. Chỉ đọc mã HTTP, không đọc nội dung lỗi của kho.
  Future<MediaUploadError?> send(MediaUploadTicket ticket, Uint8List bytes) async {
    final cancel = CancelToken();
    final timer = Timer(timeout, cancel.cancel);
    try {
      final form = FormData()
        ..fields.addAll(ticket.fields.entries)
        ..files.add(
          MapEntry(
            ticket.fileField,
            // Tên cố định: không gửi tên tệp gốc (§2.1 quy tắc 5).
            MultipartFile.fromBytes(bytes, filename: 'image.jpg', contentType: DioMediaType('image', 'jpeg')),
          ),
        );
      final response = await _dio.request<String>(
        ticket.url,
        data: form,
        cancelToken: cancel,
        options: Options(method: ticket.method),
      );
      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) return null;
      if (status >= 400 && status < 500) return const MediaIssue(MediaUploadIssue.storeRejected);
      return const MediaRequestFailed(NetworkFailure());
    } on DioException catch (e) {
      final offline = e.type == DioExceptionType.connectionError || e.error is SocketException;
      return MediaRequestFailed(offline ? const OfflineFailure() : const NetworkFailure());
    } finally {
      timer.cancel();
    }
  }

  void close() => _dio.close();
}
