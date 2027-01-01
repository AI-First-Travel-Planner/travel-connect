import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../app/community_navigator.dart';
import '../../features/assistant/data/assistant_api.dart';
import '../../features/assistant/data/remote_assistant_repository.dart';
import '../../features/assistant/state/assistant_chat_controller.dart';
import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/remote_auth_repository.dart';
import '../../features/auth/data/unconfigured_identity_client.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/identity_client.dart';
import '../../features/auth/presentation/auth_legal_documents.dart';
import '../../features/checkin/data/checkin_api.dart';
import '../../features/checkin/data/remote_checkin_repository.dart';
import '../../features/checkin/state/checkin_places_controller.dart';
import '../../features/checkin/state/checkin_trips.dart';
import '../../features/explore_map/data/explore_map_api.dart';
import '../../features/explore_map/data/remote_explore_map_repository.dart';
import '../../features/explore_map/state/explore_map_controller.dart';
import '../../features/itinerary/data/itinerary_api.dart';
import '../../features/itinerary/data/itinerary_day_destination_lookup.dart';
import '../../features/itinerary/data/itinerary_extras_lookup.dart';
import '../../features/itinerary/data/itinerary_repository_provider.dart';
import '../../features/itinerary/data/remote_itinerary_repository.dart';
import '../../features/itinerary/data/remote_trip_memory_repository.dart';
import '../../features/itinerary_options/data/planner_api.dart';
import '../../features/itinerary_options/data/remote_plan_options_repository.dart';
import '../../features/itinerary_options/data/remote_planner_repository.dart';
import '../../features/itinerary_options/state/plan_job_controller.dart';
import '../../features/itinerary_options/state/plan_options_controller.dart';
import '../../features/map/data/remote_trip_map_photos_repository.dart';
import '../../features/map/data/remote_trip_map_repository.dart';
import '../../features/map/data/trip_map_api.dart';
import '../../features/map/data/trip_map_repository_provider.dart';
import '../../features/map/state/trip_map_photos_controller.dart';
import '../../features/place/data/place_api.dart';
import '../../features/place/data/place_review_api.dart';
import '../../features/place/data/place_shared_trip_api.dart';
import '../../features/place/data/remote_place_repository.dart';
import '../../features/place/data/remote_place_review_repository.dart';
import '../../features/place/data/remote_place_shared_trip_repository.dart';
import '../../features/place/state/place_detail_controller.dart';
import '../../features/place/state/place_review_controller.dart';
import '../../features/place/state/place_shared_trips_controller.dart';
import '../../features/profile/data/blocked_people_api.dart';
import '../../features/profile/data/community_profile_api.dart';
import '../../features/profile/data/notification_settings_api.dart';
import '../../features/profile/data/remote_blocked_people_repository.dart';
import '../../features/profile/data/remote_notification_settings_repository.dart';
import '../../features/profile/data/remote_profile_repository.dart';
import '../../features/profile/data/remote_travel_profile_repository.dart';
import '../../features/profile/data/travel_profile_api.dart';
import '../../features/profile/state/account_deletion.dart';
import '../../features/profile/state/blocked_people_controller.dart';
import '../../features/share/data/remote_my_trip_shares_repository.dart';
import '../../features/share/data/remote_trip_share_repository.dart';
import '../../features/share/data/trip_share_api.dart';
import '../../features/share/state/my_trip_shares_provider.dart';
import '../../features/share/state/trip_share_controller.dart';
import '../../features/profile/state/legal_documents.dart';
import '../../features/profile/state/my_profile_controller.dart';
import '../../features/profile/state/notification_settings_controller.dart';
import '../../features/profile/state/profile_display_name.dart';
import '../../features/profile/state/travel_profile_controller.dart';
import '../../features/tour/data/remote_tour_repository.dart';
import '../../features/tour/data/tour_api.dart';
import '../../features/tour/state/tour_controllers.dart';
import '../../features/trip_create/data/destination_order_api.dart';
import '../../features/trip_create/data/remote_destination_order_repository.dart';
import '../../features/trip_create/data/remote_trip_create_repository.dart';
import '../../features/trip_create/data/remote_trip_edit_repository.dart';
import '../../features/trip_create/data/trip_create_api.dart';
import '../../features/trip_create/data/trip_edit_api.dart';
import '../../features/trip_create/state/destination_order_controller.dart';
import '../../features/trip_create/state/trip_edit_controller.dart';
import '../../features/trip_create/state/trip_submit_controller.dart';
import '../../features/trip_recap/data/remote_recap_repository.dart';
import '../../features/trip_recap/state/recap_controller.dart';
import '../firebase/firebase_push_client.dart';
import '../location/geolocator_location_service.dart';
import '../location/location_service.dart';
import '../media/image_sanitizer.dart';
import '../media/image_source_client.dart';
import '../media/photo_library.dart';
import '../mock/fixture_loader.dart';
import '../network/api_client.dart';
import '../network/api_interceptors.dart';
import '../security/secure_key_value_store.dart';
import '../push/local_banner_client.dart';
import '../shared/activity_extras/state/activity_extras_provider.dart';
import '../shared/push_device/data/push_device_api.dart';
import '../shared/push_device/data/remote_push_device_repository.dart';
import '../shared/push_device/state/push_banner_controller.dart';
import '../shared/push_device/state/push_registration_controller.dart';
import '../result/result.dart';
import '../shared/community/data/comment_api.dart';
import '../shared/community/data/feed_api.dart';
import '../shared/community/data/people_api.dart';
import '../shared/community/data/remote_comment_repository.dart';
import '../shared/community/data/remote_feed_repository.dart';
import '../shared/community/data/remote_people_repository.dart';
import '../shared/community/data/remote_safety_repository.dart';
import '../shared/community/data/safety_api.dart';
import '../shared/community/data/remote_shared_trip_repository.dart';
import '../shared/community/data/shared_trip_api.dart';
import '../shared/community/state/community_interactions.dart';
import '../shared/community/state/community_providers.dart';
import '../shared/community/state/my_following_count.dart';
import '../shared/media/data/direct_uploader.dart';
import '../shared/media/data/media_api.dart';
import '../shared/media/data/remote_media_repository.dart';
import '../shared/media/state/media_upload_controller.dart';
import '../shared/notifications/data/notification_api.dart';
import '../shared/notifications/data/remote_notification_repository.dart';
import '../shared/notifications/state/notification_inbox_controller.dart';
import '../shared/saved/data/remote_saved_repository.dart';
import '../shared/saved/data/saved_api.dart';
import '../shared/saved/state/saved_controller.dart';
import '../shared/destinations/data/destination_api.dart';
import '../shared/destinations/data/remote_destination_catalog_repository.dart';
import '../shared/destinations/state/destination_catalog_provider.dart';
import '../shared/destinations/state/destination_photos_provider.dart';
import '../shared/trip_expense/data/remote_trip_expense_repository.dart';
import '../shared/trip_expense/data/trip_expense_repository_provider.dart';
import '../shared/trip_list/data/remote_trip_manage_repository.dart';
import '../shared/trip_list/data/trip_manage_api.dart';
import '../shared/trip_list/state/day_destination_provider.dart';
import '../shared/trip_list/state/trip_list_controller.dart';
import '../shared/trip_members/data/remote_trip_members_repository.dart';
import '../shared/trip_members/data/trip_members_api.dart';
import '../shared/trip_members/state/trip_members_providers.dart';
import 'account_display_name.dart';
import 'debug_hooks.dart';

/// Địa chỉ máy chủ theo flavor (vd staging Railway: `https://travel-backend-staging-50a365ac.up.railway.app`).
const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

// Provider nền: mặc định ném lỗi để quên override là biết ngay, không chạy nhầm.
final accessTokenSourceProvider = Provider<AccessTokenSource>(
  (ref) => throw UnimplementedError('accessTokenSourceProvider chưa được override'),
);

final identityClientProvider = Provider<IdentityClient>(
  (ref) => throw UnimplementedError('identityClientProvider chưa được override'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('authRepositoryProvider chưa được override'),
);

final fixtureLoaderProvider = Provider<FixtureLoader>(
  (ref) => throw UnimplementedError('fixtureLoaderProvider chưa được override'),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => throw UnimplementedError('apiClientProvider chưa được override'),
);

/// Đăng ký máy nhận đẩy ở mọi bản (TASK-153, notification-api v0.1 §2.5, ADR-E12).
final _pushOverrides = <Override>[
  pushClientProvider.overrideWith((ref) => FirebasePushClient()),
  localBannerClientProvider.overrideWith((ref) => AndroidLocalBannerClient()),
  secureKeyValueStoreProvider.overrideWithValue(const DeviceSecureKeyValueStore()),
  pushDeviceRepositoryProvider.overrideWith(
    (ref) => RemotePushDeviceRepository(api: PushDeviceApi(ref.watch(apiClientProvider))),
  ),
];

/// ApiClient dùng chung cho cả hai bản: domain đã nối backend gọi qua đây dù domain khác còn giả.
final _apiClientOverride = apiClientProvider.overrideWith((ref) {
  final client = ApiClient(
    baseUrl: _apiBaseUrl,
    tokens: ref.watch(accessTokenSourceProvider),
    interceptors: ref.watch(debugHooksProvider)?.dioInterceptors ?? const [],
  );
  ref.onDispose(client.close);
  return client;
});

/// Chính sách, điều khoản ở RD-39 và RD-47 mở cùng cách với màn đăng ký (TASK-103, account-api §2.1).
final legalDocumentsOverride = legalDocumentsProvider.overrideWith(
  (ref) => (document, {required messenger, required isVisible, required onBusy}) => AuthLegalDocuments().open(
        repository: ref.read(authRepositoryProvider),
        messenger: messenger,
        terms: document == LegalDocument.terms,
        isAuthVisible: isVisible,
        onBusy: onBusy,
      ),
);

/// Đăng nhập ở mọi bản: Firebase ([identity]) + `travel-backend`, không còn tài khoản giả (Sang chốt 21/12).
List<Override> _authOverrides(IdentityClient identity) => [
      identityClientProvider.overrideWithValue(identity),
      accessTokenSourceProvider.overrideWith(
        (ref) => IdentityAccessTokenSource(ref.watch(identityClientProvider)),
      ),
      authRepositoryProvider.overrideWith(
        (ref) => RemoteAuthRepository(
          api: AuthApi(ref.watch(apiClientProvider)),
          identity: ref.watch(identityClientProvider),
        ),
      ),
      // Xoá tài khoản RD-74 (BUG-008) gọi `AuthRepository` qua cầu nối của `profile`, feature không import `auth`.
      accountDeletionProvider.overrideWith((ref) => ref.watch(authRepositoryProvider).deleteAccount),
      legalDocumentsOverride,
      _apiClientOverride,
    ];

/// Chuyến đi (danh sách, xoá) đọc `travel-backend` ở mọi bản (TASK-019, Sang chốt 21/12: không mock nữa).
/// Chuyến tạo ở app chưa lên máy chủ không hiện ở RD-11 cho đến TASK-020.
final _tripOverride = tripManageRepositoryProvider.overrideWith(
  (ref, _) => RemoteTripManageRepository(api: TripManageApi(ref.watch(apiClientProvider))),
);

/// Thành viên, lời mời, mã tham gia của chuyến (TASK-037).
final _tripMembersOverride = tripMembersRepositoryProvider.overrideWith(
  (ref) => RemoteTripMembersRepository(TripMembersApi(ref.watch(apiClientProvider))),
);

/// Danh mục điểm đến ở RD-31 đọc `GET /trip/destinations` ở mọi bản (TASK-020, Sang chốt 22/12: lấy hết từ máy chủ).
final _destinationOverride = destinationCatalogRepositoryProvider.overrideWith(
  (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(ref.watch(apiClientProvider))),
);

/// Ảnh điểm đến đọc cùng route, giữ theo phiên nên gắn riêng (TASK-180 §6.4).
final _destinationPhotosOverride = destinationPhotosRepositoryProvider.overrideWith(
  (ref) => RemoteDestinationCatalogRepository(api: DestinationApi(ref.watch(apiClientProvider))),
);

/// RD-31 tạo chuyến mới qua `POST /trip/trips` ở mọi bản (TASK-025, Sang chốt 22/12).
final _tripCreateOverride = tripCreateRepositoryProvider.overrideWith(
  (ref) => RemoteTripCreateRepository(api: TripCreateApi(ref.watch(apiClientProvider))),
);

/// RD-31 đọc và sửa chuyến đã có qua `GET`, `PATCH /trip/trips/{id}` ở mọi bản (TASK-026).
final _tripEditOverride = tripEditRepositoryProvider.overrideWith(
  (ref) => RemoteTripEditRepository(api: TripEditApi(ref.watch(apiClientProvider))),
);

/// Thứ tự điểm đến ở RD-31 đọc `GET /routing/destination-order` ở mọi bản (TASK-083).
final _destinationOrderOverride = destinationOrderRepositoryProvider.overrideWith(
  (ref) => RemoteDestinationOrderRepository(api: DestinationOrderApi(ref.watch(apiClientProvider))),
);

/// Màn chờ AI (RD-61) tạo và hỏi lượt lên lịch qua `plan-jobs` ở mọi bản (TASK-021).
final _plannerOverride = plannerRepositoryProvider.overrideWith(
  (ref) => RemotePlannerRepository(api: PlannerApi(ref.watch(apiClientProvider))),
);

/// RD-62 đọc, báo, chọn phương án của lượt qua backend ở mọi bản (TASK-022).
final _planOptionsOverride = planOptionsRepositoryProvider.overrideWith(
  (ref) => RemotePlanOptionsRepository(api: PlannerApi(ref.watch(apiClientProvider))),
);

/// Trang cá nhân (RD-36) đọc và lưu hồ sơ qua `travel-backend` ở mọi bản (TASK-016, community-api v0.1.3).
final _profileOverride = profileRepositoryProvider.overrideWith(
  (ref) => RemoteProfileRepository(api: CommunityProfileApi(ref.watch(apiClientProvider))),
);

/// Người đã chặn (RD-47e) đọc và bỏ chặn qua `travel-backend` ở mọi bản (TASK-101, community-api v0.1.3).
final _blockedPeopleOverride = blockedPeopleRepositoryProvider.overrideWith(
  (ref) => RemoteBlockedPeopleRepository(api: BlockedPeopleApi(ref.watch(apiClientProvider))),
);

/// Chi tiết địa điểm và nơi gần (RD-06) đọc qua `travel-backend` ở mọi bản (TASK-114, place-api v0.3).
final _placeOverride = placeRepositoryProvider.overrideWith(
  (ref) => RemotePlaceRepository(api: PlaceApi(ref.watch(apiClientProvider))),
);

/// Chấm sao, viết đánh giá địa điểm ở RD-06 qua `travel-backend` ở mọi bản (TASK-184, community-api v0.2 §2.11).
final _placeReviewOverride = placeReviewRepositoryProvider.overrideWith(
  (ref) => RemotePlaceReviewRepository(api: PlaceReviewApi(ref.watch(apiClientProvider))),
);

/// "Có trong {n} lịch trình" ở RD-06 qua `travel-backend` ở mọi bản (TASK-185, community-api §2.11).
final _placeSharedTripOverride = placeSharedTripRepositoryProvider.overrideWith(
  (ref) => RemotePlaceSharedTripRepository(api: PlaceSharedTripApi(ref.watch(apiClientProvider))),
);

/// Tour quanh điểm đến (RD-19) đọc qua `travel-backend` ở mọi bản (TASK-034, tour-api v0.1).
final _tourOverride = tourRepositoryProvider.overrideWith(
  (ref) => RemoteTourRepository(api: TourApi(ref.watch(apiClientProvider))),
);

/// Nơi trên bản đồ khám phá (RD-02) đọc qua `travel-backend` ở mọi bản (TASK-133, place-api v0.6).
final _exploreMapOverride = exploreMapRepositoryProvider.overrideWith(
  (ref) => RemoteExploreMapRepository(api: ExploreMapApi(ref.watch(apiClientProvider))),
);

/// Trợ lý La Cà (RD-28) gửi câu và hỏi trả lời qua `travel-backend` ở mọi bản (TASK-121, assistant-api v0.2).
final _assistantOverride = assistantRepositoryProvider.overrideWith(
  (ref) => RemoteAssistantRepository(api: AssistantApi(ref.watch(apiClientProvider))),
);

/// Loại thông báo (RD-39e, nhãn ở RD-47) đọc và lưu qua `travel-backend` ở mọi bản (TASK-102, notification-api v0.1).
final _notificationSettingsOverride = notificationSettingsRepositoryProvider.overrideWith(
  (ref) => RemoteNotificationSettingsRepository(api: NotificationSettingsApi(ref.watch(apiClientProvider))),
);

/// Hộp thông báo RD-05 đọc qua `travel-backend` ở mọi bản (TASK-149, notification-api v0.1 §2.1–2.3).
final _notificationInboxOverride = notificationRepositoryProvider.overrideWith(
  (ref) => RemoteNotificationRepository(api: NotificationApi(ref.watch(apiClientProvider))),
);

/// Tên chào ở Trang chủ (BUG-012) lấy từ hồ sơ của feature `profile`; nối ở đây để `core` không import feature.
final displayNameOverride = accountDisplayNameProvider.overrideWith((ref) => ref.watch(profileDisplayNameProvider));

/// Ảnh của mình ở Trang chủ và ô viết bình luận, cùng nguồn với tên chào (TASK-170).
final avatarOverride = accountAvatarProvider.overrideWith((ref) => ref.watch(profileAvatarProvider));

/// Tên người dùng ở phim nhìn lại (TASK-224), cùng nguồn với hai cổng trên.
final usernameOverride = accountUsernameProvider.overrideWith((ref) => ref.watch(profileUsernameProvider));

/// Hồ sơ du lịch RD-73 đọc và lưu qua `travel-backend` ở mọi bản (TASK-014, account-api v1.2).
final _travelProfileOverride = travelProfileRepositoryProvider.overrideWith(
  (ref) => RemoteTravelProfileRepository(api: TravelProfileApi(ref.watch(apiClientProvider))),
);

/// Lịch trình đã lưu (RD-63, RD-57) đọc `GET /itinerary/trips/{tripId}/itinerary` ở mọi bản (TASK-051).
/// Sửa bằng `PUT`, `PATCH`, `backup-swap`: xem [RemoteItineraryRepository] (TASK-120, TASK-029).
/// `FakeItineraryRepository` chỉ còn test dùng.
final _itineraryOverride = itineraryRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);

/// Khám phá hỏi điểm đến của hôm nay qua lịch trình đã lưu (TASK-161), `explore` không import `itinerary`.
final _dayDestinationOverride = dayDestinationLookupProvider.overrideWith(
  (ref) => ItineraryDayDestinationLookup(ref.watch(itineraryRepositoryProvider)),
);

/// RD-62 hỏi nơi nào của lịch đang có mang ghi chú, ngân sách, dự phòng (TASK-029), `itinerary_options` không import
/// `itinerary`.
final _activityExtrasOverride = activityExtrasLookupProvider.overrideWith(
  (ref) => ItineraryExtrasLookup(ref.watch(itineraryRepositoryProvider)),
);

/// Ghi lịch bằng `PUT …/itinerary/activities` và tìm nơi khi thêm hoạt động (TASK-032).
final _itinerarySaveOverride = itinerarySaveRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);

/// Thêm nơi tự nhập bằng `POST …/itinerary/activities` (TASK-033; route chờ backend, B-20).
final _customActivityOverride = customActivityRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);
final _placeSearchOverride = placeSearchRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);

/// Nơi cho các dải gợi ý của RD-63 (`place-api.md` v0.4 §2.1, §2.3).
final _placeSuggestionOverride = placeSuggestionRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);

/// Xem trước tối ưu `POST …/itinerary/optimizations` (TASK-123, RD-65).
final _itineraryOptimizeOverride = itineraryOptimizeRepositoryProvider.overrideWith(
  (ref) => RemoteItineraryRepository(api: ItineraryApi(ref.watch(apiClientProvider))),
);

/// Chi tiêu của chuyến ở RD-22 và RD-57h (TASK-226, expense-api v0.1).
final _tripExpenseOverride = tripExpenseRepositoryProvider.overrideWith(
  (ref) => RemoteTripExpenseRepository(ref.watch(apiClientProvider)),
);

/// Ảnh ở tab Kỷ niệm của chuyến (RD-63, TASK-238, community-api v0.6 §2.13).
final _tripMemoryOverride = tripMemoryRepositoryProvider.overrideWith(
  (ref) => RemoteTripMemoryRepository(ref.watch(apiClientProvider)),
);

/// Bản đồ chuyến đi (RD-56) đọc `GET …/itinerary/map` và `GET …/itinerary` ở mọi bản (TASK-086).
final _tripMapOverride = tripMapRepositoryProvider.overrideWith(
  (ref) => RemoteTripMapRepository(api: TripMapApi(ref.watch(apiClientProvider))),
);

/// Phim nhìn lại chuyến đi (RD-15) đọc cùng hai GET với RD-56 (TASK-043).
final _recapOverride = recapRepositoryProvider.overrideWith(
  (ref) => RemoteRecapRepository(ref.watch(apiClientProvider)),
);

/// Ảnh của nơi ở tấm dưới bản đồ (RD-56, TASK-145).
final _tripMapPhotosOverride = tripMapPhotosRepositoryProvider.overrideWith(
  (ref) => RemoteTripMapPhotosRepository(api: TripMapApi(ref.watch(apiClientProvider))),
);

/// Cộng đồng (RD-60, 09, 08, 10) đọc và ghi `travel-backend` ở mọi bản: bảng tin, thích, lưu (TASK-109), bình luận
/// (TASK-110), trang người khác, theo dõi (TASK-111), ẩn, chặn, báo cáo (TASK-112), chuyến chia sẻ (TASK-113),
/// nơi check-in (TASK-191).
/// Repository phải `ref.watch(communitySessionProvider)` để hết phiên thì ra bản mới (TASK-108 §6.5).
final _communityOverrides = <Override>[
  feedRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    final client = ref.watch(apiClientProvider);
    return RemoteFeedRepository(feed: FeedApi(client));
  }),
  peopleRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemotePeopleRepository(PeopleApi(ref.watch(apiClientProvider)));
  }),
  commentRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteCommentRepository(CommentApi(ref.watch(apiClientProvider)));
  }),
  safetyRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteSafetyRepository(SafetyApi(ref.watch(apiClientProvider)));
  }),
  sharedTripRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteSharedTripRepository(trips: SharedTripApi(ref.watch(apiClientProvider)));
  }),
  checkinRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteCheckinRepository(CheckinApi(ref.watch(apiClientProvider)));
  }),
  // Chuyến để gắn bài check-in (TASK-237).
  checkinTripRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteTripManageRepository(api: TripManageApi(ref.watch(apiClientProvider)));
  }),
  // Theo dõi thêm hoặc bỏ theo dõi thì đọc lại (TASK-164).
  myFollowingCountProvider.overrideWith((ref) async {
    ref.watch(communitySessionProvider);
    ref.watch(communityInteractionsProvider.select((s) => s.followRevision));
    return switch (await ref.watch(profileRepositoryProvider).fetchMine()) {
      Ok(:final value) => value.followingCount,
      Err() => null,
    };
  }),
  communityNavigatorProvider.overrideWithValue(const AppCommunityNavigator()),
  // Chia sẻ chuyến đi RD-14 (TASK-049, community-api §2.5).
  tripShareRepositoryProvider.overrideWith(
    (ref) => RemoteTripShareRepository(api: TripShareApi(ref.watch(apiClientProvider))),
  ),
  // Mức ai xem được của các chuyến ở RD-36 (TASK-172).
  myTripSharesRepositoryProvider.overrideWith((ref) {
    ref.watch(communitySessionProvider);
    return RemoteMyTripSharesRepository(api: TripShareApi(ref.watch(apiClientProvider)));
  }),
];

/// Đã lưu (RD-36m, 36n) và lưu nơi ở RD-06 qua `travel-backend` ở mọi bản (TASK-148, community-api v0.1.3 §2.10).
/// Hết phiên thì ra bản mới, như các cổng cộng đồng.
final _savedOverride = savedRepositoryProvider.overrideWith((ref) {
  ref.watch(communitySessionProvider);
  return RemoteSavedRepository(SavedApi(ref.watch(apiClientProvider)));
});

/// Vị trí lúc dùng app ở mọi bản (TASK-160, ADR-AP-04).
final _locationOverride = locationServiceProvider.overrideWith(GeolocatorLocationService.new);

/// Chọn, làm sạch và tải ảnh ở mọi bản (TASK-151, 178, media-api v0.1.1, ADR-AP-03).
final _mediaOverrides = <Override>[
  imageSourceClientProvider.overrideWith((ref) => DeviceImageSourceClient()),
  photoLibraryProvider.overrideWith((ref) => DevicePhotoLibrary()),
  imageSanitizerProvider.overrideWithValue(const DeviceImageSanitizer()),
  mediaRepositoryProvider.overrideWith((ref) {
    final uploader = DirectUploader();
    ref.onDispose(uploader.close);
    return RemoteMediaRepository(api: MediaApi(ref.watch(apiClientProvider)), uploader: uploader);
  }),
];

/// ĐIỂM ĐỔI DUY NHẤT giữa dữ liệu giả và backend. Chỉ file này được biết `fake_*` và `remote_*`;
/// đổi một domain sang backend là sửa một dòng ở đây.
///
/// Bản dev (`main_dev.dart`) nay trùng bản thật về dữ liệu; chỉ khác điểm vào để chạy với flavor `dev`.
/// `FakeTripManageRepository`, `FakeItineraryRepository` và [fixtureLoaderProvider] còn lại cho test, không gắn vào app.
List<Override> devOverridesWith(IdentityClient identity) => [
      _tripOverride,
      _tripMembersOverride,
      _destinationOverride,
      _destinationPhotosOverride,
      _tripCreateOverride,
      _tripEditOverride,
      _destinationOrderOverride,
      _itineraryOverride,
      _dayDestinationOverride,
      _activityExtrasOverride,
      _itinerarySaveOverride,
      _customActivityOverride,
      _placeSearchOverride,
      _placeSuggestionOverride,
      _itineraryOptimizeOverride,
      _tripExpenseOverride,
      _tripMemoryOverride,
      _tripMapOverride,
      _recapOverride,
      _tripMapPhotosOverride,
      _plannerOverride,
      _planOptionsOverride,
      _profileOverride,
      _blockedPeopleOverride,
      _placeOverride,
      _placeReviewOverride,
      _placeSharedTripOverride,
      _tourOverride,
      _exploreMapOverride,
      _assistantOverride,
      _notificationSettingsOverride,
      _notificationInboxOverride,
      displayNameOverride,
      avatarOverride,
      usernameOverride,
      _travelProfileOverride,
      ..._communityOverrides,
      _savedOverride,
      _locationOverride,
      ..._mediaOverrides,
      ..._pushOverrides,
      ..._authOverrides(identity),
    ];

/// Bản thật (`main.dart`): nối `travel-backend`, không đọc fixture (master plan §2 luật 3).
/// [identity] là danh tính đăng nhập: `main.dart` / `main_dev.dart` truyền `FirebaseIdentityClient` khi Firebase
/// khởi tạo được, ngược lại dùng [UnconfiguredIdentityClient] (báo "chưa cấu hình").
List<Override> remoteOverridesWith(IdentityClient identity) => [
      _tripOverride,
      _tripMembersOverride,
      _destinationOverride,
      _destinationPhotosOverride,
      _tripCreateOverride,
      _tripEditOverride,
      _destinationOrderOverride,
      _itineraryOverride,
      _dayDestinationOverride,
      _activityExtrasOverride,
      _itinerarySaveOverride,
      _customActivityOverride,
      _placeSearchOverride,
      _placeSuggestionOverride,
      _itineraryOptimizeOverride,
      _tripExpenseOverride,
      _tripMemoryOverride,
      _tripMapOverride,
      _recapOverride,
      _tripMapPhotosOverride,
      _plannerOverride,
      _planOptionsOverride,
      _profileOverride,
      _blockedPeopleOverride,
      _placeOverride,
      _placeReviewOverride,
      _placeSharedTripOverride,
      _tourOverride,
      _exploreMapOverride,
      _assistantOverride,
      _notificationSettingsOverride,
      _notificationInboxOverride,
      displayNameOverride,
      avatarOverride,
      usernameOverride,
      _travelProfileOverride,
      ..._communityOverrides,
      _savedOverride,
      _locationOverride,
      ..._mediaOverrides,
      ..._pushOverrides,
      ..._authOverrides(identity),
    ];

/// Bản dev khi chưa gắn Firebase (test).
final List<Override> devOverrides = devOverridesWith(const UnconfiguredIdentityClient());

/// Bản thật khi chưa gắn Firebase (test và trường hợp thiếu cấu hình).
final List<Override> remoteOverrides = remoteOverridesWith(const UnconfiguredIdentityClient());
