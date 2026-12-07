class PgReview {
  final String userName;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  PgReview({
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory PgReview.fromJson(Map<String, dynamic> json) {
    return PgReview(
      userName: json['userName'] ?? 'User',
      rating: (json['rating'] ?? 5) is int
          ? json['rating']
          : int.tryParse('${json['rating']}') ?? 5,
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class PgModel {
  final String id;
  final String ownerId;
  final String name;
  final String contact;
  final String email;
  final String address;
  final double lat;
  final double lng;
  final int rentMin;
  final int rentMax;
  final String genderType;
  final List<int> sharing;
  final String roomType;
  final String food;
  final List<String> features;
  final List<String> photos;
  final int favouriteCount;
  final bool isPgOfTheWeek;
  final double averageRating;
  final int reviewCount;
  final List<PgReview> reviews;

  PgModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.contact,
    required this.email,
    required this.address,
    required this.lat,
    required this.lng,
    required this.rentMin,
    required this.rentMax,
    required this.genderType,
    required this.sharing,
    required this.roomType,
    required this.food,
    required this.features,
    required this.photos,
    this.favouriteCount = 0,
    this.isPgOfTheWeek = false,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.reviews = const [],
  });

  factory PgModel.fromJson(Map<String, dynamic> json) {
    final coords = (json['location']?['coordinates'] as List<dynamic>?) ?? [80.1491, 12.9675];
    final lng = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();

    return PgModel(
      id: json['_id'] ?? '',
      ownerId: json['owner'] is Map ? (json['owner']['_id'] ?? '') : (json['owner'] ?? ''),
      name: json['name'] ?? '',
      contact: json['contact'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      lat: lat,
      lng: lng,
      rentMin: (json['rentMin'] ?? 0) is int
          ? json['rentMin']
          : int.tryParse('${json['rentMin']}') ?? 0,
      rentMax: (json['rentMax'] ?? 0) is int
          ? json['rentMax']
          : int.tryParse('${json['rentMax']}') ?? 0,
      genderType: json['genderType'] ?? 'Boys',
      sharing: (json['sharing'] as List<dynamic>? ?? [1, 2])
          .map((e) => int.tryParse('$e') ?? 1)
          .toList(),
      roomType: json['roomType'] ?? 'Non-AC',
      food: json['food'] ?? 'With',
      features: (json['features'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      favouriteCount: (json['favouriteCount'] ?? 0) is int
          ? json['favouriteCount']
          : int.tryParse('${json['favouriteCount']}') ?? 0,
      isPgOfTheWeek: json['isPgOfTheWeek'] == true,
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      reviewCount: (json['reviewCount'] ?? 0) is int
          ? json['reviewCount']
          : int.tryParse('${json['reviewCount']}') ?? 0,
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((e) => PgReview.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
