import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/export/pdf_document_builder.dart';

/// Trang A4 xem trước, dựng từ cùng [PdfPageSpec] với tệp PDF. Màu là màu giấy in: trắng, đen ở mọi giao diện.
/// Cao tối thiểu theo tỉ lệ A4 và dài thêm theo nội dung, không vẽ chỗ ngắt trang.
class A4Preview extends StatelessWidget {
  const A4Preview({super.key, required this.spec, required this.semanticLabel});

  final PdfPageSpec spec;
  final String semanticLabel;

  /// Bề rộng trang trong artboard RD-16b; cỡ chữ và lề bên dưới tính theo bề rộng này.
  static const double _designWidth = 328;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    // Chữ trong trang theo tỉ lệ trang, không theo cỡ chữ hệ thống.
    child: MediaQuery.withNoTextScaling(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final width = constraints.maxWidth;
          final unit = width / _designWidth;
          return Material(
            color: AppOverlay.paper,
            elevation: AppElevation.card,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: width, minHeight: width * 297 / 210),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18 * unit, vertical: 24 * unit),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in spec.header) _line(line, unit),
                    SizedBox(height: 14 * unit),
                    _cells(
                      [for (final column in spec.columns) _text(column.label, AppTypography.captionSm, unit, bold: true, column: column)],
                      unit,
                      border: BorderSide(color: AppOverlay.paperInk, width: 1.5 * unit),
                    ),
                    for (final row in spec.rows)
                      switch (row) {
                        PdfGroupRow(:final label) => Padding(
                          padding: EdgeInsets.fromLTRB(4 * unit, 14 * unit, 4 * unit, 4 * unit),
                          child: _text(label, AppTypography.captionSm, unit, bold: true),
                        ),
                        PdfCellRow(:final cells) => _cells([
                          for (final (i, cell) in cells.indexed)
                            _text(cell.text, AppTypography.captionSm, unit, italic: cell.italic, column: spec.columns[i]),
                        ], unit, border: BorderSide(color: AppOverlay.paperRule, width: 0.5 * unit)),
                      },
                    if (spec.footer.isNotEmpty) SizedBox(height: 14 * unit),
                    for (final line in spec.footer) _line(line, unit),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _line(PdfLine line, double unit) => Padding(
    padding: EdgeInsets.only(bottom: 3 * unit),
    child: switch (line.style) {
      PdfLineStyle.title => _text(line.text, AppTypography.bodyLg, unit, bold: true),
      PdfLineStyle.strong => _text(line.text, AppTypography.label, unit, bold: true),
      PdfLineStyle.normal => _text(line.text, AppTypography.captionSm, unit),
    },
  );

  Widget _cells(List<Widget> children, double unit, {required BorderSide border}) => DecoratedBox(
    decoration: BoxDecoration(border: Border(bottom: border)),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 7 * unit),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, child) in children.indexed)
            Expanded(
              flex: spec.columns[i].flex,
              child: Padding(padding: EdgeInsets.symmetric(horizontal: 4 * unit), child: child),
            ),
        ],
      ),
    ),
  );

  Widget _text(
    String text,
    TextStyle token,
    double unit, {
    bool bold = false,
    bool italic = false,
    PdfColumn? column,
  }) =>
      Text(
        text,
        textAlign: column?.alignEnd ?? false ? TextAlign.end : TextAlign.start,
        style: token.apply(fontSizeFactor: unit).copyWith(
          color: AppOverlay.paperInk,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        ),
      );
}
