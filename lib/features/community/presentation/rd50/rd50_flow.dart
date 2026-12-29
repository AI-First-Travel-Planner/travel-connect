import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/models/models.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/me_content.dart';
import '../../../expenses/data/expense_models.dart';
import '../../../trips/data/rd11_data.dart';
import '../../data/rd09_data.dart';
import '../../data/rd50_models.dart';
import '../rd09_post_screen.dart';
import 'rd50_camera_screen.dart';
import 'rd50_photo_view.dart';
import 'rd50_place_screen.dart';
import 'rd50_sheets.dart';
import 'rd50_write_screen.dart';

class Rd50Args {
  const Rd50Args({
    this.draft,
    this.place,
    this.tripId,
    this.openAlbum = false,
    this.startAtWrite = false,
  });

  final Rd50Draft? draft;
  final Rd50Place? place;
  final int? tripId;
  final bool openAlbum;
  final bool startAtWrite;
}

class Rd50Flow {

  static Rd50Draft startDraft(Rd50Args args, {List<Trip>? trips}) {
    final incoming = args.draft;
    if (incoming != null) return incoming;
    final place = args.place;
    int? tripId = args.tripId;
    bool auto = false;
    if (tripId == null && place != null) {
      final found = _findTripForPlace(place, trips);
      if (found != null) {
        tripId = found.id;
        auto = true;
      }
    }
    return Rd50Draft(
      place: place,
      tripId: tripId,
      tripAuto: auto,
      front: args.openAlbum ? 1 : 0,
    );
  }

  static Trip? _findTripForPlace(Rd50Place place, List<Trip>? trips) {
    final list = trips ?? _appState?.trips ?? const <Trip>[];
    for (final t in list) {
      for (final d in t.days) {
        for (final s in d.stops) {
          if (s.name == place.name) return t;
        }
      }
      if (t.destinations.any((d) => place.address.contains(d.name))) return t;
    }
    return null;
  }

  static Trip? tripOf(Rd50Draft draft, List<Trip> trips) {
    for (final t in trips) {
      if (t.id == draft.tripId) return t;
    }
    return null;
  }

  static Future<void> open(
    BuildContext context, {
    Rd50Args args = const Rd50Args(),
    List<Trip>? trips,
    VoidCallback? onPublished,
  }) {
    final list = trips ?? _appState?.trips ?? const <Trip>[];
    final draft = startDraft(args, trips: list);
    final initial = draft.signature();
    final permission = ValueNotifier<bool>(true);
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) {
          attachAppState(context);
          return _Rd50Coordinator(
            draft: draft,
            initialSignature: initial,
            permission: permission,
            args: args,
            trips: list,
            onPublished: onPublished,
          );
        },
      ),
    );
  }

  static Future<void> openFromPost(
    BuildContext context, {
    required Rd09Post post,
    required List<Trip> trips,
    VoidCallback? onChanged,
  }) {
    final draft = post.checkinDraft?.copyForEdit() ??
        Rd50Draft(
          id: post.id,
          place: Rd50Data.placeNamed(post.place),
          photos: post.shots.isNotEmpty
              ? List.of(post.shots.map((x) => x.copy()))
              : [Rd50Photo(photo: post.photo)],
          query: '',
          text: Rd50RichText([Rd50Span(post.text)], post.text),
          scores: List<int>.of(post.scoresList ?? post.scores.values),
          see: post.privacy,
          cost: post.cost == null
              ? null
              : Rd50Cost(amount: post.cost!, toExpenses: false, showInPost: true),
          dayOffset: post.when.contains('thg') ? 1 : 0,
          likes: post.likes,
          publishedAt: DateTime.now(),
          saved: Rd09Data.saved.contains(post.id),
          memoryIds: post.checkinDraft?.memoryIds ?? const [],
          expenseId: post.checkinDraft?.expenseId,
          expenseTripId: post.checkinDraft?.expenseTripId,
          tripId: post.checkinDraft?.tripId ?? tripOfDraft(post, trips)?.id,
          baseOrder: post.order,
          originRoute: 'post',
        );
    final initial = draft.signature();
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) {
          attachAppState(context);
          return _Rd50Coordinator(
            draft: draft,
            initialSignature: initial,
            permission: ValueNotifier<bool>(true),
            args: const Rd50Args(startAtWrite: true),
            trips: trips,
            editOnly: true,
            onChanged: onChanged,
          );
        },
      ),
    );
  }

  static Trip? tripOfDraft(Rd09Post post, List<Trip> trips) {
    for (final t in trips) {
      if (t.planName == post.place || t.destinations.any((d) => d.name == post.place)) return t;
    }
    return null;
  }

  static void publish({
    required BuildContext context,
    required Rd50Draft draft,
    required List<Trip> trips,
    VoidCallback? onChanged,
  }) {
    final isEdit = draft.id != null;
    final id = draft.id ?? 'ci${++_postSeq}';
    final place = draft.place!;
    final verified = Rd50Data.isVerified(draft);
    final photos = List<Rd50Photo>.of(draft.photos.map((x) => x.copy()));
    final trip = tripOf(draft, trips);
    final markScores = List<int>.of(draft.scores);
    final avg = markScores.where((s) => s > 0).isEmpty
        ? 0.0
        : markScores.where((s) => s > 0).reduce((a, b) => a + b) /
            markScores.where((s) => s > 0).length;
    final dist = Rd50Data.distanceOf(place);

    if (isEdit) {
      _detachLinks(draft);
    } else {
      draft.id = id;
      draft.originRoute = _originOf(context);
    }

    final memoryIds = <String>[];
    if (trip != null) {
      final existing = List<Rd11Memory>.of(Rd11Data.memoriesOf(trip.id));
      for (final p in photos) {
        final key = 'mem|$id|${p.signature()}';
        final found = existing.indexWhere((m) => m.title == key);
        if (found >= 0) {
          memoryIds.add(key);
        } else {
          existing.add(Rd11Memory(
            photo: p.photo,
            title: key,
            story: place.name,
          ));
          memoryIds.add(key);
        }
      }
      Rd11Data.setMemories(trip.id, existing);
      draft.memoryIds = memoryIds;
    } else {
      draft.memoryIds = const [];
    }

    if (trip != null && draft.cost != null && draft.cost!.toExpenses && draft.cost!.amount > 0) {
      Rd22Repository.syncFromStops(trip);
      final members = Rd22Repository.membersOf(trip.id);
      final expenseId = draft.expenseId ?? Rd22Repository.nextId();
      final expense = Rd22Draft(
        id: expenseId,
        amount: draft.cost!.amount,
        note: place.name,
        group: Rd50Data.categoryOfPlace(place),
        day: trip.days.isEmpty ? -1 : 0,
        placeName: place.name,
        payer: 0,
        shared: List<int>.of(members.asMap().keys),
        how: 0,
      );
      Rd22Repository.save(trip.id, expense);
      draft.expenseId = expenseId;
      draft.expenseTripId = trip.id;
    } else if (draft.expenseId != null && draft.expenseTripId != null) {
      _removeExpense(draft.expenseId!, draft.expenseTripId!);
      draft.expenseId = null;
      draft.expenseTripId = null;
    }

    final storedDraft = draft.copyForEdit();
    final post = Rd09Post(
      id: id,
      order: isEdit ? draft.baseOrder : -_postSeq.toDouble(),
      author: Rd09Data.me,
      when: Rd50Data.whenLabel(draft),
      place: place.name,
      rating: avg == 0 ? '0.0' : avg.toStringAsFixed(1),
      reviews: '1',
      km: dist == null ? 999 : dist.round(),
      address: Rd50Data.addressOf(place),
      photo: photos.first.photo,
      likes: draft.likes,
      scores: Rd09Scores(markScores),
      text: draft.text.markup(),
      cost: draft.cost != null && draft.cost!.showInPost ? draft.cost!.amount : null,
      shots: photos,
      checkinDraft: storedDraft,
      isMine: true,
      isVerified: verified,
      privacy: draft.see,
      scoresList: markScores,
    );

    final index = Rd09Data.posts.indexWhere((p) => p.id == id);
    if (index >= 0) {
      Rd09Data.posts[index] = post;
    } else {
      Rd09Data.posts.insert(0, post);
    }
    Rd09Data.hidden.remove(id);
    if (draft.see == 'me') {
      Rd09Data.saved.add(id);
    } else {
      Rd09Data.saved.remove(id);
    }
    final app = _appState;
    if (app != null) {
      final avgInt = avg.round();
      app.checkins.removeWhere((x) => x.id == id);
      app.checkins.insert(
        0,
        Checkin(
          id: id,
          place: place.name,
          at: draft.publishedAt ?? Rd50Data.dayOf(draft.dayOffset),
          city: _cityOf(place),
          photo: photos.first.photo,
          text: draft.text.plain,
          rating: avgInt.toDouble(),
          km: dist == null ? 999 : dist.round(),
        ),
      );
      app.syncCheckins(app.checkins);
    }
    onChanged?.call();

    final toast = isEdit
        ? (draft.see == 'me' ? L10n.rd50SavedPostToast : L10n.rd50SavedToast)
        : (draft.see == 'me' ? L10n.rd50SavedToast : L10n.rd50PublishedToast);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final postRoute = isEdit
        ? null
        : MaterialPageRoute<void>(
            builder: (_) => Rd09PostScreen(postId: id, onChanged: onChanged ?? () {}),
          );
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(toast)),
            TextButton(
              onPressed: () {
                messenger.hideCurrentSnackBar();
                if (postRoute != null && postRoute.isActive) navigator.removeRoute(postRoute);
                undoPublish(draft: storedDraft, onChanged: onChanged);
              },
              child: Text(L10n.rd50Undo),
            ),
          ],
        ),
      ),
    );
    navigator.pop();
    if (postRoute != null) navigator.push(postRoute);
  }

  static String? _cityOf(Rd50Place place) {
    for (final entry in Rd50Data.cityCenters.entries) {
      if (place.address.contains(entry.key) || place.name.contains(entry.key)) return entry.key;
    }
    return null;
  }

  static void undoPublish({required Rd50Draft draft, VoidCallback? onChanged}) {
    final id = draft.id;
    if (id == null) return;
    Rd09Data.posts.removeWhere((p) => p.id == id);
    Rd09Data.postLiked.remove(id);
    Rd09Data.saved.remove(id);
    Rd09Data.hidden.remove(id);
    Rd09Data.added.remove(id);
    _detachLinks(draft);
    final app = _appState;
    if (app != null) {
      app.checkins.removeWhere((x) => x.id == id);
      app.syncCheckins(app.checkins);
    }
    draft.id = null;
    draft.expenseId = null;
    draft.expenseTripId = null;
    draft.memoryIds = const [];
    onChanged?.call();
  }

  static AppState? _appState;

  static void attachAppState(BuildContext context) =>
      _appState = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;

  static void deletePost({
    required BuildContext context,
    required Rd09Post post,
    VoidCallback? onChanged,
  }) {
    final index = Rd09Data.posts.indexWhere((p) => p.id == post.id);
    Rd09Data.posts.removeWhere((p) => p.id == post.id);
    final snapshot = post.checkinDraft?.copyForEdit();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(L10n.rd50DeletedPostToast)),
            TextButton(
              onPressed: () {
                if (index >= 0 && Rd09Data.postOf(post.id) == null) {
                  Rd09Data.posts.insert(index.clamp(0, Rd09Data.posts.length), post);
                  onChanged?.call();
                }
              },
              child: Text(L10n.rd50Undo),
            ),
          ],
        ),
      ),
    );
    if (context.mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    onChanged?.call();
    assert(snapshot != null);
  }

  static void _detachLinks(Rd50Draft draft) {
    final trip = tripOf(draft, _appState?.trips ?? const <Trip>[]);
    if (trip != null && draft.memoryIds.isNotEmpty) {
      final keys = draft.memoryIds.toSet();
      Rd11Data.setMemories(
        trip.id,
        Rd11Data.memoriesOf(trip.id).where((m) => !keys.contains(m.title)).toList(),
      );
      draft.memoryIds = const [];
    }
    if (draft.expenseId != null && draft.expenseTripId != null) {
      _removeExpense(draft.expenseId!, draft.expenseTripId!);
      draft.expenseId = null;
      draft.expenseTripId = null;
    }
  }

  static void _removeExpense(String id, int tripId) {
    final list = Rd22Repository.expensesOf(tripId);
    final index = list.indexWhere((e) => e.id == id);
    if (index >= 0) list.removeAt(index);
  }

  static String _originOf(BuildContext context) {
    final route = Navigator.of(context).canPop() ? 'back' : 'feed';
    return route;
  }

  static int _postSeq = 100;
}

class _Rd50Coordinator extends StatefulWidget {
  const _Rd50Coordinator({
    required this.draft,
    required this.initialSignature,
    required this.permission,
    required this.args,
    required this.trips,
    this.editOnly = false,
    this.onPublished,
    this.onChanged,
  });

  final Rd50Draft draft;
  final String initialSignature;
  final ValueNotifier<bool> permission;
  final Rd50Args args;
  final List<Trip> trips;
  final bool editOnly;
  final VoidCallback? onPublished;
  final VoidCallback? onChanged;

  @override
  State<_Rd50Coordinator> createState() => _Rd50CoordinatorState();
}

class _Rd50CoordinatorState extends State<_Rd50Coordinator> {
  int _step = 0;

  void _setState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void _close() {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  Future<void> _openFrameSheet() async {
    final c = widget.draft;
    final shot = c.previewPhoto();
    final k = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => Rd50FrameSheet(
        shot: shot,
        placeName: c.place?.name ?? 'Tên nơi',
        date: Rd50Data.dayLabel(c.dayOffset),
        onPick: (v) => Navigator.of(context).pop(v),
      ),
    );
    if (k != null) _setState(() => c.frame = k);
  }

  Future<void> _openRollSheet() async {
    final c = widget.draft;
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => Rd50RollSheet(
        taken: c.photos.length,
        onConfirm: (v) => Navigator.of(context).pop(v),
      ),
    );
    if (picked != null && picked.isNotEmpty) {
      _setState(() {
        for (final name in picked) {
          c.photos.add(Rd50Photo(
            photo: name,
            filter: c.filter,
            frame: c.frame,
            ratio: c.ratio,
          ));
        }
      });
    }
  }

  Future<void> _deleteCurrentPhoto() async {
    final c = widget.draft;
    final index = c.current;
    if (index == null || index >= c.photos.length) return;
    final removed = c.photos.removeAt(index);
    final removedIndex = index;
    _setState(() => c.current = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(L10n.rd50DeletedPhoto)),
            TextButton(
              onPressed: () {
                _setState(() {
                  c.photos.insert(removedIndex.clamp(0, c.photos.length), removed);
                });
              },
              child: Text(L10n.rd50Undo),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPhotoEdit(int index) async {
    final c = widget.draft;
    final shot = c.photos[index];
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => Rd50PhotoScreen(
          shot: shot,
          placeName: c.place?.name ?? 'Tên nơi',
          date: Rd50Data.dayLabel(c.dayOffset),
          onChanged: () => _setState(() {}),
          onDelete: () => Navigator.of(context).pop(true),
        ),
      ),
    );
    if (deleted == true) {
      _setState(() => c.photos.removeAt(index));
      if (!mounted) return;
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }
  }

  @override
  void initState() {
    super.initState();
    _step = widget.args.startAtWrite || widget.editOnly ? 2 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.draft;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_step == 2) {
          unawaited(_confirmLeave());
        } else if (_step == 1) {
          _setState(() => _step = 0);
        } else {
          _close();
        }
      },
      child: switch (_step) {
        0 => Rd50CameraScreen(
            draft: c,
            permissionGranted: widget.permission.value,
            openAlbumOnStart: widget.args.openAlbum,
            onChanged: (fn) => _setState(fn),
            onAllow: () => _setState(() => widget.permission.value = true),
            onOpenFrame: _openFrameSheet,
            onOpenRoll: _openRollSheet,
            onDelete: _deleteCurrentPhoto,
            onClose: _close,
            onFinish: () {
              if (c.current != null) {
                _openPhotoEdit(c.current!);
                return;
              }
              _setState(() => _step = 1);
            },
          ),
        1 => Rd50PlaceScreen(
            draft: c,
            onChanged: (fn) => _setState(fn),
            onFinish: () => _setState(() => _step = 2),
          ),
        _ => Rd50WriteScreen(
            draft: c,
            initialSignature: widget.initialSignature,
            trips: widget.trips,
            onChanged: (fn) => _setState(fn),
            onPublish: (draft) => Rd50Flow.publish(
              context: context,
              draft: draft,
              trips: widget.trips,
              onChanged: widget.onChanged ?? widget.onPublished,
            ),
            onDiscard: _close,
          ),
      },
    );
  }

  Future<void> _confirmLeave() async {
    final c = widget.draft;
    if (c.signature() == widget.initialSignature) {
      _close();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          c.id == null ? L10n.rd50LeaveNewTitle : L10n.rd50LeaveEditTitle,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
        ),
        content: Text(
          L10n.rd50LeaveBody,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L10n.rd50Stay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L10n.rd50Discard),
          ),
        ],
      ),
    );
    if (leave == true) _close();
  }
}
