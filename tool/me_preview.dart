// Entrypoint xem trước tạm cho Trang cá nhân (RD-36), KHÔNG nằm trong code sản phẩm.
// Chạy: flutter run -d chrome --target tool/me_preview.dart
// Cờ trạng thái (thêm được nhiều cờ):
//   --dart-define=EMPTY=true     tài khoản mới: không giới thiệu, không bài, không chuyến
//   --dart-define=CONTENT=true   có check-in, chuyến đi và mục Đã lưu
import 'package:flutter/material.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/models/me_content.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';

void main() {
  const empty = bool.fromEnvironment('EMPTY');
  const content = bool.fromEnvironment('CONTENT');
  final state = AppState();

  if (empty) {
    state.me
      ..bio = ''
      ..instagram = ''
      ..facebook = ''
      ..followers.clear()
      ..following.clear();
  }

  if (content) {
    state.me
      ..bio = 'Thích biển và cà phê, đi đâu cũng ghé quán địa phương.'
      ..instagram = 'hoaian'
      ..facebook = 'hoaian';
    state.checkins.addAll([
      Checkin(
        id: 'c1',
        place: 'Cà phê Muối',
        at: DateTime(2026, 11, 28),
        city: 'Huế',
        photo: 'hoian',
        text: 'Nhìn sông Hương từ ban công, cà phê muối ngon hơn mong đợi.',
        rating: 4.6,
        km: 3,
      ),
      Checkin(
        id: 'c2',
        place: 'Bãi biển Mỹ Khê',
        at: DateTime(2026, 11, 20),
        city: 'Đà Nẵng',
        photo: 'danang',
        text: 'Sáng sớm nước êm, đi bộ dọc biển rất đã.',
        rating: 4.2,
        km: 12,
      ),
    ]);
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
      people: 2,
    ));
    state.trips.last.see = TripPrivacy.link;
    state.saved.addAll([
      SavedItem(
        id: 's1',
        kind: SavedKind.place,
        title: 'Bãi biển Mỹ Khê',
        sub: 'Đà Nẵng',
        photo: 'danang',
        note: 'Ngắm bình minh',
      ),
      SavedItem(
        id: 's2',
        kind: SavedKind.plan,
        title: 'Huế 2 ngày',
        sub: 'Lịch trình của mình',
        photo: 'hoian',
      ),
    ]);
  }

  runApp(AppScope(
    state: state,
    child: MaterialApp(
      title: 'RD-36 preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MeScreen(),
    ),
  ));
}
