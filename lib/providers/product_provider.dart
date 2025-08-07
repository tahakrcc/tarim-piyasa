import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:tarim_piyasa/models/product_model.dart';
import 'package:uuid/uuid.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _error;

  // Filtreleme ve arama
  String _searchQuery = '';
  ProductCategory? _selectedCategory;
  ProductStatus? _selectedStatus;
  double? _minPrice;
  double? _maxPrice;
  String? _selectedLocation;
  List<String> _selectedTags = [];
  bool _showOnlyActive = true;
  bool _showOnlyOrganic = false;
  bool _showOnlyUrgent = false;
  bool _showOnlyNew = false;
  String _sortBy = 'newest'; // newest, oldest, price_low, price_high

  List<ProductModel> get products => _products;
  List<ProductModel> get filteredProducts => _filteredProducts;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtre getter'ları
  String get searchQuery => _searchQuery;
  ProductCategory? get selectedCategory => _selectedCategory;
  ProductStatus? get selectedStatus => _selectedStatus;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  String? get selectedLocation => _selectedLocation;
  List<String> get selectedTags => _selectedTags;
  bool get showOnlyActive => _showOnlyActive;
  bool get showOnlyOrganic => _showOnlyOrganic;
  bool get showOnlyUrgent => _showOnlyUrgent;
  bool get showOnlyNew => _showOnlyNew;
  String get sortBy => _sortBy;

  ProductProvider() {
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    _setLoading(true);
    _clearError();

    try {
      final snapshot = await _firestore
          .collection('products')
          .where('isApproved', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      _products = snapshot.docs
          .map((doc) => ProductModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      _applyFilters();
      _setLoading(false);
    } catch (e) {
      _setError('Ürünler yüklenemedi: $e');
      _setLoading(false);
    }
  }

  Future<bool> addProduct({
    required String sellerId,
    required String title,
    required String description,
    required double price,
    required ProductCategory category,
    required String location,
    required double latitude,
    required double longitude,
    List<String> images = const [],
    List<String> tags = const [],
    int stock = 1,
    String unit = 'adet',
    bool isNegotiable = true,
    String? brand,
    String? model,
    int? year,
    String? condition,
    List<String> specifications = const [],
    bool isOrganic = false,
    bool isUrgent = false,
    bool isNew = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final product = ProductModel(
        id: _uuid.v4(),
        sellerId: sellerId,
        title: title,
        description: description,
        price: price,
        category: category,
        location: location,
        latitude: latitude,
        longitude: longitude,
        images: images,
        tags: tags,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        stock: stock,
        unit: unit,
        isNegotiable: isNegotiable,
        brand: brand,
        model: model,
        year: year,
        condition: condition,
        specifications: specifications,
        isOrganic: isOrganic,
        isUrgent: isUrgent,
        isNew: isNew,
      );

      await _firestore.collection('products').doc(product.id).set(product.toMap());
      
      _products.insert(0, product);
      _applyFilters();
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Ürün eklenemedi: $e');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProduct({
    required String productId,
    String? title,
    String? description,
    double? price,
    ProductCategory? category,
    String? location,
    double? latitude,
    double? longitude,
    List<String>? images,
    List<String>? tags,
    ProductStatus? status,
    int? stock,
    String? unit,
    bool? isNegotiable,
    String? brand,
    String? model,
    int? year,
    String? condition,
    List<String>? specifications,
    bool? isOrganic,
    bool? isUrgent,
    bool? isNew,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final updates = <String, dynamic>{};
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (price != null) updates['price'] = price;
      if (category != null) updates['category'] = category.toString().split('.').last;
      if (location != null) updates['location'] = location;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;
      if (images != null) updates['images'] = images;
      if (tags != null) updates['tags'] = tags;
      if (status != null) updates['status'] = status.toString().split('.').last;
      if (stock != null) updates['stock'] = stock;
      if (unit != null) updates['unit'] = unit;
      if (isNegotiable != null) updates['isNegotiable'] = isNegotiable;
      if (brand != null) updates['brand'] = brand;
      if (model != null) updates['model'] = model;
      if (year != null) updates['year'] = year;
      if (condition != null) updates['condition'] = condition;
      if (specifications != null) updates['specifications'] = specifications;
      if (isOrganic != null) updates['isOrganic'] = isOrganic;
      if (isUrgent != null) updates['isUrgent'] = isUrgent;
      if (isNew != null) updates['isNew'] = isNew;

      await _firestore.collection('products').doc(productId).update(updates);

      // Yerel listeyi güncelle
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          title: title ?? _products[index].title,
          description: description ?? _products[index].description,
          price: price ?? _products[index].price,
          category: category ?? _products[index].category,
          location: location ?? _products[index].location,
          latitude: latitude ?? _products[index].latitude,
          longitude: longitude ?? _products[index].longitude,
          images: images ?? _products[index].images,
          tags: tags ?? _products[index].tags,
          status: status ?? _products[index].status,
          stock: stock ?? _products[index].stock,
          unit: unit ?? _products[index].unit,
          isNegotiable: isNegotiable ?? _products[index].isNegotiable,
          brand: brand ?? _products[index].brand,
          model: model ?? _products[index].model,
          year: year ?? _products[index].year,
          condition: condition ?? _products[index].condition,
          specifications: specifications ?? _products[index].specifications,
          isOrganic: isOrganic ?? _products[index].isOrganic,
          isUrgent: isUrgent ?? _products[index].isUrgent,
          isNew: isNew ?? _products[index].isNew,
        );
      }

      _applyFilters();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Ürün güncellenemedi: $e');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestore.collection('products').doc(productId).delete();
      
      _products.removeWhere((p) => p.id == productId);
      _applyFilters();
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Ürün silinemedi: $e');
      _setLoading(false);
      return false;
    }
  }

  Future<void> incrementViewCount(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'viewCount': FieldValue.increment(1),
      });

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          viewCount: _products[index].viewCount + 1,
        );
        _applyFilters();
      }
    } catch (e) {
      print('Görüntülenme sayısı artırılamadı: $e');
    }
  }

  Future<bool> reportProduct(String productId, String reporterId, String reason) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'reportedBy': FieldValue.arrayUnion([reporterId]),
      });

      // Rapor logunu kaydet
      await _firestore.collection('reports').add({
        'productId': productId,
        'reporterId': reporterId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });

      return true;
    } catch (e) {
      _setError('Rapor gönderilemedi: $e');
      return false;
    }
  }

  Future<bool> togglePremium(String productId, bool isPremium) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isPremium': isPremium,
      });

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(isPremium: isPremium);
        _applyFilters();
      }

      return true;
    } catch (e) {
      _setError('Premium durumu güncellenemedi: $e');
      return false;
    }
  }

  Future<bool> toggleFeatured(String productId, bool isFeatured) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isFeatured': isFeatured,
      });

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(isFeatured: isFeatured);
        _applyFilters();
      }

      return true;
    } catch (e) {
      _setError('Öne çıkarma durumu güncellenemedi: $e');
      return false;
    }
  }

  // Filtreleme metodları
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setCategory(ProductCategory? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setStatus(ProductStatus? status) {
    _selectedStatus = status;
    _applyFilters();
  }

  void setPriceRange(double? min, double? max) {
    _minPrice = min;
    _maxPrice = max;
    _applyFilters();
  }

  void setLocation(String? location) {
    _selectedLocation = location;
    _applyFilters();
  }

  void setTags(List<String> tags) {
    _selectedTags = tags;
    _applyFilters();
  }

  void setShowOnlyActive(bool show) {
    _showOnlyActive = show;
    _applyFilters();
  }

  void setShowOnlyOrganic(bool show) {
    _showOnlyOrganic = show;
    _applyFilters();
  }

  void setShowOnlyUrgent(bool show) {
    _showOnlyUrgent = show;
    _applyFilters();
  }

  void setShowOnlyNew(bool show) {
    _showOnlyNew = show;
    _applyFilters();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _minPrice = null;
    _maxPrice = null;
    _selectedLocation = null;
    _selectedTags = [];
    _showOnlyActive = true;
    _showOnlyOrganic = false;
    _showOnlyUrgent = false;
    _showOnlyNew = false;
    _sortBy = 'newest';
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts = List.from(_products);

    // Arama filtresi
    if (_searchQuery.isNotEmpty) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               product.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               product.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }

    // Kategori filtresi
    if (_selectedCategory != null) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.category == _selectedCategory;
      }).toList();
    }

    // Durum filtresi
    if (_selectedStatus != null) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.status == _selectedStatus;
      }).toList();
    }

    // Fiyat filtresi
    if (_minPrice != null) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.price >= _minPrice!;
      }).toList();
    }

    if (_maxPrice != null) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.price <= _maxPrice!;
      }).toList();
    }

    // Konum filtresi
    if (_selectedLocation != null && _selectedLocation!.isNotEmpty) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.location.toLowerCase().contains(_selectedLocation!.toLowerCase());
      }).toList();
    }

    // Etiket filtresi
    if (_selectedTags.isNotEmpty) {
      _filteredProducts = _filteredProducts.where((product) {
        return _selectedTags.any((tag) => product.tags.contains(tag));
      }).toList();
    }

    // Sadece aktif ilanlar
    if (_showOnlyActive) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.isActive;
      }).toList();
    }

    // Organik ürünler
    if (_showOnlyOrganic) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.isOrganic;
      }).toList();
    }

    // Acil ilanlar
    if (_showOnlyUrgent) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.isUrgent;
      }).toList();
    }

    // Yeni ilanlar
    if (_showOnlyNew) {
      _filteredProducts = _filteredProducts.where((product) {
        return product.isNew;
      }).toList();
    }

    // Sıralama
    _sortProducts();

    notifyListeners();
  }

  void _sortProducts() {
    switch (_sortBy) {
      case 'newest':
        _filteredProducts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        _filteredProducts.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'price_low':
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'popular':
        _filteredProducts.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
    }
  }

  // Yakın ilanları getir
  List<ProductModel> getNearbyProducts(double latitude, double longitude, double radiusKm) {
    return _filteredProducts.where((product) {
      final distance = _calculateDistance(
        latitude, longitude,
        product.latitude, product.longitude,
      );
      return distance <= radiusKm;
    }).toList();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = (dLat / 2).sin() * (dLat / 2).sin() +
        (lat1.sin() * lat2.sin() * (dLon / 2).sin() * (dLon / 2).sin());
    final c = 2 * a.sqrt().asin();
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }

  void setSelectedProduct(ProductModel? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Süresi dolmuş ilanları otomatik pasifleştir
  Future<void> checkExpiredProducts() async {
    final now = DateTime.now();
    final expiredProducts = _products.where((product) {
      return product.isActive && product.expiresAt.isBefore(now);
    }).toList();

    for (final product in expiredProducts) {
      await updateProduct(
        productId: product.id,
        status: ProductStatus.pasif,
      );
    }
  }
} 