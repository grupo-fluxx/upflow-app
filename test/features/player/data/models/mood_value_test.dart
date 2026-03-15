import 'package:flutter_test/flutter_test.dart';
import 'package:upflow_1/features/player/data/models/mood_value.dart';

void main() {
  group('MoodValue', () {
    test('creates valid mood values (1-5)', () {
      for (int i = 1; i <= 5; i++) {
        final mood = MoodValue(i);
        expect(mood.value, equals(i));
      }
    });

    test('throws StateError for mood < 1', () {
      expect(() => MoodValue(0), throwsA(isA<StateError>()));
      expect(() => MoodValue(-1), throwsA(isA<StateError>()));
      expect(() => MoodValue(-100), throwsA(isA<StateError>()));
    });

    test('throws StateError for mood > 5', () {
      expect(() => MoodValue(6), throwsA(isA<StateError>()));
      expect(() => MoodValue(10), throwsA(isA<StateError>()));
      expect(() => MoodValue(100), throwsA(isA<StateError>()));
    });

    test('toString returns the value as string', () {
      expect(MoodValue(1).toString(), equals('1'));
      expect(MoodValue(5).toString(), equals('5'));
      expect(MoodValue(3).toString(), equals('3'));
    });

    test('equality works correctly', () {
      final mood1 = MoodValue(3);
      final mood2 = MoodValue(3);
      final mood3 = MoodValue(4);

      expect(mood1 == mood2, isTrue);
      expect(mood1 == mood3, isFalse);
      expect(mood1 == mood1, isTrue);
    });

    test('hashCode works for use in collections', () {
      final mood1 = MoodValue(3);
      final mood2 = MoodValue(3);
      final mood3 = MoodValue(4);

      expect(mood1.hashCode == mood2.hashCode, isTrue);
      expect(mood1.hashCode == mood3.hashCode, isFalse);

      final set = {mood1, mood2, mood3};
      expect(set.length, equals(2)); // mood1 and mood2 are equal, so set has 2 elements
    });

    test('tryParse parses valid integers', () {
      expect(MoodValue.tryParse(1).value, equals(1));
      expect(MoodValue.tryParse(3).value, equals(3));
      expect(MoodValue.tryParse(5).value, equals(5));
    });

    test('tryParse parses string integers', () {
      expect(MoodValue.tryParse('1').value, equals(1));
      expect(MoodValue.tryParse('3').value, equals(3));
      expect(MoodValue.tryParse('5').value, equals(5));
    });

    test('tryParse parses numeric values', () {
      expect(MoodValue.tryParse(1.0).value, equals(1));
      expect(MoodValue.tryParse(3.9).value, equals(3)); // Truncated to int
      expect(MoodValue.tryParse(5.0).value, equals(5));
    });

    test('tryParse throws for invalid string', () {
      expect(() => MoodValue.tryParse('abc'), throwsA(isA<StateError>()));
      expect(() => MoodValue.tryParse('not_a_number'), throwsA(isA<StateError>()));
    });

    test('tryParse throws for null', () {
      expect(() => MoodValue.tryParse(null), throwsA(isA<StateError>()));
    });

    test('tryParse throws for invalid type', () {
      expect(() => MoodValue.tryParse([1, 2, 3]), throwsA(isA<StateError>()));
      expect(() => MoodValue.tryParse({'value': 3}), throwsA(isA<StateError>()));
    });

    test('tryParseOptional returns null for null input', () {
      expect(MoodValue.tryParseOptional(null), isNull);
    });

    test('tryParseOptional parses valid values', () {
      final mood = MoodValue.tryParseOptional(3);
      expect(mood, isNotNull);
      expect(mood!.value, equals(3));
    });

    test('tryParseOptional throws for invalid values', () {
      expect(() => MoodValue.tryParseOptional(0), throwsA(isA<StateError>()));
      expect(() => MoodValue.tryParseOptional(6), throwsA(isA<StateError>()));
    });
  });
}
