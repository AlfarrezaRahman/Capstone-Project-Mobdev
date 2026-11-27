enum MoodType {
  senang('Senang'),
  sedih('Sedih'),
  marah('Marah'),
  tenang('Tenang'),
  cemas('Cemas'),
  bersemangat('Bersemangat');

  final String label;
  const MoodType(this.label);
}

class MoodEntry {
  final String id;
  final MoodType moodType;
  final DateTime dateTime;
  final String? note;

  MoodEntry({
    required this.id,
    required this.moodType,
    required this.dateTime,
    this.note,
  });

  MoodEntry copyWith({
    String? id,
    MoodType? moodType,
    DateTime? dateTime,
    String? note,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      moodType: moodType ?? this.moodType,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'moodType': moodType.name,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'] as String,
      moodType: MoodType.values.firstWhere(
        (e) => e.name == json['moodType'],
        orElse: () => MoodType.senang,
      ),
      dateTime: DateTime.parse(json['dateTime'] as String),
      note: json['note'] as String?,
    );
  }
}