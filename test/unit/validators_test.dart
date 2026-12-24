import 'package:flutter_test/flutter_test.dart';
import 'package:picora/core/utils/date_formatter.dart';
import 'package:picora/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('albumName rejects blank and overly long values', () {
      expect(Validators.albumName('   '), isNotNull);
      expect(Validators.albumName('a' * 41), isNotNull);
      expect(Validators.albumName('Summer Coast'), isNull);
    });

    test('normalizeTag trims, lowercases, strips hash, and hyphenates spaces', () {
      expect(Validators.normalizeTag('  ##Golden Hour  '), 'golden-hour');
      expect(Validators.normalizeTag('Film'), 'film');
    });

    test('tagName validates normalized content', () {
      expect(Validators.tagName('###   '), isNotNull);
      expect(Validators.tagName('travel'), isNull);
      expect(Validators.tagName('a' * 25), isNotNull);
    });

    test('photoTitle rejects blank values', () {
      expect(Validators.photoTitle(''), isNotNull);
      expect(Validators.photoTitle('Amalfi Cliffs'), isNull);
    });
  });

  group('DateFormatter.timelineLabel', () {
    final now = DateTime(2026, 12, 24, 12);

    test('buckets today, yesterday, this week, and older months', () {
      expect(
        DateFormatter.timelineLabel(DateTime(2026, 12, 24, 8), now: now),
        'Today',
      );
      expect(
        DateFormatter.timelineLabel(DateTime(2026, 12, 23, 21), now: now),
        'Yesterday',
      );
      expect(
        DateFormatter.timelineLabel(DateTime(2026, 12, 20, 9), now: now),
        'This Week',
      );
      expect(
        DateFormatter.timelineLabel(DateTime(2026, 10, 10, 9), now: now),
        'October 2026',
      );
    });
  });
}
