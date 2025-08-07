class UserModel {
  final String id;
  final String email;
  final String phone;
  final String name;
  final String? profileImage;
  final String? biography;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final int loginCount;
  final bool isOnline;
  final DateTime? lastSeen;
  final List<String> favorites;
  final List<String> viewedProducts;
  final bool isPremium;
  final DateTime? premiumExpiresAt;
  final double rating;
  final int ratingCount;
  final bool isBanned;
  final String? banReason;
  final DateTime? bannedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.phone,
    required this.name,
    this.profileImage,
    this.biography,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    required this.createdAt,
    required this.lastLoginAt,
    this.loginCount = 0,
    this.isOnline = false,
    this.lastSeen,
    this.favorites = const [],
    this.viewedProducts = const [],
    this.isPremium = false,
    this.premiumExpiresAt,
    this.rating = 0.0,
    this.ratingCount = 0,
    this.isBanned = false,
    this.banReason,
    this.bannedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      name: map['name'] ?? '',
      profileImage: map['profileImage'],
      biography: map['biography'],
      isEmailVerified: map['isEmailVerified'] ?? false,
      isPhoneVerified: map['isPhoneVerified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp).toDate(),
      loginCount: map['loginCount'] ?? 0,
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null 
          ? (map['lastSeen'] as Timestamp).toDate() 
          : null,
      favorites: List<String>.from(map['favorites'] ?? []),
      viewedProducts: List<String>.from(map['viewedProducts'] ?? []),
      isPremium: map['isPremium'] ?? false,
      premiumExpiresAt: map['premiumExpiresAt'] != null 
          ? (map['premiumExpiresAt'] as Timestamp).toDate() 
          : null,
      rating: (map['rating'] ?? 0.0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      isBanned: map['isBanned'] ?? false,
      banReason: map['banReason'],
      bannedAt: map['bannedAt'] != null 
          ? (map['bannedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'name': name,
      'profileImage': profileImage,
      'biography': biography,
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      'createdAt': createdAt,
      'lastLoginAt': lastLoginAt,
      'loginCount': loginCount,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
      'favorites': favorites,
      'viewedProducts': viewedProducts,
      'isPremium': isPremium,
      'premiumExpiresAt': premiumExpiresAt,
      'rating': rating,
      'ratingCount': ratingCount,
      'isBanned': isBanned,
      'banReason': banReason,
      'bannedAt': bannedAt,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? phone,
    String? name,
    String? profileImage,
    String? biography,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    int? loginCount,
    bool? isOnline,
    DateTime? lastSeen,
    List<String>? favorites,
    List<String>? viewedProducts,
    bool? isPremium,
    DateTime? premiumExpiresAt,
    double? rating,
    int? ratingCount,
    bool? isBanned,
    String? banReason,
    DateTime? bannedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      profileImage: profileImage ?? this.profileImage,
      biography: biography ?? this.biography,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      loginCount: loginCount ?? this.loginCount,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      favorites: favorites ?? this.favorites,
      viewedProducts: viewedProducts ?? this.viewedProducts,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      isBanned: isBanned ?? this.isBanned,
      banReason: banReason ?? this.banReason,
      bannedAt: bannedAt ?? this.bannedAt,
    );
  }
}

// Timestamp sınıfı (Firebase için)
class Timestamp {
  final DateTime dateTime;
  
  Timestamp(this.dateTime);
  
  DateTime toDate() => dateTime;
  
  factory Timestamp.fromDate(DateTime date) => Timestamp(date);
} 