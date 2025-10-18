import 'dart:convert';

class Encounter {
  final DateTime date;
  final String partner;
  final String notes;
  final int rating;
  final List<String> tags;
  final String? photoPath;
  final int? bodyCount; // New field for body count estimation

  Encounter({
    required this.date,
    required this.partner,
    required this.notes,
    required this.rating,
    required this.tags,
    this.photoPath,
    this.bodyCount, // New parameter
  });

  /// Create an Encounter from a JSON map
  factory Encounter.fromJson(Map<String, dynamic> json) {
    return Encounter(
      date: DateTime.parse(json['date'] as String),
      partner: json['partner'] as String,
      notes: json['notes'] as String,
      rating: json['rating'] as int,
      tags: List<String>.from(json['tags'] as List),
      photoPath: json['photoPath'] as String?,
      bodyCount: json['bodyCount'] as int?, // New field
    );
  }

  /// Convert an Encounter to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'partner': partner,
      'notes': notes,
      'rating': rating,
      'tags': tags,
      'photoPath': photoPath,
      'bodyCount': bodyCount, // New field
    };
  }

  /// Create an Encounter from a JSON string
  static Encounter fromJsonString(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return Encounter.fromJson(json);
  }

  /// Convert an Encounter to a JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  /// Create a copy of this Encounter with updated values
  Encounter copyWith({
    DateTime? date,
    String? partner,
    String? notes,
    int? rating,
    List<String>? tags,
    String? photoPath,
    int? bodyCount, // New parameter
  }) {
    return Encounter(
      date: date ?? this.date,
      partner: partner ?? this.partner,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      photoPath: photoPath ?? this.photoPath,
      bodyCount: bodyCount ?? this.bodyCount, // New parameter
    );
  }
}
