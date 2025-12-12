class Court {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final CourtType type;
  final String? fee;
  final double rating;
  final int reviewCount;
  final List<String> imagePaths; // Local file paths for images
  final String description;
  final String addedBy;
  final DateTime addedAt;
  final DateTime? lastUpdated;

  Court({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.type,
    this.fee,
    required this.rating,
    required this.reviewCount,
    required this.imagePaths,
    required this.description,
    required this.addedBy,
    required this.addedAt,
    this.lastUpdated,
  });

  factory Court.fromMap(Map<String, dynamic> map) {
    return Court(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      latitude: map['latitude'] ?? 0.0,
      longitude: map['longitude'] ?? 0.0,
      type: CourtType.values[map['type'] ?? 0],
      fee: map['fee'],
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      imagePaths: List<String>.from(map['imagePaths'] ?? []),
      description: map['description'] ?? '',
      addedBy: map['addedBy'] ?? '',
      addedAt: DateTime.fromMillisecondsSinceEpoch(map['addedAt'] ?? 0),
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastUpdated'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'type': type.index,
      'fee': fee,
      'rating': rating,
      'reviewCount': reviewCount,
      'imagePaths': imagePaths,
      'description': description,
      'addedBy': addedBy,
      'addedAt': addedAt.millisecondsSinceEpoch,
      'lastUpdated': lastUpdated?.millisecondsSinceEpoch,
    };
  }

  Court copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    CourtType? type,
    String? fee,
    double? rating,
    int? reviewCount,
    List<String>? imagePaths,
    String? description,
    String? addedBy,
    DateTime? addedAt,
    DateTime? lastUpdated,
  }) {
    return Court(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      type: type ?? this.type,
      fee: fee ?? this.fee,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      imagePaths: imagePaths ?? this.imagePaths,
      description: description ?? this.description,
      addedBy: addedBy ?? this.addedBy,
      addedAt: addedAt ?? this.addedAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

enum CourtType {
  indoor,
  outdoor,
  barangay,
  private,
}

extension CourtTypeExtension on CourtType {
  String get displayName {
    switch (this) {
      case CourtType.indoor:
        return 'Indoor';
      case CourtType.outdoor:
        return 'Outdoor';
      case CourtType.barangay:
        return 'Barangay';
      case CourtType.private:
        return 'Private';
    }
  }
}
