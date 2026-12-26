import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

/// Copy [text] + báo một dòng.
Future<void> copyToClipboard(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(DebugLogStrings.copied)));
}

/// Section gập được, có nút copy riêng ([copyText] `null` ⇒ không có nút).
class CollapsibleSection extends StatefulWidget {
  /// Tạo section.
  const CollapsibleSection({
    required this.title,
    required this.child,
    this.copyText,
    this.initiallyExpanded = true,
    super.key,
  });

  /// Tiêu đề.
  final String title;

  /// Nội dung.
  final Widget child;

  /// Chữ copy ra clipboard.
  final String? copyText;

  /// Mở sẵn.
  final bool initiallyExpanded;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copyText = widget.copyText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ListTile: sàn 48dp cho vùng chạm có sẵn, không tự đặt số.
        ListTile(
          dense: true,
          onTap: () => setState(() => _expanded = !_expanded),
          leading: Icon(_expanded ? Icons.expand_more : Icons.chevron_right),
          title: Text(widget.title, style: theme.textTheme.titleSmall),
          trailing: copyText == null
              ? null
              : IconButton(
                  tooltip: DebugLogStrings.copy,
                  icon: const Icon(Icons.copy),
                  onPressed: () => copyToClipboard(context, copyText),
                ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s4,
              0,
              AppSpace.s4,
              AppSpace.s4,
            ),
            child: widget.child,
          ),
        const Divider(height: 1),
      ],
    );
  }
}

/// Bảng key/value (header, tổng quan).
class KeyValueTable extends StatelessWidget {
  /// Tạo bảng.
  const KeyValueTable(this.rows, {super.key});

  /// Các hàng.
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) {
    final mono = DebugLogStyle.mono(context);
    final keyStyle = mono.copyWith(
      color: Theme.of(context).colorScheme.primary,
    );
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      children: [
        for (final MapEntry(:key, :value) in rows.entries)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  right: AppSpace.s2,
                  bottom: AppSpace.s1,
                ),
                child: Text(key, style: keyStyle),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s1),
                child: SelectableText(value, style: mono),
              ),
            ],
          ),
      ],
    );
  }
}

/// Khối đơn cách cuộn ngang, không xuống dòng — stack trace.
class CodeBlock extends StatelessWidget {
  /// Tạo khối.
  const CodeBlock(this.text, {super.key});

  /// Nội dung.
  final String text;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SelectableText(text, style: DebugLogStyle.mono(context)),
  );
}

/// Nội dung: JSON thì tô màu, không thì chữ thô.
class PayloadBlock extends StatelessWidget {
  /// Tạo view.
  const PayloadBlock(this.text, {required this.selectable, super.key});

  /// Body đã lưu (JSON đã thụt lề sẵn nếu parse được).
  final String text;

  /// Cho bôi đen chọn chữ.
  final bool selectable;

  /// Quá ngưỡng này thì không tô màu (một span mỗi token là chi phí thật).
  static const int highlightLimit = 64 * 1024;

  @override
  Widget build(BuildContext context) {
    final mono = DebugLogStyle.mono(context);
    final trimmed = text.trimLeft();
    final isJson = trimmed.startsWith('{') || trimmed.startsWith('[');
    final span = isJson && text.length <= highlightLimit
        ? TextSpan(
            style: mono,
            children: highlightJson(text, Theme.of(context).colorScheme),
          )
        : TextSpan(text: text, style: mono);
    return selectable ? SelectableText.rich(span) : Text.rich(span);
  }
}

final RegExp _jsonToken = RegExp(
  r'("(?:\\.|[^"\\])*")(\s*:)?|(-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)|\b(true|false|null)\b',
);

/// Tô màu JSON đã thụt lề: khoá · chuỗi · số · `true/false/null`. Rẻ: một lượt
/// regex, không parse lại.
List<TextSpan> highlightJson(String source, ColorScheme cs) {
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in _jsonToken.allMatches(source)) {
    if (m.start > last) {
      spans.add(TextSpan(text: source.substring(last, m.start)));
    }
    final string = m.group(1);
    final colon = m.group(2);
    if (string != null) {
      spans.add(
        TextSpan(
          text: string,
          style: TextStyle(color: colon == null ? cs.tertiary : cs.primary),
        ),
      );
      if (colon != null) spans.add(TextSpan(text: colon));
    } else if (m.group(3) != null) {
      spans.add(
        TextSpan(
          text: m.group(3),
          style: TextStyle(color: cs.secondary),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: m.group(4),
          style: TextStyle(color: cs.error),
        ),
      );
    }
    last = m.end;
  }
  if (last < source.length) spans.add(TextSpan(text: source.substring(last)));
  return spans;
}
