import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart';
import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../core/shared/trip_members/presentation/trip_member_actions.dart';
import '../../../core/shared/trip_members/state/trip_members_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../itinerary/presentation/export_saved_itinerary.dart';
import '../../share/presentation/share_trip_sheet.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import '../../trip_recap/presentation/recap_screen.dart';
import '../state/trip_manage_controller.dart';
import 'trip_delete_flow.dart';

/// Kết quả đóng màn mà nơi mở cần xử lý.
enum TripManageExit {
  /// Chuyến đã xoá: màn nào đang hiện chuyến đó phải đóng theo.
  deleted,

  /// Đã rời chuyến: không còn quyền xem nên cũng đóng theo.
  left,
}

/// Việc đang chờ máy chủ. Khác `null` thì mọi dòng khoá.
enum _Pending { export, delete, leave }

/// Quản lý chuyến đi (RD-11d) của một chuyến trên máy chủ. Chỉ hiện dòng đã có màn thật (TASK-163 §11 Q1).
class TripManageScreen extends ConsumerStatefulWidget {
  const TripManageScreen({super.key, required this.tripId, this.title});

  final String tripId;

  /// Tên đã biết ở nơi gọi, dùng tới khi đọc xong chuyến.
  final String? title;

  @override
  ConsumerState<TripManageScreen> createState() => _TripManageScreenState();
}

class _TripManageScreenState extends ConsumerState<TripManageScreen> {
  late final AppTripSource _source = AppTripSource.of(AppScope.read(context));
  late final _provider = tripManageDetailProvider((source: _source, tripId: widget.tripId));

  _Pending? _pending;

  /// Hộp hỏi xoá, hỏi rời đang mở: vẫn khoá các dòng nhưng không quay vòng chờ phía sau.
  bool _asking = false;

  void _reload() => ref.invalidate(_provider);

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  String _messageFor(Failure failure) => switch (failure) {
    OfflineFailure() || NetworkFailure() => context.l10n.stateOfflineMessage,
    ApiFailure(code: 'TRIP_NOT_FOUND') => context.l10n.tripNotFound,
    ApiFailure(code: 'ITINERARY_NOT_FOUND') => failure.displayMessage ?? L10n.tripIdle,
    _ => context.l10n.stateErrorMessage,
  };

  /// Khoá màn trong lúc [work] chạy. Ngoại lệ cũng phải mở khoá, không thì quay lại bị chặn mãi (như BUG-026).
  Future<T> _hold<T>(_Pending pending, Future<T> Function() work) async {
    setState(() => _pending = pending);
    try {
      return await work();
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _share(TripSummary trip) async {
    final exit = await showShareTripSheet(context, trip);
    if (mounted && exit == ShareSheetExit.tripGone) _reload();
  }

  Future<void> _editInfo() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TripInfoScreen.server(tripId: widget.tripId)));
    if (mounted) _reload();
  }

  Future<void> _openMembers(TripSummary trip) async {
    await ref.read(communityNavigatorProvider).openTripMembers(context, widget.tripId, title: trip.title);
    // Có thể vừa chuyển quyền trưởng nhóm.
    if (mounted) _reload();
  }

  void _recap(TripSummary trip) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RecapScreen(trip: trip)));

  Future<void> _export(TripSummary trip) async {
    final failure = await _hold(
      _Pending.export,
      () => exportSavedItinerary(
        context,
        tripId: widget.tripId,
        title: trip.title,
        city: trip.destinations?.firstOrNull?.name,
      ),
    );
    if (!mounted || failure == null) return;
    _snack(_messageFor(failure));
    // Lịch hoặc chuyến vừa mất ở máy khác: các dòng đang hiện đã cũ.
    if (failure case ApiFailure(code: 'TRIP_NOT_FOUND' || 'ITINERARY_NOT_FOUND')) _reload();
  }

  Future<void> _delete(TripSummary trip) async {
    final result = await _hold(
      _Pending.delete,
      () => confirmAndDeleteTrip(
        context,
        ref,
        source: _source,
        tripId: widget.tripId,
        title: trip.title,
        onDialog: (open) {
          if (mounted) setState(() => _asking = open);
        },
      ),
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(TripManageExit.deleted);
      case Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND' || 'TRIP_NOT_OWNER')):
        _reload();
      case Err() || null:
        break;
    }
  }

  Future<void> _leave(TripSummary trip) async {
    setState(() => _asking = true);
    final result = await _hold(
      _Pending.leave,
      () => confirmAndLeaveTrip(
        context,
        ref.read(tripMembersRepositoryProvider),
        tripId: widget.tripId,
        title: trip.title,
        onSending: () {
          if (mounted) setState(() => _asking = false);
        },
      ),
    );
    if (!mounted) return;
    setState(() => _asking = false);
    switch (result) {
      case Ok():
        Navigator.of(context).pop(TripManageExit.left);
      case Err():
        _reload();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen(_provider, (_, next) {
      // Lần đọc đầu lỗi thì thân màn đã báo; chỉ báo thêm khi còn giữ nội dung cũ.
      if (next.isLoading || !next.hasValue || _isGone(next.error)) return;
      if (next.error case final Failure failure) _snack(_messageFor(failure));
    });
    final value = ref.watch(_provider);
    final gone = _isGone(value.error);
    final trip = gone ? null : value.value;
    return PopScope(
      canPop: _pending != _Pending.delete && _pending != _Pending.leave,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(trip?.title ?? widget.title ?? l.notDetermined)),
        body: gone
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s5),
                  child: Text(l.tripNotFound, style: AppTypography.body, textAlign: TextAlign.center),
                ),
              )
            : trip != null
            ? _rows(trip)
            : AsyncStateView<TripSummary>(value: value, isEmpty: (_) => false, onRetry: _reload, data: _rows),
      ),
    );
  }

  Widget _rows(TripSummary trip) {
    final l = context.l10n;
    final owner = trip.canDelete;
    final chat = ref.read(communityNavigatorProvider);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      children: [
        _box([
          if (chat.canOpenTripChat(context))
            _row(AppIcons.chatCircle, l.tripManageChat, () => chat.openTripChat(context, widget.tripId)),
          if (owner) _row(AppIcons.shareNetwork, l.tripsShare, () => _share(trip)),
          _row(AppIcons.users, l.collabMembers, () => _openMembers(trip)),
          if (trip.myRole.canManageTrip) _row(AppIcons.calendar, l.tripManageInfo, _editInfo),
        ]),
        if (trip.hasItinerary ?? false) ...[
          AppSection(title: l.tripManageRetell),
          _box([
            _row(AppIcons.filmSlate, l.recapTitle, () => _recap(trip)),
            _row(
              AppIcons.fileArrowDown,
              l.itineraryMenuExport,
              () => _export(trip),
              waiting: _pending == _Pending.export,
            ),
          ]),
        ],
        const SizedBox(height: AppSpace.s4),
        _box([
          if (owner)
            _row(
              AppIcons.trash,
              l.tripsDeleteAction,
              () => _delete(trip),
              danger: true,
              waiting: _pending == _Pending.delete && !_asking,
            )
          else
            _row(
              AppIcons.signOut,
              l.tripsLeaveAction,
              () => _leave(trip),
              danger: true,
              waiting: _pending == _Pending.leave && !_asking,
            ),
        ]),
      ],
    );
  }

  /// Lề ngang nằm ở hộp, không ở danh sách: [AppSection] tự có lề riêng.
  Widget _box(List<Widget> rows) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
            row,
          ],
        ],
      ),
    ),
  );

  /// Dòng nguy hiểm chữ đỏ, không có mũi tên (page spec RD-11).
  Widget _row(IconData icon, String label, VoidCallback onTap, {bool danger = false, bool waiting = false}) {
    final color = danger ? AppColors.error : AppColors.textPrimary;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _pending == null,
        child: AppRowLayout(
          icon: icon,
          iconColor: danger ? AppColors.error : AppColors.primary,
          title: Text(label, style: AppTypography.body.copyWith(color: color)),
          trailing: [
            if (waiting)
              const SizedBox.square(
                dimension: AppMetrics.icon,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (!danger)
              Icon(AppIcons.caretRight, size: AppMetrics.icon, color: AppColors.textMuted),
          ],
          onTap: _pending == null ? onTap : null,
        ),
      ),
    );
  }
}

bool _isGone(Object? error) => error is ApiFailure && error.code == 'TRIP_NOT_FOUND';
