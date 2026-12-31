/// Nhóm bộ lọc ở RD-50 bước 1, theo thứ tự hiện.
enum PhotoFilterGroup { travel, tone, film, mono }

/// Một phép màu, nghĩa như hàm cùng tên của CSS filter.
enum ColorStep { saturate, hueRotate, brightness, contrast, sepia, grayscale }

/// Bộ lọc của ảnh check-in, theo thứ tự hiện trong nhóm. Công thức ở TASK-194 §5.
enum PhotoFilter {
  original(null, []),
  sea(PhotoFilterGroup.travel, [(ColorStep.saturate, 1.35), (ColorStep.hueRotate, -8), (ColorStep.brightness, 1.05)]),
  dalat(PhotoFilterGroup.travel, [(ColorStep.saturate, 0.8), (ColorStep.hueRotate, 10), (ColorStep.brightness, 1.08)]),
  oldTown(PhotoFilterGroup.travel, [(ColorStep.sepia, 0.3), (ColorStep.saturate, 1.45), (ColorStep.contrast, 1.05)]),
  food(PhotoFilterGroup.travel, [(ColorStep.saturate, 1.5), (ColorStep.brightness, 1.08), (ColorStep.contrast, 1.06)]),
  warm(PhotoFilterGroup.tone, [(ColorStep.sepia, 0.28), (ColorStep.saturate, 1.25)]),
  cool(PhotoFilterGroup.tone, [(ColorStep.hueRotate, 12), (ColorStep.saturate, 0.85), (ColorStep.brightness, 1.04)]),
  vivid(PhotoFilterGroup.tone, [(ColorStep.saturate, 1.7), (ColorStep.contrast, 1.06)]),
  clear(PhotoFilterGroup.tone, [(ColorStep.brightness, 1.14), (ColorStep.contrast, 0.94)]),
  oldFilm(PhotoFilterGroup.film, [(ColorStep.sepia, 0.45), (ColorStep.contrast, 0.92), (ColorStep.brightness, 1.06)]),
  faded(PhotoFilterGroup.film, [(ColorStep.saturate, 0.55), (ColorStep.contrast, 0.86), (ColorStep.brightness, 1.12)]),
  night(PhotoFilterGroup.film, [(ColorStep.contrast, 1.25), (ColorStep.brightness, 0.82), (ColorStep.saturate, 1.2)]),
  mono(PhotoFilterGroup.mono, [(ColorStep.grayscale, 1)]),
  highContrast(PhotoFilterGroup.mono, [(ColorStep.grayscale, 1), (ColorStep.contrast, 1.4)]),
  sepia(PhotoFilterGroup.mono, [(ColorStep.grayscale, 1), (ColorStep.sepia, 0.5)]);

  const PhotoFilter(this.group, this.steps);

  /// `null`: ảnh gốc, có ở mọi nhóm.
  final PhotoFilterGroup? group;

  /// Các phép màu theo thứ tự áp dụng; góc của `hueRotate` tính bằng độ.
  final List<(ColorStep, double)> steps;
}

/// Khung ảnh, theo thứ tự hiện trong tấm "Khung ảnh".
enum PhotoFrame {
  none,
  instant,
  placeCard,
  film;

  /// Có in tên nơi và ngày đi lên ảnh.
  bool get showsCaption => this == instant || this == placeCard;
}

/// Bộ lọc và khung của một ảnh.
typedef PhotoLook = ({PhotoFilter filter, PhotoFrame frame});

/// Ảnh giữ nguyên: không dựng, tải thẳng ảnh đã làm sạch (TASK-194 §6.1).
const PhotoLook originalLook = (filter: PhotoFilter.original, frame: PhotoFrame.none);

/// Chữ in trên khung. [place] là `null` khi bài chưa có nơi.
typedef PhotoCaption = ({String? place, DateTime? day});
