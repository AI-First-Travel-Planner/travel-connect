import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/community/presentation/profile_header.dart';

/// Số ở đầu trang RD-36, RD-08 theo câu đọc đủ, vd "128 người theo dõi".
Finder findProfileCount(String text) =>
    find.byWidgetPredicate((w) => w is ProfileCount && '${w.value} ${w.unit}' == text, description: 'số "$text"');
