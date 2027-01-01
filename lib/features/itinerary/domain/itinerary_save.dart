import '../../../core/result/result.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import 'itinerary.dart';

// Nền ghi lịch bằng `PUT …/itinerary/activities` (`itinerary-api.md` v0.11 §2.8). `PUT` thay toàn bộ danh sách:
// hoạt động vắng trong thân là bị xoá, nên bản nháp luôn dựng từ cả `Itinerary`, không dựng từ dữ liệu của màn.

/// Một hoạt động trong thân gửi đi; [id] `null` là hoạt động mới.
class DraftActivity {
  const DraftActivity({
    required this.id,
    required this.placeId,
    required this.startTime,
    required this.endTime,
    this.isPinned,
    this.isManuallyEdited,
    this.note,
    this.budgetVnd,
    this.backupPlaceId,
  });

  final String? id;
  final String placeId;
  final int startTime;
  final int endTime;

  /// Chỉ có khi áp đề xuất của La Cà (TASK-122 §11 A7); sửa thường để `null` nên không gửi.
  final bool? isPinned;

  /// Chỉ có ở thân Hoàn tác đề xuất, dòng có `id` (TASK-124 FR-T124-3), và thân Hoàn tác sau tối ưu (TASK-123 FR-T123-6); `null` thì không gửi.
  final bool? isManuallyEdited;

  /// Ba giá trị đang lưu của hoạt động, chỉ gửi khi [id] `null`, để Hoàn tác một lần xoá không làm mất (v0.21 §2.8).
  /// [note] là PII, không log.
  final String? note;
  final int? budgetVnd;
  final String? backupPlaceId;
}

class DraftDay {
  const DraftDay({required this.date, required this.activities, this.meals});

  final DateTime date;
  final List<DraftActivity> activities;

  /// Quán theo bữa, chỉ khi áp đề xuất đổi quán; `null` thì không gửi (máy chủ giữ quán).
  final List<ProposalMeal>? meals;
}

/// Bản nháp lịch để lưu: [version] đang giữ và mọi ngày, kể cả ngày trống.
class ItinerarySaveDraft {
  const ItinerarySaveDraft({required this.version, required this.days, this.validUntil, this.lodgingOptions});

  /// Thân áp đề xuất của La Cà (TASK-122 FR-T122-4): `days`, `lodgingOptions` nguyên văn từ đề xuất,
  /// `version = baseVersion`, `validUntil = expiresAt`. Không có `isManuallyEdited` (§2.8).
  factory ItinerarySaveDraft.fromProposal(ChangeProposal proposal) => ItinerarySaveDraft(
    version: proposal.baseVersion,
    validUntil: proposal.expiresAt,
    lodgingOptions: proposal.lodgingOptions,
    days: [
      for (final day in proposal.days)
        DraftDay(
          date: day.date,
          meals: day.meals,
          activities: [
            for (final a in day.activities)
              DraftActivity(
                id: a.id,
                placeId: a.placeId,
                startTime: a.startTime,
                endTime: a.endTime,
                isPinned: a.isPinned,
              ),
          ],
        ),
    ],
  );

  factory ItinerarySaveDraft.from(Itinerary itinerary) => ItinerarySaveDraft(
    version: itinerary.version,
    days: [
      for (final day in itinerary.days)
        DraftDay(
          date: day.date,
          activities: [
            for (final activity in day.activities)
              DraftActivity(
                id: activity.id,
                placeId: activity.place.id,
                startTime: activity.startTime,
                endTime: activity.endTime,
                note: activity.note,
                budgetVnd: activity.budgetVnd,
                backupPlaceId: activity.backup?.id,
              ),
          ],
        ),
    ],
  );

  /// Bản chụp để Hoàn tác sau tối ưu (TASK-123 FR-T123-6): như [ItinerarySaveDraft.from], mỗi hoạt động mang thêm
  /// `isManuallyEdited` cũ để lần tạo lại hay tối ưu sau không giữ chỗ những nơi vừa bị dời (§2.10 đoạn Áp dụng).
  factory ItinerarySaveDraft.restoreOf(Itinerary itinerary) => ItinerarySaveDraft(
    version: itinerary.version,
    days: [
      for (final day in itinerary.days)
        DraftDay(
          date: day.date,
          activities: [
            for (final activity in day.activities)
              DraftActivity(
                id: activity.id,
                placeId: activity.place.id,
                startTime: activity.startTime,
                endTime: activity.endTime,
                isManuallyEdited: activity.isManuallyEdited,
                note: activity.note,
                budgetVnd: activity.budgetVnd,
                backupPlaceId: activity.backup?.id,
              ),
          ],
        ),
    ],
  );

  final int version;
  final List<DraftDay> days;

  /// Chỉ có khi áp đề xuất: máy chủ kiểm hạn lúc lưu (`409 ITINERARY_PROPOSAL_EXPIRED`).
  final DateTime? validUntil;

  /// Có khi áp đề xuất hoặc đổi chỗ ở ([withLodging]); `null` thì không gửi (máy chủ giữ chỗ ở).
  final List<ProposalLodging>? lodgingOptions;

  /// Thêm một hoạt động mới vào [date]. Ngày không có trong lịch là lỗi lập trình: lặng lẽ bỏ qua thì lần lưu
  /// vẫn "thành công" mà không thêm gì.
  ItinerarySaveDraft add({
    required DateTime date,
    required String placeId,
    required int startTime,
    required int endTime,
  }) {
    if (!days.any((d) => isSameDate(d.date, date))) throw ArgumentError.value(date, 'date', 'không có trong lịch');
    return ItinerarySaveDraft(
      version: version,
      days: [
        for (final day in days)
          if (isSameDate(day.date, date))
            DraftDay(
              date: day.date,
              meals: day.meals,
              activities: [
                ...day.activities,
                DraftActivity(id: null, placeId: placeId, startTime: startTime, endTime: endTime),
              ],
            )
          else
            day,
      ],
    );
  }

  /// Đổi giờ một hoạt động, giữ ngày (TASK-120 FR-T120-1). `id` không có trong bản nháp là lỗi lập trình.
  ItinerarySaveDraft retime(String activityId, int startTime, int endTime) {
    final current = _of(activityId);
    return _map((day) => [
      for (final a in day.activities) identical(a, current) ? _timed(a, startTime, endTime) : a,
    ]);
  }

  /// Chuyển hoạt động sang [date]. Giữ `id` để máy chủ hiểu là chuyển, không phải xoá rồi thêm.
  ItinerarySaveDraft moveTo(String activityId, DateTime date, int startTime, int endTime) {
    final current = _of(activityId);
    if (!days.any((d) => isSameDate(d.date, date))) throw ArgumentError.value(date, 'date', 'không có trong lịch');
    return _map((day) => [
      for (final a in day.activities)
        if (!identical(a, current)) a,
      if (isSameDate(day.date, date)) _timed(current, startTime, endTime),
    ]);
  }

  /// Đổi nơi của một hoạt động, giữ `id`, giờ và cố định (journal 2026-12-29-rd-63-dai-goi-y AC-13).
  ItinerarySaveDraft replacePlace(String activityId, String placeId) {
    final current = _of(activityId);
    return _map((day) => [
      for (final a in day.activities)
        identical(a, current)
            ? DraftActivity(id: a.id, placeId: placeId, startTime: a.startTime, endTime: a.endTime, isPinned: a.isPinned)
            : a,
    ]);
  }

  /// Gửi kèm quán của [date]; bữa không có trong [meals] thì máy chủ giữ nguyên.
  ItinerarySaveDraft withMeals(DateTime date, List<ProposalMeal> meals) => ItinerarySaveDraft(
    version: version,
    validUntil: validUntil,
    lodgingOptions: lodgingOptions,
    days: [
      for (final day in days)
        isSameDate(day.date, date) ? DraftDay(date: day.date, meals: meals, activities: day.activities) : day,
    ],
  );

  /// Gửi kèm danh sách chỗ ở của [destinationId]; điểm đến khác thì máy chủ giữ nguyên (TASK-166).
  ItinerarySaveDraft withLodging(String destinationId, List<String> placeIds) => ItinerarySaveDraft(
    version: version,
    validUntil: validUntil,
    lodgingOptions: [ProposalLodging(destinationId: destinationId, placeIds: placeIds)],
    days: days,
  );

  /// Bỏ hoạt động khỏi thân: `PUT` thay toàn bộ danh sách nên vắng là bị xoá (§2.8).
  ItinerarySaveDraft remove(String activityId) {
    final current = _of(activityId);
    return _map((day) => [
      for (final a in day.activities)
        if (!identical(a, current)) a,
    ]);
  }

  /// Thân Hoàn tác đề xuất (TASK-124 FR-T124-3): lịch [before] kèm `isPinned`, `isManuallyEdited` cũ, đặt lên
  /// [applied] bằng [undoOnto]. Quán chỉ gửi cho bữa [proposal] đã đổi, chỗ ở chỉ cho điểm đến đã đổi; không có
  /// `validUntil`.
  factory ItinerarySaveDraft.undoProposal(Itinerary before, ChangeProposal proposal, Itinerary applied) {
    List<ProposalMeal>? mealsOf(ItineraryDay day) {
      final changed = proposal.days.where((d) => isSameDate(d.date, day.date)).firstOrNull?.meals;
      if (changed == null || changed.isEmpty) return null;
      return [for (final kind in {for (final m in changed) m.meal}) mealLists(day, kind)];
    }

    final undo = ItinerarySaveDraft(
      version: before.version,
      days: [
        for (final day in before.days)
          DraftDay(
            date: day.date,
            meals: mealsOf(day),
            activities: [
              for (final a in day.activities)
                DraftActivity(
                  id: a.id,
                  placeId: a.place.id,
                  startTime: a.startTime,
                  endTime: a.endTime,
                  isPinned: a.isPinned,
                  isManuallyEdited: a.isManuallyEdited,
                  note: a.note,
                  budgetVnd: a.budgetVnd,
                  backupPlaceId: a.backup?.id,
                ),
            ],
          ),
      ],
    ).undoOnto(applied);
    return ItinerarySaveDraft(
      version: undo.version,
      days: undo.days,
      lodgingOptions: proposal.lodgingOptions.isEmpty
          ? null
          : [
              for (final l in proposal.lodgingOptions)
                ProposalLodging(
                  destinationId: l.destinationId,
                  placeIds: [for (final c in before.lodgingOptions[l.destinationId] ?? const <StayChoice>[]) c.id],
                ),
            ],
    );
  }

  /// Bản chụp này (lịch trước lần sửa) thành thân hoàn tác của lần lưu trả về [after] (`PRD.md` FR-LT-25): `version`
  /// của lần lưu đó, nơi đã bị xoá gửi lại như nơi mới (giữ `isPinned`, bỏ `isManuallyEdited`: §2.8 bỏ qua field này
  /// với hoạt động mới; mang theo ghi chú, ngân sách, dự phòng cũ). Có [lodgingOptions] thì gửi lại nguyên văn để chỗ ở về như cũ (TASK-166 FR-T166-2).
  ItinerarySaveDraft undoOnto(Itinerary after) => ItinerarySaveDraft(
    version: after.version,
    lodgingOptions: lodgingOptions,
    days: _map((day) => [
      for (final a in day.activities)
        a.id == null || after.find(a.id!) != null
            ? a
            : DraftActivity(
                id: null,
                placeId: a.placeId,
                startTime: a.startTime,
                endTime: a.endTime,
                isPinned: a.isPinned,
                note: a.note,
                budgetVnd: a.budgetVnd,
                backupPlaceId: a.backupPlaceId,
              ),
    ]).days,
  );

  /// [current] đã mang đúng nội dung bản nháp chưa, để kết luận một lần gửi chưa rõ kết quả (TASK-120 §6 luật 5).
  /// Dòng có `id` đối chiếu cả nơi: đề xuất đổi nơi giữ `id` (TASK-122, Sang chốt 27/12). Dòng mới (`id = null`)
  /// đối chiếu theo nơi, ngày và giờ vì máy chủ cấp `id` khi lưu.
  bool isReflectedIn(Itinerary current) {
    final left = {
      for (final day in current.days)
        for (final a in day.activities) a.id: (day: day, activity: a),
    };
    bool matches(({ItineraryDay day, ItineraryActivity activity}) hit, DateTime date, DraftActivity a) =>
        isSameDate(hit.day.date, date) && hit.activity.startTime == a.startTime && hit.activity.endTime == a.endTime;

    for (final day in days) {
      for (final a in day.activities.where((a) => a.id != null)) {
        final hit = left.remove(a.id);
        if (hit == null || hit.activity.place.id != a.placeId || !matches(hit, day.date, a)) return false;
      }
    }
    for (final day in days) {
      for (final a in day.activities.where((a) => a.id == null)) {
        final id = left.entries
            .where((e) => e.value.activity.place.id == a.placeId && matches(e.value, day.date, a))
            .firstOrNull
            ?.key;
        if (id == null) return false;
        left.remove(id);
      }
    }
    return left.isEmpty;
  }

  DraftActivity _of(String activityId) =>
      days.expand((d) => d.activities).where((a) => a.id == activityId).firstOrNull ??
      (throw ArgumentError.value(activityId, 'activityId', 'không có trong lịch'));

  ItinerarySaveDraft _map(List<DraftActivity> Function(DraftDay day) activities) => ItinerarySaveDraft(
    version: version,
    validUntil: validUntil,
    lodgingOptions: lodgingOptions,
    days: [for (final day in days) DraftDay(date: day.date, meals: day.meals, activities: activities(day))],
  );

  static DraftActivity _timed(DraftActivity a, int startTime, int endTime) => DraftActivity(
    id: a.id,
    placeId: a.placeId,
    startTime: startTime,
    endTime: endTime,
    isPinned: a.isPinned,
    isManuallyEdited: a.isManuallyEdited,
    note: a.note,
    budgetVnd: a.budgetVnd,
    backupPlaceId: a.backupPlaceId,
  );
}

/// Mỗi điểm đến giữ tối đa ba chỗ ở (§2.8 `lodgingOptions[].placeIds`).
const _lodgingMax = 3;

/// Danh sách chỗ ở sau khi chọn [to]: [to] đứng đầu (máy chủ dùng chỗ đầu để tính chi phí), rồi các chỗ cũ.
List<String> swapLodging(List<StayChoice> current, String to) => [
  to,
  for (final c in current)
    if (c.id != to) c.id,
].take(_lodgingMax).toList();

/// Quán của một bữa như đang lưu, để gửi lại nguyên văn khi Hoàn tác.
ProposalMeal mealLists(ItineraryDay day, ProposalMealKind kind) {
  final choices = day.diningOptions.where((c) => c.meal?.name == kind.name);
  return ProposalMeal(
    meal: kind,
    selectedPlaceIds: [
      for (final c in choices)
        if (c.isSelected) c.id,
    ],
    alternativePlaceIds: [
      for (final c in choices)
        if (!c.isSelected) c.id,
    ],
  );
}

/// Các bữa phải gửi khi thay quán [from] của [meal] bằng [to]: [from] thành quán dự phòng (mỗi bữa máy chủ giữ một
/// quán dự phòng). [to] đang có ở bữa khác thì bỏ khỏi bữa đó, vì máy chủ không nhận một quán ở hai bữa (§2.8).
List<ProposalMeal> swapMeal(ItineraryDay day, DiningMeal meal, {required String from, required String to}) => [
  for (final kind in ProposalMealKind.values)
    if (mealLists(day, kind) case ProposalMeal(selectedPlaceIds: final selected, alternativePlaceIds: final others))
      if (kind.name == meal.name)
        ProposalMeal(
          meal: kind,
          // [to] cũng đang chọn (cà phê có hai quán) thì đổi chỗ hai quán.
          selectedPlaceIds: selected.contains(from)
              ? [for (final id in selected) id == from ? to : (id == to ? from : id)]
              : [to],
          alternativePlaceIds: selected.contains(to) ? others : [from],
        )
      else if (selected.contains(to) || others.contains(to))
        ProposalMeal(
          meal: kind,
          selectedPlaceIds: [
            for (final id in selected)
              if (id != to) id,
          ],
          alternativePlaceIds: [
            for (final id in others)
              if (id != to) id,
          ],
        ),
];

bool isSameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Cắt hai đầu và gộp khoảng trắng liền nhau thành một. App gửi tên nơi tự nhập đã gộp sẵn, và so tên máy chủ trả
/// cũng qua đây (TASK-033 FR-T033-5). Khác dạng Unicode thì không chuẩn hoá được nếu không thêm package.
String collapseSpaces(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Khoá nhận dạng một nơi khi đối chiếu lần lưu (TASK-033 FR-T033-5): nơi có sẵn theo `placeId`, nơi tự nhập
/// theo tên đã gộp khoảng trắng vì máy chủ chỉ cấp `place.id` sau khi lưu.
final class PlaceKey {
  const PlaceKey.catalog(String this.placeId) : name = null;

  PlaceKey.custom(String name) : placeId = null, name = collapseSpaces(name);

  final String? placeId;
  final String? name;

  bool get isCustom => placeId == null;

  @override
  bool operator ==(Object other) => other is PlaceKey && other.placeId == placeId && other.name == name;

  @override
  int get hashCode => Object.hash(placeId, name);
}

/// Thân `POST …/itinerary/activities` cho nơi tự nhập (`itinerary.md` §2.3, nháp). Chưa có toạ độ: ghim vị trí ở
/// TASK-107. [endTime] chỉ để đối chiếu; thân gửi thời lượng.
class CustomActivityRequest {
  const CustomActivityRequest({
    required this.itineraryVersion,
    required this.name,
    required this.kind,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  final int itineraryVersion;
  final String name;
  final ActivityKind kind;
  final DateTime date;
  final int startTime;
  final int endTime;

  int get durationMinutes => endTime - startTime;
}

/// Kết luận khi đối chiếu một lần lưu chưa rõ kết quả với lịch vừa đọc (TASK-032 §6 luật 6).
enum SaveCheck {
  /// Đã vào lịch.
  saved,

  /// Chưa vào, và `version` đã qua bản gốc nên lần gửi cũ không thể vào nữa.
  superseded,

  /// Chưa thấy, `version` còn bằng bản gốc: lần gửi cũ còn có thể tới muộn.
  pending,
}

/// Bản ghi tạo **trước khi** gửi, để còn đối chiếu khi không nhận được câu trả lời. Nơi có sẵn có [placeId]; nơi
/// tự nhập có [customName] (đã gộp khoảng trắng).
class UnclearSave {
  const UnclearSave({
    required this.baseVersion,
    required this.baseActivityIds,
    this.placeId,
    this.customName,
    required this.placeName,
    required this.date,
    required this.startTime,
    required this.endTime,
  }) : assert((placeId == null) != (customName == null), 'đúng một trong placeId, customName');

  factory UnclearSave.on(
    Itinerary base, {
    String? placeId,
    String? customName,
    required String placeName,
    required DateTime date,
    required int startTime,
    required int endTime,
  }) => UnclearSave(
    baseVersion: base.version,
    baseActivityIds: {
      for (final day in base.days)
        for (final activity in day.activities) activity.id,
    },
    placeId: placeId,
    customName: customName == null ? null : collapseSpaces(customName),
    placeName: placeName,
    date: date,
    startTime: startTime,
    endTime: endTime,
  );

  final int baseVersion;
  final Set<String> baseActivityIds;
  final String? placeId;
  final String? customName;
  final String placeName;
  final DateTime date;
  final int startTime;
  final int endTime;

  PlaceKey get key => placeId != null ? PlaceKey.catalog(placeId!) : PlaceKey.custom(customName!);

  /// Chỉ tính là đã lưu khi có hoạt động **mới** trùng cả nơi, ngày, giờ bắt đầu và giờ kết thúc. Nơi tự nhập so
  /// theo tên và `origin` khác `catalog`; `origin` vắng hoặc lạ vẫn khớp: báo "đã thêm" nhầm thì người dùng nhìn
  /// lịch thấy ngay, còn bỏ sót thì thêm trùng.
  SaveCheck checkAgainst(Itinerary current) {
    for (final day in current.days) {
      if (!isSameDate(day.date, date)) continue;
      for (final a in day.activities) {
        if (!baseActivityIds.contains(a.id) &&
            _samePlace(a.place) &&
            a.startTime == startTime &&
            a.endTime == endTime) {
          return SaveCheck.saved;
        }
      }
    }
    return current.version > baseVersion ? SaveCheck.superseded : SaveCheck.pending;
  }

  bool _samePlace(ActivityPlace place) {
    final name = customName;
    if (name == null) return place.id == placeId;
    return place.origin != PlaceOrigin.catalog && collapseSpaces(place.name) == name;
  }
}

/// Lưu cả lịch kèm `version`. Phiếu sửa sau (xoá, đổi giờ, chuyển ngày) đi cùng đường này.
abstract interface class ItinerarySaveRepository {
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft);

  /// Bỏ một dòng "Chưa xếp giờ" (`itinerary-api.md` v0.20 §2.12).
  Future<Result<Itinerary>> removeSuggestion(String tripId, String suggestionId, int version);
}

/// Thêm một nơi tự nhập bằng `POST` (TASK-033). Tách khỏi [ItinerarySaveRepository] vì `POST` có `Idempotency-Key`
/// và nhận lịch trong `data.itinerary`. [idempotencyKey] do người gọi sinh một lần cho mỗi thân và giữ nguyên khi thử lại.
abstract interface class CustomActivityRepository {
  Future<Result<Itinerary>> add(String tripId, CustomActivityRequest request, String idempotencyKey);
}

/// Tìm nơi của một điểm đến (`place-api.md` v0.1 §2.1). [type] `null` là mọi loại.
abstract interface class PlaceSearchRepository {
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q});
}
