import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/tour.dart';
import '../state/tour_controllers.dart';
import 'tour_detail_screen.dart';
import 'widgets/tour_widgets.dart';

const _searchDelay = Duration(milliseconds: 300);

/// Trần độ dài `q` theo `tour-api.md` §2.1.
const _queryMax = 100;

/// Mở RD-19 với các điểm đến của chuyến, đang xem [initialDestinationId].
Future<void> openTourList(
  BuildContext context, {
  required List<TourDestination> destinations,
  required String initialDestinationId,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => TourListScreen(destinations: destinations, initialDestinationId: initialDestinationId),
  ),
);

/// RD-19 "Tour quanh {điểm đến}": tìm theo tên, đổi điểm đến của chuyến, cuộn để tải tiếp.
class TourListScreen extends ConsumerStatefulWidget {
  const TourListScreen({super.key, required this.destinations, required this.initialDestinationId});

  final List<TourDestination> destinations;
  final String initialDestinationId;

  @override
  ConsumerState<TourListScreen> createState() => _TourListScreenState();
}

class _TourListScreenState extends ConsumerState<TourListScreen> {
  final _text = TextEditingController();
  Timer? _debounce;
  late String _destinationId = widget.initialDestinationId;

  /// Chữ đã gửi đi tìm; `null` khi ô tìm trống.
  String? _query;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    final query = text.trim();
    // Dựng lại cả khi chưa gửi: nút xoá chữ theo ô tìm.
    setState(() {
      if (query.isEmpty) _query = null;
    });
    if (query.isNotEmpty) _debounce = Timer(_searchDelay, () => setState(() => _query = query));
  }

  void _clear() {
    _text.clear();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Chỉ đọc danh mục khi nơi mở chưa biết tên.
    final catalog = widget.destinations.every((d) => d.name != null)
        ? null
        : ref.watch(destinationCatalogProvider).value;
    String nameOf(String id) =>
        widget.destinations.where((d) => d.id == id).firstOrNull?.name ??
        catalog?.where((d) => d.id == id).firstOrNull?.name ??
        l10n.suggestThisPlace;
    final city = nameOf(_destinationId);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(title: l10n.tourListTitle(city), onBack: () => Navigator.of(context).maybePop()),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
              child: TextField(
                controller: _text,
                onChanged: _search,
                inputFormatters: [LengthLimitingTextInputFormatter(_queryMax)],
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.tourSearchHint,
                  prefixIcon: const Icon(AppIcons.search),
                  suffixIcon: _text.text.isEmpty
                      ? null
                      : IconButton(onPressed: _clear, tooltip: l10n.placeSearchClear, icon: const Icon(AppIcons.x)),
                ),
              ),
            ),
            if (widget.destinations.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
                child: Row(
                  spacing: AppSpace.s2,
                  children: [
                    for (final destination in widget.destinations)
                      AppChip(
                        label: nameOf(destination.id),
                        selected: destination.id == _destinationId,
                        onPressed: () => setState(() => _destinationId = destination.id),
                      ),
                  ],
                ),
              ),
            Expanded(child: _results(context, city)),
          ],
        ),
      ),
    );
  }

  Widget _results(BuildContext context, String city) {
    final l10n = context.l10n;
    final query = (destinationId: _destinationId, q: _query);
    final provider = tourListProvider(query);
    final value = ref.watch(provider);
    final list = value.value;
    if (list == null) {
      // Đang thử lại thì hiện đang tải, không giữ lỗi cũ.
      if (value.isLoading) return const StateView.loading();
      return tourFailure(context, value.error!, onRetry: () => ref.invalidate(provider));
    }
    if (list.items.isEmpty) {
      return _query == null
          ? StateView.empty(
              message: l10n.tourEmpty(city),
              actionLabel: L10n.back,
              onAction: () => Navigator.of(context).maybePop(),
            )
          : StateView.empty(message: l10n.tourSearchEmpty(city));
    }
    void loadMore() => ref.read(provider.notifier).loadMore();
    return ListView.builder(
      // Đổi điểm đến hoặc chữ tìm thì danh sách mới bắt đầu từ đầu.
      key: ValueKey(query),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s1, AppSize.layoutGutter, AppSpace.s5),
      itemCount: list.items.length + (list.hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == list.items.length) {
          return switch (list.moreFailure) {
            final failure? => _MoreFailed(failure: failure, onRetry: loadMore),
            null => _NextPage(key: ValueKey(list.nextOffset), onReached: loadMore),
          };
        }
        final tour = list.items[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.s5),
          child: _TourCard(
            key: ValueKey('rd19-tour-${tour.id}'),
            tour: tour,
            onTap: () => openTourDetail(context, tour.id, destinationName: city == l10n.suggestThisPlace ? null : city),
          ),
        );
      },
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({super.key, required this.tour, required this.onTap});

  final TourSummary tour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final price = tourPriceText(context, tour.priceVnd);
    final muted = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    return Stack(
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 5 / 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: TourPhoto(photo: tour.cover, width: MediaQuery.sizeOf(context).width, iconSize: 48),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Text(tour.name, style: AppTypography.titleSm),
                  const SizedBox(height: AppSpace.s1),
                  Row(
                    children: [
                      Icon(AppIcons.clock, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpace.s1),
                      Flexible(child: Text(tourDurationText(context, tour.durationMinutes), style: muted)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s1),
                  Text.rich(
                    TextSpan(
                      text: price,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      children: [
                        if ((tour.priceVnd ?? 0) > 0)
                          TextSpan(
                            text: ' ${context.l10n.tourPerGuest}',
                            style: muted.copyWith(fontWeight: FontWeight.w400),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.s1),
                  TourProviderLine(providerName: tour.providerName, isSample: tour.isSample),
                ],
              ),
            ),
          ),
        ),
        // Nút riêng, nằm ngoài nút của cả thẻ.
        if (tour.cover case final cover?)
          Positioned(
            top: AppSpace.s2,
            right: AppSpace.s2,
            child: PhotoInfoButton(photo: cover, placeName: tour.name),
          ),
      ],
    );
  }
}

/// Ô cuối khi còn trang sau: cuộn tới là đọc. Khoá theo `offset` để mỗi trang báo một lần.
class _NextPage extends StatefulWidget {
  const _NextPage({super.key, required this.onReached});

  final VoidCallback onReached;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReached();
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.s4),
    child: Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.stateLoading)),
  );
}

/// Trang sau đọc lỗi: các tour đã có vẫn ở trên.
class _MoreFailed extends StatelessWidget {
  const _MoreFailed({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            failure is OfflineFailure ? l10n.stateOfflineMessage : l10n.stateErrorMessage,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ),
        AppButton(label: l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onRetry),
      ],
    );
  }
}
