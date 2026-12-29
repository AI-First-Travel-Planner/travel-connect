import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chữ màn khác điền sẵn vào ô kể của Trang chủ (TASK-134 FR-T134-6); `null` là không có.
/// Trang chủ lấy bằng [HomePromptController.take] nên mỗi lần điền chỉ dùng một lần.
final homePromptProvider = NotifierProvider<HomePromptController, String?>(HomePromptController.new);

class HomePromptController extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String prompt) => state = prompt;

  String? take() {
    final prompt = state;
    state = null;
    return prompt;
  }
}
