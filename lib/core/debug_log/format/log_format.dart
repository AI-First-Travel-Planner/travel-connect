import 'dart:convert';

import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

/// Định dạng thuần (không IO) — cURL, file export Markdown, mốc giờ. Tách
/// riêng để test không cần máy/cảm biến.
///
/// Tệp là Markdown trong đuôi `.txt`: mỗi mục một khối `<details>`, dán vào GitHub thì gập mở được, đọc thô vẫn
/// ra chữ. Nội dung đã che từ lúc lưu vào bộ nhớ.
abstract final class LogFormat {
  /// `applogs_yyyyMMdd_HHmmss.txt`.
  static String exportFileName(DateTime t) =>
      'applogs_${t.year}${_pad2(t.month)}${_pad2(t.day)}_'
      '${_pad2(t.hour)}${_pad2(t.minute)}${_pad2(t.second)}.txt';

  /// `HH:mm:ss.SSS`.
  static String time(DateTime t) =>
      '${_pad2(t.hour)}:${_pad2(t.minute)}:${_pad2(t.second)}'
      '.${_pad3(t.millisecond)}';

  /// `yyyy-MM-dd HH:mm:ss.SSS`.
  static String timestamp(DateTime t) =>
      '${t.year}-${_pad2(t.month)}-${_pad2(t.day)} ${time(t)}';

  /// Dòng tóm tắt của entry — dùng cho `<summary>` và tiêu đề khi copy.
  ///
  /// `#1 · 10:22:31.120 · INFO · GET 200 · 142 ms · /v1/x?lang=vi`
  static String summary(DebugLogEntry e) {
    final head =
        '#${e.id} · ${time(e.timestamp)} · ${e.level.name.toUpperCase()}';
    final n = e.network;
    if (n == null) {
      final kind = e.category == DebugLogCategory.error
          ? (e.errorType ?? 'error')
          : 'console';
      final tag = e.tag == null ? '' : ' · ${e.tag}';
      return '$head · $kind$tag · ${_firstLine(e.title)}';
    }
    final status = n.isPending
        ? 'pending'
        : (n.statusCode?.toString() ?? n.errorType ?? '-');
    final duration = n.durationMs == null ? '' : ' · ${n.durationMs} ms';
    return '$head · ${n.method} $status$duration · ${pathOf(n.url)}';
  }

  /// Path + query của URL (host lặp ở mọi dòng, bỏ cho gọn).
  static String pathOf(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  }

  /// Lệnh cURL chạy lại được. Header đã che giữ `***` — phải tự thay token.
  static String curl(NetworkDetail n) {
    final parts = <String>['curl -X ${n.method} ${_quote(n.url)}'];
    for (final MapEntry(:key, :value) in n.requestHeaders.entries) {
      if (key.toLowerCase() == 'content-length') continue;
      parts.add('  -H ${_quote('$key: $value')}');
    }
    final body = n.requestBody;
    if (body != null) {
      parts.add('  --data-raw ${_quote(_compactJson(body))}');
    }
    return parts.join(' \\\n');
  }

  /// Một entry dạng Markdown. [collapsible] bọc `<details>` (file export);
  /// `false` ⇒ tiêu đề `###` (nút copy — dán vào chat không lẫn thẻ HTML).
  static String entryMarkdown(DebugLogEntry e, {bool collapsible = false}) {
    final b = StringBuffer();
    if (collapsible) {
      b
        ..writeln('<details>')
        ..writeln('<summary>${_escapeHtml(summary(e))}</summary>');
    } else {
      b.writeln('### ${summary(e)}');
    }
    final n = e.network;
    if (n != null) {
      _networkMarkdown(b, n);
    } else {
      _plainMarkdown(b, e);
    }
    if (collapsible) {
      b
        ..writeln()
        ..writeln('</details>');
    }
    return b.toString().trimRight();
  }

  /// Toàn văn file export: bảng thông tin máy + mỗi entry một `<details>`,
  /// cũ nhất trước (đọc như log thường).
  static String exportMarkdown({
    required List<DebugLogEntry> entries,
    required Map<String, String> header,
    required DateTime exportedAt,
  }) {
    final b = StringBuffer()
      ..writeln('# Travel Connect — debug log')
      ..writeln()
      ..writeln('| | |')
      ..writeln('|---|---|');
    final rows = <String, String>{
      ...header,
      'Exported': timestamp(exportedAt),
      'Entries': '${entries.length} (oldest first)',
    };
    for (final MapEntry(:key, :value) in rows.entries) {
      b.writeln('| ${_escapeCell(key)} | ${_escapeCell(value)} |');
    }
    final chronological = [...entries]..sort((a, c) => a.id.compareTo(c.id));
    for (final e in chronological) {
      b
        ..writeln()
        ..writeln(entryMarkdown(e, collapsible: true));
    }
    return b.toString();
  }

  /// Header dạng `Key: value`, mỗi header một dòng.
  static String? headers(Map<String, String> h) => h.isEmpty
      ? null
      : h.entries.map((e) => '${e.key}: ${e.value}').join('\n');

  static void _networkMarkdown(StringBuffer b, NetworkDetail n) {
    // Dòng trống sau `<summary>`/tiêu đề: GitHub chỉ render Markdown trong
    // `<details>` khi có dòng trống ngăn cách.
    b
      ..writeln()
      ..writeln('`${n.method} ${n.url}`');
    if (n.errorType != null) {
      b
        ..writeln()
        ..writeln('**Error**: ${n.errorType} — ${n.errorMessage ?? '-'}');
    }
    _block(b, 'Request headers', headers(n.requestHeaders));
    _body(b, 'Request body', n.requestBody);
    _block(b, 'Response headers', headers(n.responseHeaders));
    _body(b, 'Response body', n.responseBody);
  }

  static void _plainMarkdown(StringBuffer b, DebugLogEntry e) {
    // Tiêu đề lỗi = `Kiểu: dòng đầu message` ⇒ message một dòng thì khối
    // Message chỉ lặp lại tiêu đề.
    final repeatsTitle = e.title.endsWith(e.detail);
    _block(b, 'Message', repeatsTitle ? e.title : e.detail);
    _block(b, 'Stack trace', e.stackTrace);
  }

  static void _body(StringBuffer b, String title, String? body) {
    if (body == null || body.isEmpty) return;
    _block(b, title, body, language: _looksJson(body) ? 'json' : '');
  }

  /// Khối code có tiêu đề. Fence dài hơn chuỗi backtick dài nhất trong nội
  /// dung — nội dung có ```  là vỡ khối nếu fence cố định.
  static void _block(
    StringBuffer b,
    String title,
    String? content, {
    String language = '',
  }) {
    if (content == null || content.isEmpty) return;
    final fence = fenceFor(content);
    b
      ..writeln()
      ..writeln('**$title**')
      ..writeln()
      ..writeln('$fence$language')
      ..writeln(content)
      ..writeln(fence);
  }

  /// Fence Markdown đủ dài để [content] không đóng khối sớm.
  static String fenceFor(String content) {
    var longest = 0;
    for (final m in RegExp('`+').allMatches(content)) {
      final run = m.end - m.start;
      if (run > longest) longest = run;
    }
    return '`' * (longest < 3 ? 3 : longest + 1);
  }

  static bool _looksJson(String body) {
    final t = body.trimLeft();
    return t.startsWith('{') || t.startsWith('[');
  }

  /// Body đã lưu dạng JSON thụt lề — cURL gọn một dòng thì dán terminal dễ
  /// hơn. Không phải JSON ⇒ giữ nguyên.
  static String _compactJson(String body) {
    try {
      return jsonEncode(jsonDecode(body));
    } on FormatException {
      return body;
    }
  }

  static String _firstLine(String s) => s.split('\n').first;

  /// Nội dung `<summary>` là HTML — `<`/`>`/`&` phải escape.
  static String _escapeHtml(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  /// Ô bảng Markdown: `|` phá cột, xuống dòng phá hàng.
  static String _escapeCell(String s) =>
      s.replaceAll('|', r'\|').replaceAll('\n', ' ');

  /// Bọc nháy đơn kiểu shell: `'` ⇒ `'\''`.
  static String _quote(String s) => "'${s.replaceAll("'", r"'\''")}'";

  static String _pad2(int v) => v.toString().padLeft(2, '0');
  static String _pad3(int v) => v.toString().padLeft(3, '0');
}
