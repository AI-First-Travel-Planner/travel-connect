/// Trạng thái mô phỏng cho nhóm "Dùng khi mất mạng" của Cài đặt (RD-39 f-i, k).
/// Chưa có cơ chế offline thật: dữ liệu ở đây chỉ để các màn hiện đúng trạng thái
/// của prototype, giữ trong phiên chạy cùng [LaunchStore].
library;

enum SyncStatus { sending, done, conflict }

class SyncChange {
  SyncChange({required this.tripId, required this.status});

  final int tripId;
  SyncStatus status;

  SyncChange copy() => SyncChange(tripId: tripId, status: status);
}

class OfflineState {
  OfflineState({
    this.on = false,
    Map<int, DateTime>? downloaded,
    List<int>? pending,
    List<SyncChange>? queue,
    this.loading,
    this.clashWho = 'Minh Anh',
  })  : downloaded = Map.of(downloaded ?? const {}),
        pending = List.of(pending ?? const []),
        queue = List.of(queue ?? const []);

  /// Đang tắt mạng (chỉ mô phỏng).
  bool on;

  /// Chuyến đã tải về máy và lúc tải.
  final Map<int, DateTime> downloaded;

  /// Chuyến đã sửa khi mất mạng, chờ gửi.
  final List<int> pending;

  /// Kết quả gửi sau khi có mạng lại.
  final List<SyncChange> queue;

  /// Chuyến đang tải.
  int? loading;

  /// Người được mô phỏng là cùng sửa khi có xung đột.
  final String clashWho;

  bool isDownloaded(int id) => downloaded.containsKey(id);

  OfflineState copy() => OfflineState(
        on: on,
        downloaded: downloaded,
        pending: pending,
        queue: queue.map((c) => c.copy()).toList(),
        loading: loading,
        clashWho: clashWho,
      );

  void copyFrom(OfflineState other) {
    on = other.on;
    downloaded
      ..clear()
      ..addAll(other.downloaded);
    pending
      ..clear()
      ..addAll(other.pending);
    queue
      ..clear()
      ..addAll(other.queue.map((c) => c.copy()));
    loading = other.loading;
  }

  void goOffline() {
    on = true;
    queue.clear();
  }

  void goOnline() {
    on = false;
    final edited = List.of(pending);
    pending.clear();
    queue
      ..clear()
      ..addAll([
        for (var i = 0; i < edited.length; i++)
          SyncChange(
            tripId: edited[i],
            status: i == 0 && edited.length > 1 ? SyncStatus.conflict : SyncStatus.done,
          ),
      ]);
  }

  void markEdited(int tripId) {
    if (pending.contains(tripId)) return;
    pending.add(tripId);
  }

  void startDownload(int tripId) => loading = tripId;

  void finishDownload(int tripId, DateTime at) {
    if (loading != tripId) return;
    loading = null;
    downloaded[tripId] = at;
  }

  bool removeDownload(int tripId) {
    if (pending.contains(tripId)) return false;
    downloaded.remove(tripId);
    return true;
  }

  void keepOwnVersion(SyncChange change) => change.status = SyncStatus.done;
}
