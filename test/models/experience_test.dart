import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  group('Experience JSON', () {
    test('reads the snake_case fields ExperienceSerializer sends', () {
      final experience = Experience.fromJson({
        'id': '33333333-3333-3333-3333-333333333333',
        'title': 'UX Academy Staff',
        'description': 'Ran UX camp sessions.',
        'category': 'volunteer',
        'thumbnail': 'https://example.com/thumb.png',
        'started_at': '2026-09-02T03:15:00.123456Z',
        'ended_at': '2026-10-20T00:00:00Z',
      });

      expect(experience.id, '33333333-3333-3333-3333-333333333333');
      expect(experience.title, 'UX Academy Staff');
      expect(experience.category, 'volunteer');
      expect(experience.categoryLabel, 'Volunteer');
      expect(experience.thumbnail, 'https://example.com/thumb.png');
      expect(experience.startedAt, DateTime(2026, 9, 2));
      expect(experience.endedAt, DateTime(2026, 10, 20));
      expect(experience.isOngoing, isFalse);
    });

    test(
      'a null ended_at means ongoing and missing optionals get defaults',
      () {
        final experience = Experience.fromJson({
          'title': 'Teaching Assistant',
          'description': 'Guided labs.',
          'ended_at': null,
        });

        expect(experience.id, isNull);
        expect(experience.startedAt, isNull);
        expect(experience.isOngoing, isTrue);
        expect(experience.category, Experience.defaultCategory);
        expect(experience.thumbnail, isEmpty);
        expect(experience.hasThumbnail, isFalse);
      },
    );

    test('toJson uses snake_case and never sends server-set fields', () {
      final json = Experience(
        id: 'should-not-be-sent',
        title: 'Intern',
        description: 'Built tools.',
        category: 'internship',
        startedAt: DateTime(2020),
        endedAt: DateTime(2026, 11, 1),
      ).toJson();

      expect(json, {
        'title': 'Intern',
        'description': 'Built tools.',
        'category': 'internship',
        'thumbnail': '',
        'ended_at': '2026-11-01T00:00:00.000Z',
      });
    });

    test('an ongoing experience sends ended_at as null', () {
      const experience = Experience(title: 'Intern', description: 'Tools.');
      final json = experience.toJson();
      expect(json.containsKey('ended_at'), isTrue);
      expect(json['ended_at'], isNull);
    });

    test('the picked end date survives a round trip unchanged', () {
      // A date picked on the phone is a local midnight. It must come back
      // as the same calendar day, whatever the device's time zone.
      final picked = DateTime(2026, 1, 31);
      const base = Experience(title: 'T', description: 'D');
      final json = Experience(
        title: base.title,
        description: base.description,
        endedAt: picked,
      ).toJson();

      final parsed = Experience.fromJson(json);
      expect(parsed.endedAt, picked);
    });

    test('a timestamp late in the UTC day keeps its UTC date', () {
      final experience = Experience.fromJson({
        'title': 'T',
        'description': 'D',
        'started_at': '2026-03-05T23:30:00Z',
      });
      expect(experience.startedAt, DateTime(2026, 3, 5));
    });
  });

  group('Experience categories', () {
    test('match the Django choices, including the stored "resesarch"', () {
      expect(Experience.categories.keys, [
        'internship',
        'resesarch',
        'volunteer',
        'part-time',
        'full-time',
        'freelance',
      ]);
      expect(
        const Experience(
          title: 'T',
          description: 'D',
          category: 'resesarch',
        ).categoryLabel,
        'Research',
      );
    });

    test('an unknown category falls back to the raw value', () {
      expect(
        const Experience(
          title: 'T',
          description: 'D',
          category: 'contract',
        ).categoryLabel,
        'contract',
      );
    });
  });
}
