// TASK-138 · TC-T138-7, TC-T138-8: luật liên kết mở được và seam mở liên kết ngoài app.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:url_launcher/url_launcher.dart' show LaunchMode;

void main() {
  const links = {
    'https://a.test/x': true,
    'https://a.test': true,
    'http://a.test': false,
    'https://': false,
    'https://u:p@a.test': false,
    'mailto:a@b.test': false,
    'geo:1,2': false,
  };
  for (final MapEntry(key: link, value: ok) in links.entries) {
    test('TC-T138-7 · isOpenableLink("$link") là $ok', () => expect(isOpenableLink(Uri.parse(link)), ok));
  }

  group('TC-T138-8 · UrlLauncherLinkOpener', () {
    final calls = <(Uri, LaunchMode)>[];
    setUp(calls.clear);

    UrlLauncherLinkOpener opener(Future<bool> Function() result) => UrlLauncherLinkOpener(
      launch: (uri, {mode = LaunchMode.platformDefault}) {
        calls.add((uri, mode));
        return result();
      },
    );

    test('mở được: true, gọi đúng URI ở chế độ ngoài app', () async {
      expect(await opener(() async => true).open(Uri.parse('https://a.test')), isTrue);
      expect(calls, [(Uri.parse('https://a.test'), LaunchMode.externalApplication)]);
    });

    test('không có app nào mở: false', () async {
      expect(await opener(() async => false).open(Uri.parse('https://a.test')), isFalse);
    });

    test('ném lỗi: false', () async {
      expect(await opener(() async => throw Exception('hỏng')).open(Uri.parse('https://a.test')), isFalse);
    });

    test('liên kết http: false, không gọi hàm mở', () async {
      expect(await opener(() async => true).open(Uri.parse('http://a.test')), isFalse);
      expect(calls, isEmpty);
    });
  });
}
