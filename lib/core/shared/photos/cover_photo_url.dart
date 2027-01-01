/// Địa chỉ ảnh bìa của một nơi, đọc từ `Place.coverPhoto` (`place-api.md` §3.7) cho thẻ và danh sách. Cùng luật với
/// RD-06 (TASK-138 §6.1): `https` có tên máy chủ, có tác giả để ghi công, có kích thước. Trượt một luật thì `null`.
///
/// Nhận `Object?`: khai `Map` thì mã sinh ép kiểu trước khi vào đây, một ảnh sai hình dạng làm hỏng cả câu trả lời.
/// Kết quả là URL ký: không lưu xuống máy, không ghi nhật ký (ADR-E11 mục 5).
Uri? coverPhotoUrl(Object? json) {
  if (json case {
    'url': final String url,
    'author': final String author,
    'width': final int width,
    'height': final int height,
  } when author.trim().isNotEmpty && width > 0 && height > 0) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.isScheme('https') && uri.host.isNotEmpty) return uri;
  }
  return null;
}
