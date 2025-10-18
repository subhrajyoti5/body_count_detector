import 'package:flutter_test/flutter_test.dart';
import 'package:body_count_detector/models/encounter.dart';

void main() {
  group('Encounter Model Tests', () {
    test('Encounter can be created with required fields', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
      );

      expect(encounter.date, DateTime(2023, 1, 1));
      expect(encounter.partner, 'Test Partner');
      expect(encounter.notes, 'Test notes');
      expect(encounter.rating, 5);
      expect(encounter.tags, ['test', 'fun']);
      expect(encounter.photoPath, null);
    });

    test('Encounter can be created with photo path', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
        photoPath: '/path/to/photo.jpg',
      );

      expect(encounter.photoPath, '/path/to/photo.jpg');
    });

    test('Encounter can be serialized to JSON', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
        photoPath: '/path/to/photo.jpg',
      );

      final json = encounter.toJson();

      expect(json['date'], '2023-01-01T00:00:00.000');
      expect(json['partner'], 'Test Partner');
      expect(json['notes'], 'Test notes');
      expect(json['rating'], 5);
      expect(json['tags'], ['test', 'fun']);
      expect(json['photoPath'], '/path/to/photo.jpg');
    });

    test('Encounter can be deserialized from JSON', () {
      final json = {
        'date': '2023-01-01T00:00:00.000',
        'partner': 'Test Partner',
        'notes': 'Test notes',
        'rating': 5,
        'tags': ['test', 'fun'],
        'photoPath': '/path/to/photo.jpg',
      };

      final encounter = Encounter.fromJson(json);

      expect(encounter.date, DateTime(2023, 1, 1));
      expect(encounter.partner, 'Test Partner');
      expect(encounter.notes, 'Test notes');
      expect(encounter.rating, 5);
      expect(encounter.tags, ['test', 'fun']);
      expect(encounter.photoPath, '/path/to/photo.jpg');
    });

    test('Encounter can be copied with updated values', () {
      final original = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Original Partner',
        notes: 'Original notes',
        rating: 5,
        tags: ['original'],
      );

      final updated = original.copyWith(
        partner: 'Updated Partner',
        rating: 8,
      );

      expect(updated.date, original.date);
      expect(updated.partner, 'Updated Partner');
      expect(updated.notes, original.notes);
      expect(updated.rating, 8);
      expect(updated.tags, original.tags);
      expect(updated.photoPath, original.photoPath);
    });
  });
}
