enum NoticeKind { plan, clash, expense, rain, late, reminder, message, follow, post }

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
