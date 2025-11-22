class Observation {
  final int? id;
  final int hikeId;
  final String observation;
  final DateTime time;
  final String? comments;

  Observation({
    this.id,
    required this.hikeId,
    required this.observation,
    required this.time,
    this.comments,
  });

  Observation copyWith({
    int? id,
    int? hikeId,
    String? observation,
    DateTime? time,
    String? comments,
  }) {
    return Observation(
      id: id ?? this.id,
      hikeId: hikeId ?? this.hikeId,
      observation: observation ?? this.observation,
      time: time ?? this.time,
      comments: comments ?? this.comments,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'hikeId': hikeId,
      'observation': observation,
      'time': time.millisecondsSinceEpoch,
      'comments': comments,
    };
  }

  static Observation fromMap(Map<String, Object?> map) {
    return Observation(
      id: map['id'] as int?,
      hikeId: map['hikeId'] as int,
      observation: map['observation'] as String,
      time: DateTime.fromMillisecondsSinceEpoch(map['time'] as int),
      comments: map['comments'] as String?,
    );
  }
}