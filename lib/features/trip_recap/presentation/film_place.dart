// Nội dung của mỗi nơi trong phim: ảnh polaroid, ghim ảnh, thẻ nơi dạng vé (TASK-223). Chung thư viện với khung phim
// để dùng cùng cách đổi màu theo giờ.
part of 'film_frame.dart';

/// Cạnh ngắn khi giải mã: đủ nét cho polaroid ở khung video và màn mật độ cao, không giữ ảnh cỡ gốc.
const int _decodeSide = 640;

/// Nguồn điểm ảnh của một ảnh nơi; test thay bằng ảnh trong bộ nhớ.
final filmImageProvider = Provider<ImageProvider Function(RecapPhoto photo)>((_) => _networkImage);

ImageProvider _networkImage(RecapPhoto photo) {
  final landscape = photo.width >= photo.height;
  final side = photo is FilmCoverPhoto ? FilmCoverPhoto.decodeSide : _decodeSide;
  return ResizeImage(
    NetworkImage(photo.url.toString()),
    width: landscape ? null : math.min(photo.width, side),
    height: landscape ? math.min(photo.height, side) : null,
  );
}

/// Ảnh nơi đã giải mã của một lần mở màn, giữ trong bộ nhớ để khung hình nào cũng vẽ được ngay.
class FilmImages extends ChangeNotifier {
  FilmImages(this._provider, {required this.onError});

  final ImageProvider Function(RecapPhoto photo) _provider;
  final void Function(RecapPhoto photo) onError;

  /// Ảnh đã tải xong theo URL.
  final images = <Uri, ui.Image>{};
  final _infos = <ImageInfo>[];
  final _loads = <Uri, Future<bool>>{};
  bool _disposed = false;

  /// `false` khi không tải được. Mỗi URL chỉ tải một lần.
  Future<bool> load(RecapPhoto photo) => _loads[photo.url] ??= _resolve(photo);

  Future<bool> _resolve(RecapPhoto photo) {
    final done = Completer<bool>();
    final stream = _provider(photo).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (done.isCompleted || _disposed) {
          info.dispose();
        } else {
          _infos.add(info);
          images[photo.url] = info.image;
          // Ảnh có sẵn trong bộ đệm thì gọi lại ngay, có thể giữa lúc dựng widget: báo sau.
          scheduleMicrotask(() {
            if (!_disposed) notifyListeners();
          });
        }
        if (!done.isCompleted) done.complete(true);
      },
      // Phải nghe lỗi: không ai nghe thì Flutter ghi lỗi kèm URL ký ra nhật ký (ADR-E11 mục 5).
      onError: (_, _) {
        if (done.isCompleted) return;
        done.complete(false);
        if (!_disposed) onError(photo);
      },
    );
    stream.addListener(listener);
    return done.future;
  }

  /// Bản sao cho lượt dựng video, để rời màn giữa chừng không lấy mất ảnh đang vẽ. Nơi nhận phải `dispose`.
  FilmPictures snapshot(FilmPhotos photos, {FilmCoverPhoto? cover, RecapPhoto? avatar}) => FilmPictures(
    photos: photos,
    cover: cover,
    avatar: avatar,
    images: {
      for (final MapEntry(:key, :value) in images.entries)
        if (photos.videoReady?.contains(key) ?? true) key: value.clone(),
    },
  );

  @override
  void dispose() {
    _disposed = true;
    for (final info in _infos) {
      info.dispose();
    }
    images.clear();
    super.dispose();
  }
}

/// Một ảnh đã giải mã kèm thông tin ghi công.
typedef FilmShot = ({ui.Image image, RecapPhoto photo});

/// Ảnh để vẽ phim: luật chọn ở [photos], điểm ảnh ở [images].
class FilmPictures {
  const FilmPictures({this.photos = const FilmPhotos(), this.images = const {}, this.cover, this.avatar});

  /// Ảnh bìa và ảnh đại diện của người xem (TASK-224).
  final FilmCoverPhoto? cover;
  final RecapPhoto? avatar;

  /// `null` khi chưa tải xong hoặc tải lỗi: bìa dùng nền màu, không ghi công.
  ui.Image? get coverImage => images[cover?.url];

  /// `null` thì ảnh đại diện là chữ cái đầu của tên.
  ui.Image? get avatarImage => images[avatar?.url];

  final FilmPhotos photos;
  final Map<Uri, ui.Image> images;

  /// Ảnh nhỏ trên thẻ nơi.
  FilmShot? thumbnail(RecapStop stop) => _shot(photos.thumbnail(stop));

  /// Ảnh lớn đã giải mã; chưa thì ảnh nhỏ.
  FilmShot? polaroid(RecapStop stop) => _shot(photos.polaroid(stop)) ?? thumbnail(stop);

  FilmShot? _shot(RecapPhoto? photo) {
    if (photo == null) return null;
    final image = images[photo.url];
    return image == null ? null : (image: image, photo: photo);
  }

  /// Chỉ cho bản sao lấy từ [FilmImages.snapshot].
  void dispose() {
    for (final image in images.values) {
      image.dispose();
    }
  }
}

/// Ảnh đang hiện ở nơi La Cà đứng: [show] từ 0 tới 1, [elapsed] là giây kể từ lúc tới nơi.
typedef FilmSpot = ({FilmShot shot, double show, double elapsed});

/// Thẻ nơi mới trượt vào trong chừng này giây.
const double _enterSeconds = 0.35;

/// Tăng êm từ 0 tới 1 khi [x] đi từ [from] tới [to].
double _ramp(double x, double from, double to) {
  final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// `null` khi đang đi, nơi không có ảnh, hay chưa tới lúc hiện. Ảnh hiện sau khi tới một chút và ẩn trước khi đi; thời
/// lượng đứng không đổi theo ảnh (TASK-223 §6 luật 6).
FilmSpot? filmSpot(FilmTimeline timeline, FilmFrame frame, FilmPictures pictures) {
  if (frame.kind != FilmSegmentKind.stay) return null;
  final shot = pictures.polaroid(frame.stop.stop);
  if (shot == null) return null;
  final segment = timeline.segments[frame.index];
  final elapsed = frame.time - segment.start;
  final show = math.min(
    _ramp(elapsed, 0.25, 0.75),
    1 - _ramp(elapsed, segment.duration - 0.45, segment.duration - 0.1),
  );
  return show <= 0 ? null : (shot: shot, show: show, elapsed: elapsed);
}

/// Thẻ nơi trượt vào khi sang nơi mới: 0 còn ở ngoài, 1 đã vào chỗ.
double filmCardEnter(FilmTimeline timeline, FilmFrame frame) {
  // Nơi đầu tiên sau bìa và nơi đầu ngày mới.
  final previous = frame.index > 0 ? timeline.segments[frame.index - 1].kind : null;
  final newDay =
      frame.kind == FilmSegmentKind.stay &&
      (previous == FilmSegmentKind.dayChange || previous == FilmSegmentKind.cover);
  if (frame.kind != FilmSegmentKind.move && !newDay) return 1;
  return _ramp(frame.time - timeline.segments[frame.index].start, 0, _enterSeconds);
}

/// Quãng thẻ trượt từ bên phải vào.
const double _enterShift = 70;

const double _spotPinSize = 52;
const double _spotPinRing = 3;

/// Ghim tròn có ảnh ở chỗ La Cà đứng; La Cà né sang bên.
const double _stepAside = 30;

class FilmPin extends StatelessWidget {
  const FilmPin({super.key, required this.spot});

  final FilmSpot spot;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: spot.show,
    child: Transform.scale(
      scale: 0.3 + 0.7 * spot.show,
      child: Container(
        width: _spotPinSize,
        height: _spotPinSize,
        padding: const EdgeInsets.all(_spotPinRing),
        decoration: BoxDecoration(color: AppOverlay.photoWhite, shape: BoxShape.circle, boxShadow: _shadow),
        child: ClipOval(child: RawImage(image: spot.shot.image, fit: BoxFit.cover)),
      ),
    ),
  );
}

// Số đo polaroid theo bản xem thử, ở cỡ đầy đủ.
const double _polaroidWidth = 196;
const double _polaroidBorder = 9;
const double _polaroidPhoto = 216;
const double _polaroidCaption = 30;

/// Dòng ghi công không thấp hơn mức này khi polaroid thu nhỏ, để còn đọc được.
const double _minCaption = 18;

/// Băng dính nhô lên trên mép giấy.
const double _tapeOverhang = 10;

/// Nhỏ hơn mức này thì ảnh không còn xem được: bỏ.
const double _minPolaroidScale = 0.25;

/// Khung vuông thu polaroid còn 60%.
const double _smallPolaroid = 0.6;

/// Mép dưới polaroid cách chỗ La Cà đứng chừng này ở khung dọc, như bản xem thử.
const double _footGap = 37;

double _captionHeight(double scale) => math.max(_polaroidCaption * scale, _minCaption);

double _polaroidHeight(double scale) => (_polaroidBorder + _polaroidPhoto) * scale + _captionHeight(scale);

/// Tỉ lệ lớn nhất để polaroid cao không quá [height].
double _polaroidScale(double height) {
  final full = height / (_polaroidBorder + _polaroidPhoto + _polaroidCaption);
  return _polaroidCaption * full >= _minCaption
      ? full
      : (height - _minCaption) / (_polaroidBorder + _polaroidPhoto);
}

/// Ảnh của nơi như một tấm polaroid: ghi công ở mép dưới, dấu "Ngày {n}" ở góc. Ảnh in không đổi màu theo giờ.
class FilmPolaroid extends StatelessWidget {
  const FilmPolaroid({
    super.key,
    required this.spot,
    required this.dayNumber,
    required this.scale,
    this.still = false,
  });

  final FilmSpot spot;
  final int dayNumber;
  final double scale;

  /// Máy bật giảm chuyển động: chỉ hiện, ẩn dần.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final light = AppColorPalette.light;
    final day = light.mapDay[(dayNumber - 1) % light.mapDay.length];
    final wobble = still ? 0.0 : math.sin(spot.elapsed * 1.1) * 0.7;
    final card = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: _polaroidWidth * scale,
          padding: EdgeInsets.fromLTRB(_polaroidBorder * scale, _polaroidBorder * scale, _polaroidBorder * scale, 0),
          decoration: BoxDecoration(
            color: AppOverlay.paper,
            borderRadius: BorderRadius.circular(AppRadius.sm / 2),
            boxShadow: [
              BoxShadow(
                color: AppOverlay.photoInk.withValues(alpha: 0.4),
                offset: const Offset(0, 14),
                blurRadius: 34,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: _polaroidPhoto * scale,
                child: RawImage(image: spot.shot.image, fit: BoxFit.cover),
              ),
              SizedBox(
                width: double.infinity,
                height: _captionHeight(scale),
                child: Align(
                  alignment: Alignment.centerLeft,
                  // Thu chữ cho vừa bề ngang: ghi công không được cắt bớt.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l.recapPhotoCredit(spot.shot.photo.credit),
                      style: AppTypography.micro.copyWith(color: light.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 66 * scale,
          top: -_tapeOverhang * scale,
          child: Transform.rotate(
            angle: -4 * math.pi / 180,
            child: SizedBox(
              width: 64 * scale,
              height: 21 * scale,
              child: ColoredBox(color: AppColors.ai.withValues(alpha: 0.8)),
            ),
          ),
        ),
        Positioned(
          right: -20 * scale,
          bottom: -14 * scale,
          child: Transform.rotate(
            angle: 12 * math.pi / 180,
            child: Container(
              width: 50 * scale,
              height: 50 * scale,
              padding: EdgeInsets.all(5 * scale),
              decoration: BoxDecoration(
                color: AppOverlay.paper,
                shape: BoxShape.circle,
                border: Border.all(color: day, width: 2),
              ),
              child: FittedBox(
                child: Text(
                  l.recapDay(dayNumber),
                  style: AppTypography.micro.copyWith(color: day, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: _polaroidWidth * scale,
        height: _polaroidHeight(scale),
        child: Opacity(
          opacity: spot.show,
          child: Transform.translate(
            offset: Offset(0, still ? 0 : (1 - spot.show) * 26),
            child: Transform.rotate(
              angle: (-3 + wobble) * math.pi / 180,
              child: Transform.scale(scale: still ? 1 : 0.9 + 0.1 * spot.show, child: card),
            ),
          ),
        ),
      ),
    );
  }
}

/// Polaroid ở khoảng trống giữa hàng trên và thẻ nơi, thu cho vừa khoảng đó nên không che đồng hồ, logo, thẻ.
class _PolaroidRoom extends StatelessWidget {
  const _PolaroidRoom({
    required this.spot,
    required this.dayNumber,
    required this.top,
    required this.maxScale,
    required this.still,
    this.foot,
  });

  final FilmSpot spot;
  final int dayNumber;

  /// Mép trên được phép, tính trong khoảng trống này.
  final double top;

  /// Chỗ La Cà đứng, tính trong khoảng trống này; `null` thì polaroid nằm sát trên thẻ.
  final double? foot;
  final double maxScale;
  final bool still;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var bottom = box.maxHeight - AppSpace.s2;
      if (foot case final foot?) bottom = math.min(bottom, foot - _footGap);
      final scale = [
        maxScale,
        _polaroidScale(bottom - top - _tapeOverhang),
        (box.maxWidth - AppSpace.s5 * 2) / _polaroidWidth,
      ].reduce(math.min);
      if (scale < _minPolaroidScale) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: bottom - _polaroidHeight(scale)),
          child: FilmPolaroid(spot: spot, dayNumber: dayNumber, scale: scale, still: still),
        ),
      );
    },
  );
}

/// Bán kính hai khuyết của đường xé.
const double _notch = 7;

/// Thẻ nơi dạng vé: hàng nhãn, rồi ảnh nhỏ, đường xé, tên và địa chỉ.
class FilmPlaceCard extends StatelessWidget {
  const FilmPlaceCard({super.key, required this.frame, required this.compact, this.photo});

  final FilmFrame frame;

  /// Khung video vuông: thu gọn, mỗi phần một hàng để không che La Cà.
  final bool compact;
  final FilmShot? photo;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stop = frame.stop.stop;
    final darkness = frame.darkness;
    final light = AppColorPalette.light;
    final moving = frame.kind == FilmSegmentKind.move;
    final leg = moving ? frame.move : _arrivingLeg(frame.stop);
    // Nhãn giữ màu đặc ở mọi giờ: chữ trắng đọc được trên cả nền sáng lẫn tối.
    final chips = [
      _chip(AppIcons.calendar, l.recapDay(frame.dayNumber), light.textPrimary),
      // Đã đến mà chặng không có phương tiện lẫn quãng đường (chuyến được chia sẻ) thì không có gì để ghi.
      if (leg != null && (moving || leg.mode != null || leg.meters != null))
        _chip(_modeIcon(leg.mode), _moveText(l.recapMoving, leg), light.primary),
      if (moving)
        _chip(AppIcons.navigationArrow, l.recapHeading, light.warning)
      else
        _chip(AppIcons.checkCircleFill, l.recapArrived, light.success),
    ];
    final stub = compact ? 56.0 : 86.0;
    final thumb = compact ? 40.0 : 62.0;
    final lines = compact ? 1 : 2;
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compact)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, spacing: AppSpace.s2, children: chips),
            )
          else
            Wrap(spacing: AppSpace.s2, runSpacing: AppSpace.s2, children: chips),
          SizedBox(height: compact ? 6 : AppSpace.s2),
          PhysicalShape(
            clipper: _TicketClipper(stub),
            color: _mix(darkness, (p) => p.surface),
            elevation: AppElevation.sheet,
            shadowColor: AppOverlay.photoInk,
            child: CustomPaint(
              foregroundPainter: _TearPainter(stub, _accent(darkness, (p) => p.textMuted)),
              child: Row(
                children: [
                  SizedBox(
                    width: stub,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                      child: Center(
                        child: Container(
                          width: thumb,
                          height: thumb,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: _mix(darkness, (p) => p.surfaceVariant),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: switch (photo) {
                            final photo? => RawImage(image: photo.image, fit: BoxFit.cover),
                            null => Icon(AppIcons.mapPin, color: _accent(darkness, (p) => p.textMuted)),
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpace.s3,
                        vertical: compact ? AppSpace.s2 : AppSpace.s3,
                      ),
                      // Vùng báo riêng: trình đọc màn hình đọc tên, địa chỉ một lần mỗi nơi, không đọc lại khi nhãn đổi.
                      child: Semantics(
                        container: true,
                        liveRegion: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stop.name,
                              maxLines: lines,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMd.copyWith(color: _ink(darkness).textPrimary),
                            ),
                            Text(
                              stop.address ?? l.placeDetailAddressUnknown,
                              maxLines: lines,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: _accent(darkness, (p) => p.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _chip(IconData icon, String text, Color background) => _Pill(
    color: background,
    children: [
      Icon(icon, size: 16, color: AppColorPalette.light.onPrimary),
      const SizedBox(width: 6),
      // Hàng nhãn thu gọn được cả hàng bằng `FittedBox` nên không cần co từng chữ.
      compact ? _chipText(text) : Flexible(child: _chipText(text)),
    ],
  );

  Widget _chipText(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.caption.copyWith(color: AppColorPalette.light.onPrimary, fontWeight: FontWeight.w600),
  );
}

/// Chặng vừa đưa La Cà tới nơi đang đứng; nơi đầu ngày không có.
RecapMove? _arrivingLeg(FilmStop at) {
  final index = at.day.stops.indexOf(at.stop);
  return index > 0 ? at.day.moves[index - 1] : null;
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper(this.tear);

  final double tear;

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadius.md))),
    Path()
      ..addOval(Rect.fromCircle(center: Offset(tear, 0), radius: _notch))
      ..addOval(Rect.fromCircle(center: Offset(tear, size.height), radius: _notch)),
  );

  @override
  bool shouldReclip(_TicketClipper old) => old.tear != tear;
}

/// Đường xé đứt nét giữa hai khuyết.
class _TearPainter extends CustomPainter {
  const _TearPainter(this.x, this.color);

  final double x;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    for (var y = _notch + 2; y < size.height - _notch; y += 7) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 4, size.height - _notch)), paint);
    }
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.x != x || old.color != color;
}

/// "Đi bộ · 0.6 km"; thiếu phương tiện thì [unknown], thiếu quãng đường thì chỉ có tên.
String _moveText(String unknown, RecapMove move) => [
  _modeLabel(move.mode) ?? unknown,
  if (move.meters case final meters?) km(meters),
].join(' · ');

String? _modeLabel(StopTravel? mode) => switch (mode) {
  StopTravel.walking => L10n.transportWalking,
  StopTravel.motorbike => L10n.transportMotorbike,
  StopTravel.taxi => L10n.transportTaxi,
  StopTravel.car => L10n.transportCar,
  StopTravel.coach => L10n.transportCoach,
  StopTravel.train => L10n.transportTrain,
  StopTravel.ferry => L10n.transportFerry,
  StopTravel.plane => L10n.transportPlane,
  null => null,
};
