// Dùng chung cho test RD-03: đồng hồ cố định, bản mẫu cho đặt lỗi và giữ lời gọi, khung dựng màn.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';
import 'package:travel_connect/features/chat/domain/trip_assistant.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/state/chat_list_controller.dart';
import 'package:travel_connect/features/chat/state/chat_thread_controller.dart';
import 'package:travel_connect/features/chat/state/trip_assistant_controller.dart';

import '../../support/fake_community_navigator.dart';
import 'chat_thread_harness.dart' show FakeThreadRepository, ManualTimers;
import 'sample_chat_repository.dart';

/// 27/12/2026 09:00 giờ máy (phiếu §10).
final chatNow = DateTime(2026, 12, 27, 9);

bool nobody(String _) => false;

/// Bản mẫu ghi lại lời gọi, cho đặt lỗi và giữ lời gọi.
class ChatRepo extends SampleChatRepository {
  ChatRepo({super.isBlocked = nobody, super.isFollowing = nobody, super.blockedMeIds, super.conversations, this.people})
      : super(latency: Duration.zero, now: () => chatNow);

  /// Thay cho người quen của bản mẫu, chia trang 50 như máy chủ.
  final List<AuthorRef>? people;

  final lists = <(ConversationKind?, int)>[];
  final peopleOffsets = <int>[];

  /// Thay cho kết quả tìm của bản mẫu.
  ChatSearchResult? found;
  final searches = <String>[];
  final opened = <String>[];
  Failure? fail;
  Failure? failNextPage;
  Failure? failOpen;
  Failure? failMorePeople;
  Completer<void>? holdList;
  Completer<void>? holdOpen;
  Completer<void>? holdMorePeople;
  final holdSearch = <String, Completer<void>>{};

  @override
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  }) async {
    lists.add((kind, offset));
    await holdList?.future;
    if (fail case final f?) return Err(f);
    if (failNextPage case final f? when offset > 0) return Err(f);
    return super.listConversations(kind: kind, limit: limit, offset: offset);
  }

  @override
  Future<Result<ChatSearchResult>> search(String q) async {
    searches.add(q);
    await holdSearch[q]?.future;
    if (fail case final f?) return Err(f);
    if (found case final f?) return Ok(f);
    return super.search(q);
  }

  @override
  Future<Result<Conversation>> openDirect(String accountId) async {
    opened.add(accountId);
    await holdOpen?.future;
    if (failOpen case final f?) return Err(f);
    return super.openDirect(accountId);
  }

  @override
  Future<Result<CommunityPage<AuthorRef>>> contacts({int offset = 0}) async {
    peopleOffsets.add(offset);
    if (offset > 0) await holdMorePeople?.future;
    if (fail case final f?) return Err(f);
    if (failMorePeople case final f? when offset > 0) return Err(f);
    if (people case final p?) return Ok(CommunityPage(items: p.skip(offset).take(50).toList(), total: p.length));
    return super.contacts(offset: offset);
  }
}

/// Cuộc nhắn riêng thứ [i], cuộc số nhỏ mới hơn.
Conversation conversation(int i, {int unread = 0, DateTime? at, bool empty = false, String? mine}) => Conversation(
      id: 'c-$i',
      kind: ConversationKind.direct,
      title: 'Người $i',
      participants: [AuthorRef(accountId: 'u-$i', displayName: 'Người $i', username: 'nguoi$i')],
      memberCount: 2,
      lastMessage: empty
          ? null
          : LastMessage(
              preview: mine ?? 'Tin $i',
              isMine: mine != null,
              senderName: mine == null ? 'Người $i' : 'Bạn',
              createdAt: (at ?? chatNow.subtract(Duration(minutes: i))).toUtc(),
            ),
      unreadCount: unread,
    );

/// Các cuộc La Cà theo chuyến (TASK-209): ghi lại lời gọi, cho đặt lỗi và giữ lời gọi. Mặc định không có chuyến nào.
class TripRepo implements TripAssistantRepository {
  TripRepo([List<TripAssistant>? trips]) : trips = trips ?? [];

  /// Đổi được giữa hai lần tải.
  List<TripAssistant> trips;

  /// Thay cho số dòng thật, để giả trang có dòng trùng.
  int? total;
  final calls = <({int limit, int offset})>[];
  Failure? fail;
  Failure? failNextPage;
  Completer<void>? hold;

  @override
  Future<Result<TripAssistantPage>> listTrips({int limit = tripAssistantPageSize, int offset = 0}) async {
    calls.add((limit: limit, offset: offset));
    final rows = trips;
    await hold?.future;
    if (fail case final f?) return Err(f);
    if (failNextPage case final f? when offset > 0) return Err(f);
    return Ok(TripAssistantPage(items: rows.skip(offset).take(limit).toList(), total: total ?? rows.length));
  }
}

/// Chuyến thứ [i], chuyến số nhỏ có tin mới hơn.
TripAssistant tripAssistant(
  int i, {
  List<String> places = const ['Huế'],
  DateTime? start,
  bool noDate = false,
  bool mine = false,
  TripAssistantReply state = TripAssistantReply.answered,
  String? text = 'Mình đã xem lịch',
  DateTime? at,
}) => TripAssistant(
  tripId: 't-$i',
  destinationNames: places,
  startDate: noDate ? null : start ?? DateTime(2027, 1, 12),
  last: TripAssistantMessage(isMine: mine, state: state, text: text),
  lastAt: (at ?? chatNow.subtract(Duration(minutes: i))).toUtc(),
);

/// Bản mẫu đọc chặn, theo dõi từ [communityInteractionsProvider] như `sample_overrides.dart`.
ChatRepo liveRepo(Ref ref, {List<Conversation>? conversations}) => ChatRepo(
      isBlocked: (id) => ref.read(communityInteractionsProvider).isBlocked(id),
      isFollowing: (id) => ref.read(communityInteractionsProvider).isFollowing(id, fallback: false),
      conversations: conversations,
    );

typedef ChatPump = ({ProviderContainer container, FakeCommunityNavigator navigator});

Future<ChatPump> pumpChat(
  WidgetTester tester, {
  ChatRepo? repo,
  FakeThreadRepository? threads,
  TripRepo? trips,
  double width = 390,
  double height = 844,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Bảng màu là bảng tĩnh, ngoài app thật thì phải tự đổi.
  AppColors.apply(brightness);
  addTearDown(() => AppColors.apply(Brightness.light));
  final navigator = FakeCommunityNavigator();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), navigator),
        chatRepositoryProvider.overrideWith((ref) => repo ?? liveRepo(ref)),
        tripAssistantRepositoryProvider.overrideWithValue(trips ?? TripRepo()),
        chatClockProvider.overrideWithValue(() => chatNow),
        chatThreadRepositoryProvider.overrideWithValue(threads ?? FakeThreadRepository()),
        chatPollTimerProvider.overrideWithValue(ManualTimers().create),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChatListScreen())),
            child: const Text('Trang gốc'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Trang gốc'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }
  return (container: ProviderScope.containerOf(tester.element(find.byType(ChatListScreen))), navigator: navigator);
}
