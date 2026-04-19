enum MoodType {
  great,
  good,
  okay,
  bad,
  terrible;

  String get emoji {
    switch (this) {
      case MoodType.great:
        return '😁';
      case MoodType.good:
        return '🙂';
      case MoodType.okay:
        return '😐';
      case MoodType.bad:
        return '😔';
      case MoodType.terrible:
        return '😫';
    }
  }

  String get label {
    switch (this) {
      case MoodType.great:
        return 'Great';
      case MoodType.good:
        return 'Good';
      case MoodType.okay:
        return 'Okay';
      case MoodType.bad:
        return 'Bad';
      case MoodType.terrible:
        return 'Terrible';
    }
  }
}

class MoodEntry {
  final MoodType mood;
  final DateTime timestamp;
  final String? userId;

  MoodEntry({
    required this.mood,
    required this.timestamp,
    this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'mood': mood.index,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      mood: MoodType.values[json['mood'] as int],
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
