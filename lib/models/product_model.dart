enum ProductCategory {
  tarimAletleri,
  gubre,
  ilac,
  sebze,
  meyve,
  tohum,
  fide,
  hayvanYemi,
  diger
}

enum ProductStatus {
  aktif,
  satildi,
  pasif
}

class ProductModel {
  final String id;
  final String sellerId;
  final String title;
  final String description;
  final double price;
  final String currency;
  final ProductCategory category;
  final ProductStatus status;
  final List<String> images;
  final List<String> tags;
  final String location;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int viewCount;
  final bool isPremium;
  final bool isFeatured;
  final int stock;
  final String unit; // kg, adet, paket vs.
  final bool isNegotiable;
  final String? brand;
  final String? model;
  final int? year;
  final String? condition; // yeni, kullanılmış, az kullanılmış
  final List<String> specifications;
  final double rating;
  final int ratingCount;
  final bool isOrganic;
  final bool isUrgent;
  final bool isNew;
  final List<String> reportedBy;
  final bool isApproved;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    required this.price,
    this.currency = 'TL',
    required this.category,
    this.status = ProductStatus.aktif,
    this.images = const [],
    this.tags = const [],
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.expiresAt,
    this.viewCount = 0,
    this.isPremium = false,
    this.isFeatured = false,
    this.stock = 1,
    this.unit = 'adet',
    this.isNegotiable = true,
    this.brand,
    this.model,
    this.year,
    this.condition,
    this.specifications = const [],
    this.rating = 0.0,
    this.ratingCount = 0,
    this.isOrganic = false,
    this.isUrgent = false,
    this.isNew = false,
    this.reportedBy = const [],
    this.isApproved = true,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      sellerId: map['sellerId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'TL',
      category: ProductCategory.values.firstWhere(
        (e) => e.toString() == 'ProductCategory.${map['category']}',
        orElse: () => ProductCategory.diger,
      ),
      status: ProductStatus.values.firstWhere(
        (e) => e.toString() == 'ProductStatus.${map['status']}',
        orElse: () => ProductStatus.aktif,
      ),
      images: List<String>.from(map['images'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      location: map['location'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      expiresAt: (map['expiresAt'] as Timestamp).toDate(),
      viewCount: map['viewCount'] ?? 0,
      isPremium: map['isPremium'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      stock: map['stock'] ?? 1,
      unit: map['unit'] ?? 'adet',
      isNegotiable: map['isNegotiable'] ?? true,
      brand: map['brand'],
      model: map['model'],
      year: map['year'],
      condition: map['condition'],
      specifications: List<String>.from(map['specifications'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      isOrganic: map['isOrganic'] ?? false,
      isUrgent: map['isUrgent'] ?? false,
      isNew: map['isNew'] ?? false,
      reportedBy: List<String>.from(map['reportedBy'] ?? []),
      isApproved: map['isApproved'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sellerId': sellerId,
      'title': title,
      'description': description,
      'price': price,
      'currency': currency,
      'category': category.toString().split('.').last,
      'status': status.toString().split('.').last,
      'images': images,
      'tags': tags,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'viewCount': viewCount,
      'isPremium': isPremium,
      'isFeatured': isFeatured,
      'stock': stock,
      'unit': unit,
      'isNegotiable': isNegotiable,
      'brand': brand,
      'model': model,
      'year': year,
      'condition': condition,
      'specifications': specifications,
      'rating': rating,
      'ratingCount': ratingCount,
      'isOrganic': isOrganic,
      'isUrgent': isUrgent,
      'isNew': isNew,
      'reportedBy': reportedBy,
      'isApproved': isApproved,
    };
  }

  ProductModel copyWith({
    String? id,
    String? sellerId,
    String? title,
    String? description,
    double? price,
    String? currency,
    ProductCategory? category,
    ProductStatus? status,
    List<String>? images,
    List<String>? tags,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? viewCount,
    bool? isPremium,
    bool? isFeatured,
    int? stock,
    String? unit,
    bool? isNegotiable,
    String? brand,
    String? model,
    int? year,
    String? condition,
    List<String>? specifications,
    double? rating,
    int? ratingCount,
    bool? isOrganic,
    bool? isUrgent,
    bool? isNew,
    List<String>? reportedBy,
    bool? isApproved,
  }) {
    return ProductModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      status: status ?? this.status,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      viewCount: viewCount ?? this.viewCount,
      isPremium: isPremium ?? this.isPremium,
      isFeatured: isFeatured ?? this.isFeatured,
      stock: stock ?? this.stock,
      unit: unit ?? this.unit,
      isNegotiable: isNegotiable ?? this.isNegotiable,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      condition: condition ?? this.condition,
      specifications: specifications ?? this.specifications,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      isOrganic: isOrganic ?? this.isOrganic,
      isUrgent: isUrgent ?? this.isUrgent,
      isNew: isNew ?? this.isNew,
      reportedBy: reportedBy ?? this.reportedBy,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => status == ProductStatus.aktif && !isExpired;
  
  String get categoryName {
    switch (category) {
      case ProductCategory.tarimAletleri:
        return 'Tarım Aletleri';
      case ProductCategory.gubre:
        return 'Gübre';
      case ProductCategory.ilac:
        return 'İlaç';
      case ProductCategory.sebze:
        return 'Sebze';
      case ProductCategory.meyve:
        return 'Meyve';
      case ProductCategory.tohum:
        return 'Tohum';
      case ProductCategory.fide:
        return 'Fide';
      case ProductCategory.hayvanYemi:
        return 'Hayvan Yemi';
      case ProductCategory.diger:
        return 'Diğer';
    }
  }

  String get statusName {
    switch (status) {
      case ProductStatus.aktif:
        return 'Aktif';
      case ProductStatus.satildi:
        return 'Satıldı';
      case ProductStatus.pasif:
        return 'Pasif';
    }
  }
}

// Timestamp sınıfı (Firebase için)
class Timestamp {
  final DateTime dateTime;
  
  Timestamp(this.dateTime);
  
  DateTime toDate() => dateTime;
  
  factory Timestamp.fromDate(DateTime date) => Timestamp(date);
} 