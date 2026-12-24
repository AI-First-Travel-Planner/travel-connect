import 'dart:io';

void main() {
  final files = [
    'lib/features/trip_create/presentation/home_screen.dart',
    'lib/features/itinerary_options/presentation/planning_screen.dart',
    'lib/core/l10n/strings.dart',
    'test/measure_home_rebuild_test.dart',
  ];
  for (final f in files) {
    final lines = File(f).readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final s = lines[i].trimLeft();
      if (s.startsWith('///') || s.startsWith('//')) {
        stdout.writeln('$f:${i + 1}:$s');
      }
    }
  }
}
