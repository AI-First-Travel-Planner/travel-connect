import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../map/presentation/trip_map_screen.dart';
import '../../trip_create/domain/saved_trip.dart';
import '../../trip_create/domain/saved_trip_store.dart';
import '../../trip_create/presentation/trip_create_screen.dart';
import '../../trip_create/presentation/trip_saved_screen.dart';

/// Màu bổ sung bám Figma Screen 02 (13:162): CTA nền xanh rất nhạt,
/// viền xanh mảnh; tab/nhãn đã lưu dùng xanh nhạt bo tròn.
const _ctaBackground = Color(0xFFE6F4F1);
const _ctaBorder = Color(0xFF99D5CC);
const _selectedPill = Color(0xFFD9F2EE);

/// Screen 02 · Trang chủ — frame Figma 13:162 (393x852).
///
/// Đợt này chỉ dựng giao diện + dữ liệu mẫu, chưa nối REST API.
/// SafeArea qua Scaffold; danh sách cuộn được khi màn thấp;
/// thanh điều hướng cố định ở đáy (ngoài vùng cuộn),
/// không dùng Spacer/Expanded dọc trong SingleChildScrollView.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  static final ValueNotifier<int> requestedTab = ValueNotifier<int>(0);

  static int _mountedCount = 0;

  static bool get isMounted => _mountedCount > 0;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  static const _navLabels = ['Trang chủ', 'Chuyến đi', 'Bản đồ', 'Tài khoản'];

  @override
  void initState() {
    super.initState();
    HomeScreen._mountedCount++;
    HomeScreen.requestedTab.addListener(_onTabRequested);
    _navIndex = HomeScreen.requestedTab.value;
    SavedTripStore.instance.addListener(_onTripsChanged);
  }

  @override
  void dispose() {
    HomeScreen.requestedTab.removeListener(_onTabRequested);
    HomeScreen._mountedCount--;
    SavedTripStore.instance.removeListener(_onTripsChanged);
    super.dispose();
  }

  void _onTabRequested() {
    if (mounted) setState(() => _navIndex = HomeScreen.requestedTab.value);
  }

  void _onTripsChanged() {
    if (mounted) setState(() {});
  }

  void _showMockMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openCreateTrip() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TripCreateScreen()),
    );
  }

  void _openSavedTrip(SavedTrip trip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripSavedScreen(savedTrip: trip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_navIndex == 2) return const TripMapScreen();

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header (Figma 361x60): lời chào + tiêu đề + nút tài khoản tròn.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Xin chào !', style: textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          'Chuyến đi của bạn',
                          style: textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _showMockMessage('Mở tài khoản (mock)'),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.outline),
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(Icons.person_outline),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Thẻ CTA (Figma 361x182): nền xanh rất nhạt, viền xanh
              // mảnh, tiêu đề tối; nút xanh đậm chữ trắng bọc trong thẻ.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _ctaBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _ctaBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Lên kế hoạch chuyến đi mới',
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nhập điểm đến, ngày đi, ngày về và ngân sách để '
                      'nhận tối đa 3 phương án lịch trình.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _openCreateTrip,
                      child: const Text('Tạo chuyến đi mới'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Tiêu đề mục (Figma 361x24): "Xem tất cả" ở phải.
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chuyến đi đã lưu',
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showMockMessage('Xem tất cả (mock)'),
                    child: const Text('Xem tất cả'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Danh sách chuyến đi đã lưu (mỗi thẻ 120dp theo Figma).
              if (SavedTripStore.instance.isEmpty)
                _EmptyTrips(textTheme: textTheme)
              else
                for (var i = 0; i < SavedTripStore.instance.trips.length; i++) ...[
                  if (i > 0) const SizedBox(height: 24),
                  _TripCard(
                    trip: SavedTripStore.instance.trips[i],
                    onTap: () => _openSavedTrip(
                      SavedTripStore.instance.trips[i],
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: _HomeBottomBar(
        currentIndex: _navIndex,
        onTap: (index) {
          setState(() => _navIndex = index);
          if (index != 0 && index != 2) {
            _showMockMessage('Màn ${_navLabels[index]} (mock)');
          }
        },
      ),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        'Chưa có chuyến đi nào. Lên kế hoạch rồi bấm Lưu lịch trình để giữ '
        'lại trong tài khoản.',
        style: textTheme.bodySmall,
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  final SavedTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final titleStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    );

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 120),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(trip.name, style: titleStyle)),
                  const SizedBox(width: 12),
                  // Nhãn "Đã lưu": nền xanh nhạt, chữ xanh đậm.
                  Chip(
                    label: Text(trip.status),
                    backgroundColor: _selectedPill,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      trip.dateRangeLabel,
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(trip.metaLabel, style: textTheme.bodySmall),
              const SizedBox(height: 12),
              // Chi phí ở góc dưới-phải của thẻ.
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  trip.costLabel,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  const _HomeBottomBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    // 4 tab theo Figma: Trang chủ / Chuyến đi / Bản đồ / Tài khoản.
    final items = [
      (Icons.home_outlined, Icons.home, 'Trang chủ'),
      (Icons.calendar_month_outlined, Icons.calendar_month, 'Chuyến đi'),
      (Icons.map_outlined, Icons.map, 'Bản đồ'),
      (Icons.person_outline, Icons.person, 'Tài khoản'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon chọn: chữ xanh + nền xanh nhạt bo tròn sau icon.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: currentIndex == i
                              ? _selectedPill
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          currentIndex == i ? items[i].$2 : items[i].$1,
                          color: currentIndex == i
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].$3,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: currentIndex == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: currentIndex == i
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
