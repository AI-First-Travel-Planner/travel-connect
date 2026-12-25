/// Dựng tệp PDF khổ A4 trên máy. Tệp duy nhất import package `pdf` (rule 03 luật 4).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Nội dung một tài liệu: dòng đầu, một bảng, dòng cuối. Màn xem trước và tệp PDF dựng từ cùng một bản.
class PdfPageSpec {
  const PdfPageSpec({required this.header, required this.columns, required this.rows, required this.footer});

  final List<PdfLine> header;
  final List<PdfColumn> columns;
  final List<PdfRow> rows;
  final List<PdfLine> footer;
}

enum PdfLineStyle { title, strong, normal }

class PdfLine {
  const PdfLine(this.text, {this.style = PdfLineStyle.normal});

  final String text;
  final PdfLineStyle style;
}

class PdfColumn {
  const PdfColumn(this.label, {required this.flex, this.alignEnd = false});

  final String label;
  final int flex;
  final bool alignEnd;
}

sealed class PdfRow {
  const PdfRow();
}

/// Dòng tiêu đề nhóm (một ngày), trải hết các cột.
class PdfGroupRow extends PdfRow {
  const PdfGroupRow(this.label);

  final String label;
}

/// Một dòng của bảng, mỗi ô ứng với một [PdfColumn].
class PdfCellRow extends PdfRow {
  const PdfCellRow(this.cells);

  final List<PdfCell> cells;
}

class PdfCell {
  const PdfCell(this.text, {this.italic = false});

  final String text;
  final bool italic;
}

/// Phông Be Vietnam Pro kèm trong app: phông mặc định của PDF thiếu dấu tiếng Việt. Không tải qua mạng.
class PdfFonts {
  const PdfFonts({required this.regular, required this.bold, required this.italic});

  final ByteData regular;
  final ByteData bold;
  final ByteData italic;

  static const _dir = 'assets/fonts/be_vietnam_pro';

  static Future<PdfFonts> load() async => PdfFonts(
    regular: await rootBundle.load('$_dir/BeVietnamPro-Regular.ttf'),
    bold: await rootBundle.load('$_dir/BeVietnamPro-Bold.ttf'),
    italic: await rootBundle.load('$_dir/BeVietnamPro-Italic.ttf'),
  );

  /// Đưa giấy phép OFL của phông vào trang Giấy phép của app. Gọi một lần lúc khởi động.
  static void registerLicense() {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(const ['Be Vietnam Pro'], await rootBundle.loadString('$_dir/OFL.txt'));
    });
  }
}

/// Dựng ngoài luồng giao diện để màn không khựng khi lịch dài.
Future<Uint8List> buildA4Pdf(PdfPageSpec spec, PdfFonts fonts) => compute(_build, (spec, fonts));

/// Cỡ chữ theo tỉ lệ so với chữ gốc 12 pt của tài liệu.
abstract final class _Scale {
  static const title = 1.5;
  static const strong = 1.0;
  static const group = 0.92;
  static const body = 0.84;
}

/// Đủ cho lịch dài nhất; mặc định của package là 20 trang rồi ném lỗi.
const _maxPages = 1000;

Future<Uint8List> _build((PdfPageSpec, PdfFonts) input) {
  final (spec, fonts) = input;
  final document = pw.Document(
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(fonts.regular),
      bold: pw.Font.ttf(fonts.bold),
      italic: pw.Font.ttf(fonts.italic),
    ),
  );
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      maxPages: _maxPages,
      // Hàng tiêu đề cột nằm ở đầu trang nên lặp lại khi bảng sang trang.
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (context.pageNumber == 1) ...[for (final line in spec.header) _line(line), pw.SizedBox(height: 12)],
          _columnHeader(spec.columns),
        ],
      ),
      build: (_) => [
        ..._rows(spec),
        if (spec.footer.isNotEmpty) pw.SizedBox(height: 12),
        for (final line in spec.footer) _line(line),
      ],
    ),
  );
  return document.save();
}

final _bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);

pw.Widget _line(PdfLine line) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 3),
  child: switch (line.style) {
    PdfLineStyle.title => pw.Text(line.text, textScaleFactor: _Scale.title, style: _bold),
    PdfLineStyle.strong => pw.Text(line.text, textScaleFactor: _Scale.strong, style: _bold),
    PdfLineStyle.normal => pw.Text(line.text, textScaleFactor: _Scale.body),
  },
);

pw.Widget _columnHeader(List<PdfColumn> columns) => _cells(
  columns,
  [
    for (final column in columns)
      pw.Text(
        column.label,
        textAlign: _align(column),
        textScaleFactor: _Scale.body,
        style: _bold,
      ),
  ],
  border: const pw.BorderSide(width: 1.2),
);

/// Dòng tiêu đề nhóm đi liền dòng đầu của nhóm, không nằm lẻ ở cuối trang.
List<pw.Widget> _rows(PdfPageSpec spec) {
  final widgets = <pw.Widget>[];
  pw.Widget? group;
  void flush([pw.Widget? next]) {
    final title = group;
    if (title != null) widgets.add(pw.Inseparable(child: pw.Column(children: [title, ?next])));
    if (title == null && next != null) widgets.add(next);
    group = null;
  }

  for (final row in spec.rows) {
    switch (row) {
      case PdfGroupRow(:final label):
        flush();
        group = pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.fromLTRB(4, 10, 4, 4),
          child: pw.Text(label, textScaleFactor: _Scale.group, style: _bold),
        );
      case PdfCellRow(:final cells):
        flush(
          _cells(spec.columns, [
            for (final (i, cell) in cells.indexed)
              pw.Text(
                cell.text,
                textAlign: _align(spec.columns[i]),
                textScaleFactor: _Scale.body,
                style: cell.italic ? pw.TextStyle(fontStyle: pw.FontStyle.italic) : null,
              ),
          ], border: const pw.BorderSide(width: 0.4, color: PdfColors.grey400)),
        );
    }
  }
  flush();
  return widgets;
}

pw.Widget _cells(List<PdfColumn> columns, List<pw.Widget> children, {required pw.BorderSide border}) => pw.Container(
  padding: const pw.EdgeInsets.symmetric(vertical: 5),
  decoration: pw.BoxDecoration(border: pw.Border(bottom: border)),
  child: pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final (i, child) in children.indexed)
        pw.Expanded(
          flex: columns[i].flex,
          child: pw.Container(
            alignment: columns[i].alignEnd ? pw.Alignment.topRight : pw.Alignment.topLeft,
            padding: const pw.EdgeInsets.symmetric(horizontal: 4),
            child: child,
          ),
        ),
    ],
  ),
);

pw.TextAlign _align(PdfColumn column) => column.alignEnd ? pw.TextAlign.right : pw.TextAlign.left;
