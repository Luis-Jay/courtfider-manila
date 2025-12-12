class Review {
  final String id;
  final String courtId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final List<String> imagePaths; // Local file paths for images
  final DateTime createdAt;
  final DateTime? updatedAt;

  Review({
    required this.id,
    required this.courtId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.imagePaths,
    required this.createdAt,
    this.updatedAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] ?? '',
      courtId: map['courtId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      comment: map['comment'] ?? '',
      imagePaths: List<String>.from(map['imagePaths'] ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courtId': courtId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'imagePaths': imagePaths,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
    };
  }

  Review copyWith({
    String? id,
    String? courtId,
    String? userId,
    String? userName,
    double? rating,
    String? comment,
    List<String>? imagePaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Review(
      id: id ?? this.id,
      courtId: courtId ?? this.courtId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      imagePaths: imagePaths ?? this.imagePaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
