class Hike {
  final int? id;
  final String name;
  final String location;
  final DateTime date;
  final bool parkingAvailable;
  final double lengthKm;
  final String difficulty;
  final String? description;
  final int? elevationGain;
  final String? trailType;
  final int? depth;

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parkingAvailable,
    required this.lengthKm,
    required this.difficulty,
    this.description,
    this.elevationGain,
    this.trailType,
    this.depth,
  });

  Hike copyWith({
    int? id,
    String? name,
    String? location,
    DateTime? date,
    bool? parkingAvailable,
    double? lengthKm,
    String? difficulty,
    String? description,
    int? elevationGain,
    String? trailType,
    int? depth,
  }) {
    return Hike(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      date: date ?? this.date,
      parkingAvailable: parkingAvailable ?? this.parkingAvailable,
      lengthKm: lengthKm ?? this.lengthKm,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      elevationGain: elevationGain ?? this.elevationGain,
      trailType: trailType ?? this.trailType,
      depth: depth ?? this.depth,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date.millisecondsSinceEpoch,
      'parkingAvailable': parkingAvailable ? 1 : 0,
      'lengthKm': lengthKm,
      'difficulty': difficulty,
      'description': description,
      'elevationGain': elevationGain,
      'trailType': trailType,
      'depth': depth,
    };
  }

  static Hike fromMap(Map<String, Object?> map) {
    return Hike(
      id: map['id'] as int?,
      name: map['name'] as String,
      location: map['location'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      parkingAvailable: (map['parkingAvailable'] as int) == 1,
      lengthKm: (map['lengthKm'] as num).toDouble(),
      difficulty: map['difficulty'] as String,
      description: map['description'] as String?,
      elevationGain: map['elevationGain'] as int?,
      trailType: map['trailType'] as String?,
      depth: map['depth'] as int?,
    );
  }
}