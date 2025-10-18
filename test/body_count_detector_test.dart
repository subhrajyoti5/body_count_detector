import 'package:flutter_test/flutter_test.dart';
import 'package:body_count_detector/models/encounter.dart';

void main() {
  group('Body Count Detection Tests', () {
    test('Encounter model supports body count field', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
        bodyCount: 7,
      );

      expect(encounter.bodyCount, 7);
    });

    test('Encounter can be created without body count', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
      );

      expect(encounter.bodyCount, null);
    });

    test('Encounter can be serialized with body count', () {
      final encounter = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Test Partner',
        notes: 'Test notes',
        rating: 5,
        tags: ['test', 'fun'],
        bodyCount: 7,
      );

      final json = encounter.toJson();
      expect(json['bodyCount'], 7);
    });

    test('Encounter can be deserialized with body count', () {
      final json = {
        'date': '2023-01-01T00:00:00.000',
        'partner': 'Test Partner',
        'notes': 'Test notes',
        'rating': 5,
        'tags': ['test', 'fun'],
        'bodyCount': 7,
      };

      final encounter = Encounter.fromJson(json);
      expect(encounter.bodyCount, 7);
    });

    test('Encounter can be copied with updated body count', () {
      final original = Encounter(
        date: DateTime(2023, 1, 1),
        partner: 'Original Partner',
        notes: 'Original notes',
        rating: 5,
        tags: ['original'],
        bodyCount: 5,
      );

      final updated = original.copyWith(bodyCount: 10);
      expect(updated.bodyCount, 10);
      expect(updated.partner, original.partner);
    });
  });
}
