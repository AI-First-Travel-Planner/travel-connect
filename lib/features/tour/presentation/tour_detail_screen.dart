import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/links/external_link_opener.dart';
import '../../../core/models/models.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/tour.dart';
import '../state/tour_controllers.dart';
import 'widgets/tour_widgets.dart';

/// Mở RD-19b. [destinationName] bỏ trống thì màn lấy tên ở danh mục điểm đến.
Future<void> openTourDetail(BuildContext context, String tourId, {String? destinationName}) => Navigator.of(context)
    .push(
      MaterialPageRoute<void>(
        builder: (_) => TourDetailScreen(tourId: tourId, destinationName: destinationName),
      ),
    );

/// RD-19b: ảnh, thông tin và giá của một tour. Không đặt chỗ, không thanh toán (AC-LT-36.2).
class TourDetailScreen extends ConsumerWidget {
  const TourDetailScreen({super.key, required this.tourId, this.destinationName});

  final String tourId;
  final String? destinationName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(tourDetailProvider(tourId));
    if (value.value case final tour?) return _TourPage(tour: tour, destinationName: destinationName);
    void back() => Navigator.of(context).maybePop();
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(title: context.l10n.placeChipTour, onBack: back),
            Expanded(
              child: switch (value.error) {
                // Đang thử lại thì hiện đang tải, không giữ lỗi cũ.
                final error? when !value.isLoading => switch (error) {
                  ApiFailure(code: 'TOUR_NOT_FOUND', :final displayMessage) => StateView.empty(
                    message: displayMessage,
                    actionLabel: L10n.back,
                    onAction: back,
                  ),
                  _ => tourFailure(context, error, onRetry: () => ref.invalidate(tourDetailProvider(tourId))),
                },
                _ => const StateView.loading(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Phần nền trắng bo tròn chờm lên đáy ảnh.
const _sheetEdge = AppRadius.lg;

class _TourPage extends ConsumerStatefulWidget {
  const _TourPage({required this.tour, required this.destinationName});

  final Tour tour;
  final String? destinationName;

  @override
  ConsumerState<_TourPage> createState() => _TourPageState();
}

class _TourPageState extends ConsumerState<_TourPage> {
  /// Ảnh đang xem.
  var _photo = 0;

  /// Đang mở trang nhà cung cấp: chạm lần nữa thì thôi.
  var _opening = false;

  Future<void> _openProvider(Uri url) async {
    if (_opening) return;
    _opening = true;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.tourOpeningProvider)));
    final opened = await ref.read(externalLinkOpenerProvider).open(url);
    _opening = false;
    if (opened || !mounted) return;
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.placeDetailLinkFailed)));
  }

  Future<void> _openPhotoInfo(DestinationPhoto photo) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.placeDetailLinkFailed;
    final opener = ref.read(externalLinkOpenerProvider);
    final uri = await showPhotoInfoSheet(
      context,
      author: photo.author,
      license: photo.license,
      licenseUrl: photo.licenseUrl,
      sourceUrl: photo.sourceUrl,
    );
    if (uri == null || await opener.open(uri) || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tour = widget.tour;
    final destination =
        widget.destinationName ??
        ref.watch(destinationCatalogProvider).value?.where((d) => d.id == tour.destinationId).firstOrNull?.name;
    final height = (MediaQuery.sizeOf(context).height * .4).clamp(160.0, 320.0);
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: _Footer(priceVnd: tour.priceVnd),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: height,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.surface,
            surfaceTintColor: AppOverlay.transparent,
            scrolledUnderElevation: 0,
            leadingWidth: AppSize.touchMin + AppSpace.s2,
            leading: Align(
              alignment: Alignment.centerRight,
              child: AppIconButton(
                icon: AppIcons.arrowLeft,
                label: L10n.back,
                filled: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _Hero(tour: tour, index: _photo, onChanged: (i) => setState(() => _photo = i)),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(_sheetEdge),
              child: Container(
                height: _sheetEdge,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetEdge)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s5),
            sliver: SliverList.list(
              children: [
                if (tour.photos.elementAtOrNull(_photo) case final photo?) _credit(context, photo),
                Semantics(
                  header: true,
                  child: Text(tour.name, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
                ),
                const SizedBox(height: AppSpace.s2),
                TourProviderLine(providerName: tour.providerName, isSample: tour.isSample),
                const SizedBox(height: AppSpace.s3),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    _Fact(icon: AppIcons.clock, text: tourDurationText(context, tour.durationMinutes)),
                    if (destination != null) _Fact(icon: AppIcons.mapPin, text: destination),
                  ],
                ),
                const SizedBox(height: AppSpace.s5),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.tourIncludesTitle,
                    style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                _Items(label: l10n.tourIncluded, items: tour.includes),
                _Items(label: l10n.tourExcluded, items: tour.excludes),
                if (tour.providerUrl case final url?) ...[
                  const SizedBox(height: AppSpace.s5),
                  _ProviderLink(onTap: () => _openProvider(url)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Ảnh: {tác giả} · {giấy phép}" của ảnh đang xem (`place-api.md` §3.7).
  Widget _credit(BuildContext context, DestinationPhoto photo) => PlaceLinkRow(
    icon: AppIcons.caretRight,
    onTap: photo.licenseUrl == null && photo.sourceUrl == null ? null : () => _openPhotoInfo(photo),
    child: Text(switch (photo.license) {
      final license? => context.l10n.placeDetailPhotoCredit(photo.author, license),
      null => context.l10n.placeDetailPhotoCreditOwn(photo.author),
    }, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
  );
}

/// Ảnh lớn trượt ngang, chấm chỉ ảnh đang xem. Tour chưa có ảnh thì là khung biểu tượng.
class _Hero extends StatelessWidget {
  const _Hero({required this.tour, required this.index, required this.onChanged});

  final Tour tour;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final photos = tour.photos;
    final width = MediaQuery.sizeOf(context).width;
    if (photos.isEmpty) return TourPhoto(photo: null, width: width, iconSize: 48);
    final l10n = context.l10n;
    // Giờ, pin của máy nằm trên ảnh; cuộn qua ảnh thì phần này không vẽ nữa và thanh trên dùng màu của nền.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            // Dựng sẵn trang kề để vuốt sang là có ảnh.
            allowImplicitScrolling: true,
            itemCount: photos.length,
            onPageChanged: onChanged,
            itemBuilder: (_, i) => Semantics(
              image: true,
              label: photos.length == 1
                  ? l10n.placeDetailPhotoSemantics(tour.name)
                  : l10n.placeDetailPhotoSemanticsOf(i + 1, photos.length, tour.name),
              child: TourPhoto(photo: photos[i], width: width, iconSize: 48),
            ),
          ),
          // Tối phần trên để giờ, pin đọc được trên mọi ảnh.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.paddingOf(context).top + kToolbarHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppOverlay.photoScrim.first, AppOverlay.transparent],
                  ),
                ),
              ),
            ),
          ),
          if (photos.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: _sheetEdge + AppSpace.s3,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpace.s2,
                  children: [
                    for (var i = 0; i < photos.length; i++)
                      Container(
                        width: AppSpace.s2,
                        height: AppSpace.s2,
                        decoration: BoxDecoration(
                          color: AppOverlay.photoWhite.withValues(alpha: i == index ? 1 : .5),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nhãn thông tin, không bấm được.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.primary)),
        const SizedBox(width: AppSpace.s2),
        Flexible(
          child: Text(text, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
        ),
      ],
    ),
  );
}

/// Một mục của "Giá gồm những gì?". Rỗng là chưa xác định (`tour-api.md` §3.2), không phải "không gồm gì".
class _Items extends StatelessWidget {
  const _Items({required this.label, required this.items});

  final String label;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s3),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          Text(
            items.isEmpty ? context.l10n.notDetermined : items.join(', '),
            style: AppTypography.body.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    ),
  );
}

class _ProviderLink extends StatelessWidget {
  const _ProviderLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: Material(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.placeDetailProvider,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(
                        context.l10n.placeDetailProviderNote,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                ExcludeSemantics(child: Icon(AppIcons.caretRight, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Chân màn cố định: giá, luôn là ước tính.
class _Footer extends StatelessWidget {
  const _Footer({required this.priceVnd});

  final int? priceVnd;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
        child: MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tourPriceText(context, priceVnd),
                style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
              ),
              if (priceVnd != null)
                Text(
                  context.l10n.tourEstimatePerGuest,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
