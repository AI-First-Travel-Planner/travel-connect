import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/search/data/sample_search_repository.dart';
import '../../features/search/state/search_controller.dart';
import '../shared/community/data/community_mock_data.dart';
import '../shared/community/state/community_interactions.dart';
import '../shared/community/state/community_providers.dart';

/// Dữ liệu mẫu của màn chưa có API (Sang chốt 27/12/2026, kế hoạch 6 màn). Chỉ `main_dev.dart` và `main_staging.dart`
/// import tệp này; bản prod không gắn nên các màn đó vẫn là màn chờ. Nối backend xong màn nào thì xoá dòng của màn đó.
final List<Override> sampleOverrides = [
  searchRepositoryProvider.overrideWith((ref) {
    // Hết phiên thì ra bản mới, bỏ Tìm gần đây của người trước.
    ref.watch(communitySessionProvider);
    return SampleSearchRepository(
      // Lời gọi còn dở lúc hết phiên thì coi như chặn hết; kết quả đó màn cũng bỏ.
      isBlocked: (id) => !ref.mounted || ref.read(communityInteractionsProvider).isBlocked(id),
    );
  }),
  searchMyAccountIdProvider.overrideWithValue(mockMeId),
];
