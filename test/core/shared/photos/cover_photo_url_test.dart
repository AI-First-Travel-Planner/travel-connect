// BUG-064 · luật đọc `Place.coverPhoto` (place-api §3.7) cho thẻ và danh sách.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/photos/cover_photo_url.dart';

const _good = {'url': 'https://img.example.test/a.jpg?sig=1', 'width': 320, 'height': 320, 'author': 'An Nhiên'};

void main() {
  test('ảnh đủ điều kiện thì trả đúng địa chỉ, giấy phép null vẫn nhận', () {
    expect(coverPhotoUrl(_good), Uri.parse('https://img.example.test/a.jpg?sig=1'));
    expect(coverPhotoUrl({..._good, 'license': null}), isNotNull);
  });

  for (final (name, json) in <(String, Object?)>[
    ('null', null),
    ('không phải object', 'a.jpg'),
    ('thiếu url', {..._good}..remove('url')),
    ('url không phải https', {..._good, 'url': 'http://img.example.test/a.jpg'}),
    ('url không có máy chủ', {..._good, 'url': 'https:///a.jpg'}),
    ('thiếu tác giả', {..._good}..remove('author')),
    ('tác giả trống', {..._good, 'author': ' '}),
    ('rộng 0', {..._good, 'width': 0}),
    ('cao sai kiểu', {..._good, 'height': '320'}),
  ]) {
    test('$name thì không có ảnh', () => expect(coverPhotoUrl(json), isNull));
  }
}
