import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/formatting/money_input_formatter.dart';
import 'package:travel_connect/features/trip_create/domain/budget_status.dart';

const _formatter = ThousandsSeparatorFormatter();

String _type(String previous, String next) {
  final result = _formatter.formatEditUpdate(
    TextEditingValue(
      text: previous,
      selection: TextSelection.collapsed(offset: previous.length),
    ),
    TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    ),
  );
  return result.text;
}

void main() {
  group('định dạng tiền khi nhập', () {
    test('nhập 8000000 hiển thị 8.000.000', () {
      expect(_type('800000', '8000000'), '8.000.000');
    });

    test('gõ từng ký tự một vẫn ra dấu chấm đúng chỗ', () {
      var current = '';
      for (final char in '8000000'.split('')) {
        current = _type(current, '$current$char');
      }
      expect(current, '8.000.000');
    });

    test('dán số tiền đã có dấu chấm vẫn chuẩn hoá lại', () {
      expect(_type('', '8 000 000'), '8.000.000');
      expect(_type('', '8.000.000'), '8.000.000');
    });

    test('xoá hết thì ô trở về trống', () {
      expect(_type('8.000.000', ''), '');
      expect(_type('8', ''), '');
    });

    test('bỏ số 0 vô nghĩa ở đầu', () {
      expect(_type('0', '08'), '8');
      expect(_type('000', '0000'), '0');
    });

    test('chỉ nhận chữ số, ký tự khác bị loại', () {
      expect(_type('', '8tr'), '8');
      expect(_type('', 'abc'), '');
    });

    test('xóa giữa chuỗi thì con trỏ không nhảy sai vị trí', () {
      final result = _formatter.formatEditUpdate(
        const TextEditingValue(
          text: '8.000.000',
          selection: TextSelection.collapsed(offset: 5),
        ),
        const TextEditingValue(
          text: '8.000.00',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(result.text, '800.000');
      expect(result.selection.baseOffset, 3);
    });

    test('sửa giữa chuỗi thêm một số thì con trỏ ở ngay sau số vừa nhập', () {
      final result = _formatter.formatEditUpdate(
        const TextEditingValue(
          text: '8.000.000',
          selection: TextSelection.collapsed(offset: 3),
        ),
        const TextEditingValue(
          text: '8.0500.000',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(result.text, '80.500.000');
      expect(result.selection.baseOffset, 4);
    });

    test('formatThousands và parseThousands khớp nhau', () {
      expect(formatThousands(8000000), '8.000.000');
      expect(parseThousands('8.000.000'), 8000000);
      expect(parseThousands(''), isNull);
    });
  });

  group('trạng thái ngân sách', () {
    test('tổng nhỏ hơn ngân sách thì trong ngân sách', () {
      final status = budgetStatusFor(estimate: 7350000, budget: 8000000);
      expect(status.withinBudget, isTrue);
      expect(status.label, 'Trong ngân sách');
      expect(status.overAmount, 0);
    });

    test('tổng bằng ngân sách vẫn tính là trong ngân sách', () {
      final status = budgetStatusFor(estimate: 8000000, budget: 8000000);
      expect(status.withinBudget, isTrue);
      expect(status.label, 'Trong ngân sách');
    });

    test('tổng lớn hơn ngân sách thì báo số vượt có dấu chấm', () {
      final status = budgetStatusFor(estimate: 10500000, budget: 8000000);
      expect(status.withinBudget, isFalse);
      expect(status.label, 'Vượt ngân sách 2.500.000 ₫');
      expect(status.overAmount, 2500000);
    });

    test('chưa nhập ngân sách thì coi như trong ngân sách', () {
      final status = budgetStatusFor(estimate: 10500000, budget: null);
      expect(status.withinBudget, isTrue);
    });
  });
}
