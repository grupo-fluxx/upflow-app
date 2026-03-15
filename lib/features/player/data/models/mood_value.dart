/// Represents a mood rating on a scale of 1-5.
///
/// This is a value type that enforces validation at the Dart level,
/// preventing invalid mood values from being created or used.
class MoodValue {
  /// Creates a mood value with validation.
  ///
  /// Throws [StateError] if value is not between 1 and 5.
  MoodValue(this.value) {
    if (value < 1 || value > 5) {
      throw StateError('mood_after must be between 1 and 5, got $value');
    }
  }

  /// The mood rating (1-5).
  /// 1 = Very negative
  /// 2 = Negative
  /// 3 = Neutral
  /// 4 = Positive
  /// 5 = Very positive
  final int value;

  @override
  String toString() => value.toString();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MoodValue && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;

  /// Factory constructor to safely create from potentially invalid input.
  factory MoodValue.tryParse(dynamic value) {
    if (value == null) {
      throw StateError('mood_after cannot be null');
    }

    final int parsedValue;
    if (value is int) {
      parsedValue = value;
    } else if (value is String) {
      parsedValue = int.tryParse(value) ?? -1;
    } else if (value is num) {
      parsedValue = value.toInt();
    } else {
      throw StateError('mood_after must be int, got ${value.runtimeType}');
    }

    return MoodValue(parsedValue);
  }

  /// Optional mood value (can be null).
  ///
  /// Use this when mood has not yet been captured.
  static MoodValue? tryParseOptional(dynamic value) {
    if (value == null) return null;
    return MoodValue.tryParse(value);
  }
}
