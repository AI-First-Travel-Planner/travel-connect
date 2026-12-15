import '../../../core/l10n/strings.dart';

class IntroPage {
  const IntroPage({
    required this.photo,
    required this.where,
    required this.tag,
    required this.title,
    required this.titleHighlight,
    required this.body,
  });

  final String photo;
  final String where;
  final String tag;
  final String title;
  final String titleHighlight;
  final String body;

  static const all = [
    IntroPage(
      photo: 'sontra',
      where: 'Đà Nẵng',
      tag: L10n.introTagPlan,
      title: L10n.introTitlePlan1,
      titleHighlight: L10n.introTitlePlan2,
      body: L10n.introBodyPlan,
    ),
    IntroPage(
      photo: 'hoianst',
      where: 'Hội An',
      tag: L10n.introTagCompare,
      title: L10n.introTitleCompare1,
      titleHighlight: L10n.introTitleCompare2,
      body: L10n.introBodyCompare,
    ),
    IntroPage(
      photo: 'haidang',
      where: 'Vũng Tàu',
      tag: L10n.introTagClear,
      title: L10n.introTitleClear1,
      titleHighlight: L10n.introTitleClear2,
      body: L10n.introBodyClear,
    ),
  ];
}

