import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Giấy phép MIT của font Phosphor có ở trang Giấy phép', () async {
    AppIcons.registerLicense();
    final entries = await LicenseRegistry.licenses.toList();
    final phosphor = entries.where((e) => e.packages.contains('Phosphor Icons'));

    expect(phosphor, hasLength(1));
    expect(phosphor.single.paragraphs.map((p) => p.text).join('\n'), contains('MIT License'));
  });

  test('Icon thanh đáy lấy từ font Phosphor: mục thường nét Regular, mục chọn và nút giữa nét Fill', () {
    for (final i in [AppIcons.navHome, AppIcons.navExplore, AppIcons.navSocial, AppIcons.navMe]) {
      expect(i.fontFamily, 'PhosphorRegular');
    }
    for (final i in [AppIcons.navHomeFill, AppIcons.navExploreFill, AppIcons.navSocialFill, AppIcons.navMeFill, AppIcons.navCreate]) {
      expect(i.fontFamily, 'PhosphorFill');
    }
  });
}
