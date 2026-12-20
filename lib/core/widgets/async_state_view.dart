import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'state_view.dart';

/// Khuôn chung cho controller dùng `AsyncValue`: chọn đang tải, lỗi, mất mạng,
/// rỗng hoặc nội dung. Lỗi và mất mạng do [StateView] phân theo `Failure`.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.value,
    required this.data,
    required this.isEmpty,
    required this.onRetry,
    this.skeleton,
    this.emptyMessage,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.emptyAllDone = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T) data;
  final bool Function(T) isEmpty;
  final VoidCallback onRetry;
  final Widget? skeleton;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final bool emptyAllDone;

  @override
  Widget build(BuildContext context) {
    // Đang tải lại mà còn dữ liệu cũ thì giữ nội dung cũ, không nhảy về khung xương.
    // Provider lỗi đang chờ thử lại (`retrying`) mà chưa có dữ liệu thì báo lỗi ngay, không quay về khung xương.
    if (value.isLoading && !value.hasValue && !value.retrying) {
      return StateView.loading(skeleton: skeleton);
    }
    final failed = value.hasError && (!value.isLoading || (value.retrying && !value.hasValue));
    if (failed) return StateView.failure(value.error!, onRetry: onRetry);
    final current = value.requireValue;
    if (isEmpty(current)) {
      return StateView.empty(
        message: emptyMessage,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
        allDone: emptyAllDone,
      );
    }
    return data(current);
  }
}
