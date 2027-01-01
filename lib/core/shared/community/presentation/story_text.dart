import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_dimens.dart';

/// Một đoạn chữ cùng kiểu trong lời kể.
class StoryRun {
  const StoryRun(this.text, {this.bold = false, this.italic = false});

  final String text;
  final bool bold;
  final bool italic;
}

class StoryLine {
  const StoryLine(this.runs, {this.isBullet = false});

  final List<StoryRun> runs;
  final bool isBullet;
}

/// Đọc lời kể của bài check-in: `**đậm**`, `*nghiêng*`, dòng bắt đầu bằng `- ` (community-api §2.12). Mỗi dòng đọc
/// riêng; dấu không đủ cặp thì giữ nguyên chữ. Quét một lượt nên bài dài toàn dấu sao không làm chậm.
List<StoryLine> parseStory(String story) => [
      for (final line in story.split('\n'))
        line.startsWith('- ')
            ? StoryLine(_parseRuns(line.substring(2)), isBullet: true)
            : StoryLine(_parseRuns(line)),
    ];

/// Một mẩu của dòng: chữ, hoặc dấu `*`, `**`. Dấu có cặp thì [matched], không thì hiện như chữ.
class _Piece {
  _Piece(this.text, {this.size = 0});

  final String text;

  /// 0 là chữ, 1 là dấu nghiêng, 2 là dấu đậm.
  final int size;
  bool matched = false;
}

List<StoryRun> _parseRuns(String line) {
  final pieces = <_Piece>[];
  _Piece? italic;
  _Piece? bold;

  void close(_Piece opener) {
    // Dấu mở sau mà chưa đóng thì không thành cặp được nữa. Hai dấu của cùng một `***` đóng thứ tự nào cũng được.
    final other = identical(opener, bold) ? italic : bold;
    final from = pieces.indexOf(opener);
    final sameMark = other != null && pieces.indexOf(other) == from + 1;
    if (other != null && !sameMark && pieces.indexOf(other) > from) {
      identical(other, bold) ? bold = null : italic = null;
    }
    identical(opener, bold) ? bold = null : italic = null;
    opener.matched = true;
    pieces.add(_Piece(opener.text, size: opener.size)..matched = true);
  }

  void open(int size) {
    final piece = _Piece('*' * size, size: size);
    pieces.add(piece);
    size == 2 ? bold = piece : italic = piece;
  }

  var end = 0;
  for (final match in RegExp(r'\*+').allMatches(line)) {
    if (match.start > end) pieces.add(_Piece(line.substring(end, match.start)));
    end = match.end;
    final canClose = match.start > 0 && line[match.start - 1].trim().isNotEmpty;
    final canOpen = match.end < line.length && line[match.end].trim().isNotEmpty;
    var left = match.end - match.start;

    if (canClose) {
      // `**` khi chỉ đang nghiêng là mở đậm ở trong (`*a**b**c*`), trừ khi không mở được.
      if (left >= 3 && bold != null && italic != null) {
        final inner = pieces.indexOf(bold!) > pieces.indexOf(italic!) ? bold! : italic!;
        final outer = identical(inner, bold) ? italic! : bold!;
        close(inner);
        close(outer);
        left -= 3;
      } else if (left >= 2 && bold != null) {
        close(bold!);
        left -= 2;
      } else if (left != 2 && left > 0 && italic != null) {
        close(italic!);
        left -= 1;
      }
    }
    if (canOpen && left >= 1 && left <= 3) {
      if (left != 2 && italic == null) {
        open(1);
        left -= 1;
      }
      if (left == 2 && bold == null) {
        open(2);
        left -= 2;
      }
    }
    if (left > 0) pieces.add(_Piece('*' * left));
  }
  if (end < line.length) pieces.add(_Piece(line.substring(end)));

  final runs = <StoryRun>[];
  var isBold = false;
  var isItalic = false;
  for (final piece in pieces) {
    if (piece.matched) {
      piece.size == 2 ? isBold = !isBold : isItalic = !isItalic;
      continue;
    }
    final last = runs.lastOrNull;
    if (last != null && last.bold == isBold && last.italic == isItalic) {
      runs[runs.length - 1] = StoryRun(last.text + piece.text, bold: isBold, italic: isItalic);
    } else {
      runs.add(StoryRun(piece.text, bold: isBold, italic: isItalic));
    }
  }
  return runs;
}

/// Đoạn cuối "Ảnh: tác giả (giấy phép), Wikimedia Commons." của bài mẫu trên staging. Trang địa điểm (RD-06) đã ghi công
/// ảnh này nên lời kể không hiện lại.
final _photoCredit = RegExp(r'\n\nẢnh: [^\n]+ \([^\n]+\), Wikimedia Commons\.$');

/// Lời kể của bài check-in, hiện chữ đậm, nghiêng và danh sách (RD-60, RD-09).
class StoryText extends StatelessWidget {
  const StoryText(this.story, {super.key, required this.style});

  final String story;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    var plain = <StoryLine>[];
    void flush() {
      if (plain.isNotEmpty) blocks.add(_text(plain));
      plain = [];
    }

    for (final line in parseStory(story.replaceFirst(_photoCredit, ''))) {
      if (!line.isBullet) {
        plain.add(line);
        continue;
      }
      flush();
      blocks.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Text('•', style: style)),
          const SizedBox(width: AppSpace.s2),
          Expanded(child: _text([line])),
        ],
      ));
    }
    flush();
    if (blocks.length == 1) return blocks.single;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: blocks);
  }

  Widget _text(List<StoryLine> lines) => Text.rich(
        TextSpan(
          children: [
            for (final (i, line) in lines.indexed) ...[
              if (i > 0) const TextSpan(text: '\n'),
              for (final run in line.runs)
                TextSpan(
                  text: run.text,
                  style: run.bold || run.italic
                      ? TextStyle(
                          fontWeight: run.bold ? FontWeight.w700 : null,
                          fontStyle: run.italic ? FontStyle.italic : null,
                        )
                      : null,
                ),
            ],
          ],
        ),
        style: style,
      );
}
