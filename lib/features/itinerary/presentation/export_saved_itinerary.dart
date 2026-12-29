import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../trip_export/presentation/export_sheet.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_sheet_mapper.dart';
import '../state/saved_itinerary_controller.dart';

/// Đọc lịch đã lưu của [tripId] rồi mở tấm "Xuất lịch trình" (RD-16) cho màn chưa giữ lịch, vd RD-11d.
///
/// Luôn đọc mới: chi phí tính theo ngân sách và số người hiện tại, mà RD-31 có thể vừa đổi chúng trong lúc RD-63
/// bên dưới còn giữ bản cũ. Trả về ngay khi tấm mở; `null` là đã mở tấm hoặc màn gọi không còn trên cùng.
Future<Failure?> exportSavedItinerary(
  BuildContext context, {
  required String tripId,
  String? title,
  String? city,
}) async {
  final result = await _readFresh(ProviderScope.containerOf(context, listen: false), tripId);
  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return null;
  switch (result) {
    case null:
      return null;
    case Err(:final failure):
      return failure;
    case Ok(value: final itinerary):
      // Bảng cần ít nhất một ngày; RD-63 cũng báo lỗi chung ở ca này.
      if (itinerary.days.isEmpty) return const ServerFailure();
      unawaited(showExportSheet(context, itinerarySheetFrom(itinerary, title: title, city: city)));
      return null;
  }
}

Future<Result<Itinerary>?> _readFresh(ProviderContainer container, String tripId) async {
  final provider = savedItineraryProvider(tripId);
  // Provider `autoDispose`: mở từ RD-11 thì chưa có ai nghe, không giữ thì bị huỷ giữa lúc đọc.
  final keep = container.listen(provider, (_, _) {});
  try {
    final state = container.read(provider);
    if (state.hasValue || state.hasError) return await container.read(provider.notifier).reloadFresh();
    return Ok(await container.read(provider.future));
  } on Failure catch (failure) {
    return Err(failure);
  } finally {
    keep.close();
  }
}
