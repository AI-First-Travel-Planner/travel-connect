import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/export/file_export_service.dart';
import '../../../core/export/pdf_document_builder.dart';
import '../../../core/result/result.dart';

typedef ItineraryTableState = ({bool includeCost, bool busy});

/// RD-16b: công tắc chi phí và một trạng thái bận chung cho "Tải PDF" và "Gửi".
final itineraryTableProvider = NotifierProvider.autoDispose<ItineraryTableController, ItineraryTableState>(
  ItineraryTableController.new,
);

class ItineraryTableController extends Notifier<ItineraryTableState> {
  static const _mimeType = 'application/pdf';

  @override
  ItineraryTableState build() => (includeCost: true, busy: false);

  void setIncludeCost(bool value) {
    if (!state.busy) state = (includeCost: value, busy: false);
  }

  /// `null` khi đang bận hoặc đã rời màn: không có gì để báo.
  Future<SaveOutcome?> save(PdfPageSpec spec, String fileName) =>
      _run(spec, (files, bytes) => files.save(fileName, bytes, _mimeType), onBuildError: const SaveFailed());

  /// `true` khi bảng chia sẻ đã mở, `false` khi lỗi; `null` như [save].
  Future<bool?> share(PdfPageSpec spec, String fileName) => _run(
    spec,
    (files, bytes) async => await files.share(fileName, bytes, _mimeType) is Ok<void>,
    onBuildError: false,
  );

  Future<T?> _run<T>(
    PdfPageSpec spec,
    Future<T> Function(FileExportService files, Uint8List bytes) send, {
    required T onBuildError,
  }) async {
    if (state.busy) return null;
    state = (includeCost: state.includeCost, busy: true);
    final files = ref.read(fileExportServiceProvider);
    T outcome;
    try {
      final bytes = await buildA4Pdf(spec, await PdfFonts.load());
      // Rời màn khi đang dựng: không bật hộp thoại lên màn khác.
      if (!ref.mounted) return null;
      outcome = await send(files, bytes);
    } catch (_) {
      outcome = onBuildError;
    }
    if (!ref.mounted) return null;
    state = (includeCost: state.includeCost, busy: false);
    return outcome;
  }
}
