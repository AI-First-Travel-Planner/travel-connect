import '../../../core/utils/format.dart';
import 'rd06_data.dart';

class Rd42LinkPlace {
  const Rd42LinkPlace(this.name, {this.address, this.kind});

  final String name;
  final String? address;
  final int? kind;
}

enum Rd42LinkStatus { none, running, bad, sent, has, ok, pin }

class Rd42Draft {
  Rd42Draft({
    this.id = '',
    this.link = '',
    this.status = Rd42LinkStatus.none,
    this.place,
    this.name = '',
    this.kind,
    String? text,
    List<int>? scores,
    List<String>? photos,
  })  : text = text ?? '',
        scores = scores ?? [0, 0, 0, 0],
        photos = photos ?? [];

  (double, double, double)? pin;
  String id;
  String link;
  Rd42LinkStatus status;
  Rd42LinkPlace? place;
  String name;
  int? kind;
  String text;
  List<int> scores;
  List<String> photos;

  bool get editing => id.isNotEmpty;

  Rd42Draft copy() => Rd42Draft(
        id: id,
        link: link,
        status: status,
        place: place,
        name: name,
        kind: kind,
        text: text,
        scores: List.of(scores),
        photos: List.of(photos),
      )..pin = pin;
}

class Rd42Entry {
  Rd42Entry({
    required this.id,
    required this.name,
    this.address,
    this.kind,
    this.link = '',
    this.how = '',
    this.text = '',
    List<int>? scores,
    List<String>? photos,
    required this.status,
    required this.at,
    this.why,
    this.what,
    this.bad = false,
  })  : scores = scores ?? [0, 0, 0, 0],
        photos = photos ?? [];

  (double, double, double)? pin;
  final String id;
  String name;
  String? address;
  int? kind;
  String link;
  String how;
  String text;
  List<int> scores;
  List<String> photos;
  String status;
  String at;
  String? why;
  String? what;
  bool bad;
}

abstract final class Rd42Data {
  static const sampleLink = 'https://maps.app.goo.gl/OcBaBay';

  static const linkPlaces = <String, Rd42LinkPlace>{
    'OcBaBay': Rd42LinkPlace('Ốc Bà Bảy', address: '45 Nguyễn Văn Thoại, Sơn Trà, Đà Nẵng', kind: 0),
    'CauRong': Rd42LinkPlace('Cầu Rồng'),
  };

  static Rd42LinkPlace? read42(String raw) {
    final match = RegExp(
      r'^(?:https?:\/\/)?(?:maps\.app\.goo\.gl|goo\.gl\/maps|(?:www\.|maps\.)?google\.[a-z.]+\/maps)\/(\S+)$',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (match == null) return null;
    final rest = match.group(1)!;
    var name = '';
    final placeMatch = RegExp(r'^place\/([^\/@?]+)').firstMatch(rest);
    if (placeMatch != null) {
      try {
        name = Uri.decodeComponent(placeMatch.group(1)!.replaceAll('+', ' '));
      } on Object catch (_) {
        name = '';
      }
    }
    final key = rest.split(RegExp(r'[\/?]')).first;
    return linkPlaces[key] ?? Rd42LinkPlace(name);
  }

  static bool ok42(Rd42Draft draft) =>
      (draft.status == Rd42LinkStatus.ok || draft.status == Rd42LinkStatus.pin) &&
      draft.name.trim().isNotEmpty;

  static String? existingPlace(String name) {
    final target = bare(name);
    for (final key in Rd06Data.geo.keys) {
      if (bare(key) == target) return key;
    }
    return null;
  }

  static ({Rd42LinkStatus status, Rd42LinkPlace? place}) check42(Rd42Draft draft) {
    final place = read42(draft.link);
    if (place == null) return (status: Rd42LinkStatus.bad, place: null);
    if (place.name.isNotEmpty) {
      final existing = existingPlace(place.name);
      if (existing != null) {
        return (
          status: Rd42LinkStatus.has,
          place: Rd42LinkPlace(
            existing,
            address: Rd06Data.addressOf(existing),
            kind: Rd06Data.kindOf(existing),
          ),
        );
      }
      final sent = Rd42Store.newEntries.any(
        (x) => x.id != draft.id && x.status == 'wait' && bare(x.name) == bare(place.name),
      );
      if (sent) return (status: Rd42LinkStatus.sent, place: place);
    }
    return (status: Rd42LinkStatus.ok, place: place);
  }

  static List<int> visibleMarks(int? kind) => [
        for (var k = 0; k < 4; k++)
          if (k != 0 || kind == null || kind == 0) k,
      ];
}

abstract final class Rd42Store {
  static Rd42Draft draft = Rd42Draft();
  static int tab = 0;
  static int _counter = 0;

  static final List<Rd42Entry> newEntries = [];
  static final List<Rd42Entry> fixes = [];

  static String nextId(String prefix) => '$prefix${++_counter}';

  static Rd42Entry? byId(String id) {
    for (final entry in [...newEntries, ...fixes]) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  static Rd42Draft draftFromEntry(Rd42Entry entry) => Rd42Draft(
        id: entry.id,
        link: entry.link,
        status: entry.how == 'pin' ? Rd42LinkStatus.pin : Rd42LinkStatus.ok,
        place: Rd42LinkPlace(entry.name, address: entry.address, kind: entry.kind),
        name: entry.name,
        kind: entry.kind,
        text: entry.text,
        scores: List.of(entry.scores),
        photos: List.of(entry.photos),
      )..pin = entry.pin;

  static Rd42Entry addFix({
    required String name,
    required String what,
    String txt = '',
    bool bad = false,
  }) {
    final entry = Rd42Entry(
      id: nextId('f'),
      name: name,
      what: what,
      text: txt,
      bad: bad,
      status: 'wait',
      at: 'Vừa xong',
    );
    fixes.insert(0, entry);
    return entry;
  }

  static Rd42Entry addEntry(Rd42Draft draft) {
    final entry = Rd42Entry(
      id: nextId('g'),
      name: draft.name.trim(),
      address: draft.place?.address,
      kind: draft.kind,
      link: draft.link,
      how: draft.status.name,
      text: draft.text,
      scores: List.of(draft.scores),
      photos: List.of(draft.photos),
      status: 'wait',
      at: 'Vừa xong',
    );
    entry.pin = draft.pin;
    newEntries.insert(0, entry);
    return entry;
  }

  static void applyEdit(Rd42Draft draft) {
    for (final entry in newEntries) {
      if (entry.id != draft.id) continue;
      entry.name = draft.name.trim();
      entry.address = draft.place?.address;
      entry.kind = draft.kind;
      entry.pin = draft.pin;
      entry.link = draft.link;
      entry.how = draft.status.name;
      entry.text = draft.text;
      entry.scores = List.of(draft.scores);
      entry.photos = List.of(draft.photos);
    }
  }

  static List<Rd42Entry> entriesOf(int index) => index == 0 ? newEntries : fixes;
}
