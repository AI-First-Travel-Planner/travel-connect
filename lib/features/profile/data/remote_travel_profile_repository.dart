import '../../../core/result/result.dart';
import '../domain/travel_preferences.dart';
import '../domain/travel_profile_repository.dart';
import 'dto/travel_profile_dto.dart';
import 'travel_profile_api.dart';

/// Hồ sơ du lịch qua `travel-backend` (account-api v1.2, TASK-014).
class RemoteTravelProfileRepository implements TravelProfileRepository {
  RemoteTravelProfileRepository({required this._api});

  final TravelProfileApi _api;

  @override
  Future<Result<TravelPreferences>> fetch() async => _map(await _api.get());

  @override
  Future<Result<TravelPreferences>> save(TravelPreferences p) async {
    final interests = TravelInterest.values.where(p.interests.contains).map((e) => e.wire).toList();
    return _map(await _api.put(TravelProfileDto(
      age: p.age,
      // Bỏ hết sở thích thì gửi `null`: mảng rỗng là lỗi `ACCOUNT_PROFILE_LIST_EMPTY` (§3.2).
      interests: interests.isEmpty ? null : interests,
      travelStyle: p.style?.wire,
      usualBudgetVnd: p.budgetVnd,
      preferredTransport: p.transport?.wire,
    )));
  }

  static Result<TravelPreferences> _map(Result<TravelProfileDto> result) => switch (result) {
        Ok(:final value) => Ok(TravelPreferences(
            age: value.age,
            interests: {
              // Giá trị lạ ra `null` và bị bỏ.
              for (final wire in value.interests ?? const <String>[]) ?TravelInterest.fromWire(wire),
            },
            style: TravelStyle.fromWire(value.travelStyle),
            budgetVnd: value.usualBudgetVnd,
            transport: TransportMode.fromWire(value.preferredTransport),
          )),
        Err(:final failure) => Err(failure),
      };
}
