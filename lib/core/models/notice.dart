import 'models.dart';

enum NoticeKind { plan, clash, expense, rain, late, reminder, invite, request, message, follow, post }

class Notice {
  Notice({
    required this.id,
    required this.kind,
    required this.who,
    required this.title,
    this.detail = '',
    required this.at,
    this.unread = false,
  });

  final String id;
  final NoticeKind kind;
  final String who;
  final String title;
  final String detail;
  final DateTime at;
  bool unread;
}

class TripInvite {
  TripInvite({
    required this.id,
    required this.from,
    required this.city,
    required this.photo,
    required this.start,
    required this.end,
    required this.people,
  });

  final String id;
  final String from;
  final String city;
  final String photo;
  final DateTime start;
  final DateTime end;
  final int people;
}

class JoinRequest {
  JoinRequest({required this.id, required this.from, required this.tripTitle});

  final String id;
  final String from;
  final String tripTitle;
}

class SentRequest {
  SentRequest({required this.code, required this.owner});

  final String code;
  final String owner;
}

sealed class NoticeAction {
  const NoticeAction();
}

class NoticeAcceptInvite extends NoticeAction {
  const NoticeAcceptInvite(this.id);

  final String id;
}

class NoticeDeclineInvite extends NoticeAction {
  const NoticeDeclineInvite(this.id);

  final String id;
}

class NoticeAcceptRequest extends NoticeAction {
  const NoticeAcceptRequest(this.id);

  final String id;
}

class NoticeDeclineRequest extends NoticeAction {
  const NoticeDeclineRequest(this.id);

  final String id;
}

class NoticeOutcome {
  const NoticeOutcome(this.message, {this.undo, this.trip});

  final String message;
  final void Function()? undo;
  final Trip? trip;
}
