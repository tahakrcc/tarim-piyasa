import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarim_piyasa/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _auth.currentUser != null;

  // Giriş sayısını loglama
  int _loginCount = 0;
  int get loginCount => _loginCount;

  AuthProvider() {
    _init();
  }

  void _init() async {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        await _loadUserData(user.uid);
        await _updateLoginInfo();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        _currentUser = UserModel.fromMap({...doc.data()!, 'id': doc.id});
        notifyListeners();
      }
    } catch (e) {
      _error = 'Kullanıcı bilgileri yüklenemedi: $e';
      notifyListeners();
    }
  }

  Future<void> _updateLoginInfo() async {
    if (_currentUser != null) {
      try {
        await _firestore.collection('users').doc(_currentUser!.id).update({
          'lastLoginAt': FieldValue.serverTimestamp(),
          'loginCount': FieldValue.increment(1),
          'isOnline': true,
        });
        
        _loginCount = _currentUser!.loginCount + 1;
        _currentUser = _currentUser!.copyWith(
          lastLoginAt: DateTime.now(),
          loginCount: _loginCount,
          isOnline: true,
        );
        notifyListeners();
      } catch (e) {
        print('Giriş bilgileri güncellenemedi: $e');
      }
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // E-posta doğrulama ile kayıt
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // E-posta doğrulama gönder
        await credential.user!.sendEmailVerification();

        // Kullanıcı verilerini Firestore'a kaydet
        final user = UserModel(
          id: credential.user!.uid,
          email: email,
          phone: phone,
          name: name,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
          loginCount: 1,
          isOnline: true,
        );

        await _firestore.collection('users').doc(user.id).set(user.toMap());
        _currentUser = user;
        _loginCount = 1;

        _setLoading(false);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
    } catch (e) {
      _setError('Kayıt işlemi başarısız: $e');
    }

    _setLoading(false);
    return false;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await _loadUserData(credential.user!.uid);
        await _updateLoginInfo();
        
        // Giriş bilgilerini kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('lastLoginEmail', email);
        await prefs.setString('lastLoginTime', DateTime.now().toIso8601String());

        _setLoading(false);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
    } catch (e) {
      _setError('Giriş işlemi başarısız: $e');
    }

    _setLoading(false);
    return false;
  }

  Future<void> signOut() async {
    try {
      if (_currentUser != null) {
        // Çevrimdışı durumuna geç
        await _firestore.collection('users').doc(_currentUser!.id).update({
          'isOnline': false,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }
      
      await _auth.signOut();
      _currentUser = null;
      _loginCount = 0;
      notifyListeners();
    } catch (e) {
      _setError('Çıkış işlemi başarısız: $e');
    }
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
    } catch (e) {
      _setError('Şifre sıfırlama başarısız: $e');
    }

    _setLoading(false);
    return false;
  }

  Future<bool> updateProfile({
    String? name,
    String? biography,
    String? profileImage,
  }) async {
    if (_currentUser == null) return false;

    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (biography != null) updates['biography'] = biography;
      if (profileImage != null) updates['profileImage'] = profileImage;

      await _firestore.collection('users').doc(_currentUser!.id).update(updates);
      
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        biography: biography ?? _currentUser!.biography,
        profileImage: profileImage ?? _currentUser!.profileImage,
      );
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Profil güncellenemedi: $e');
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return false;

    try {
      final user = _auth.currentUser;
      if (user != null && user.email != null) {
        // Mevcut şifre ile yeniden kimlik doğrulama
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(credential);
        
        // Yeni şifre ayarla
        await user.updatePassword(newPassword);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
    } catch (e) {
      _setError('Şifre değiştirme başarısız: $e');
    }

    return false;
  }

  Future<bool> deleteAccount({
    required String password,
  }) async {
    if (_currentUser == null) return false;

    try {
      final user = _auth.currentUser;
      if (user != null && user.email != null) {
        // Şifre ile yeniden kimlik doğrulama
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
        
        // Kullanıcı verilerini sil
        await _firestore.collection('users').doc(_currentUser!.id).delete();
        
        // Hesabı sil
        await user.delete();
        
        _currentUser = null;
        _loginCount = 0;
        notifyListeners();
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
    } catch (e) {
      _setError('Hesap silme başarısız: $e');
    }

    return false;
  }

  Future<bool> verifyEmail() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        return true;
      }
    } catch (e) {
      _setError('E-posta doğrulama gönderilemedi: $e');
    }
    return false;
  }

  Future<bool> verifyPhone(String phoneNumber) async {
    // Telefon doğrulama implementasyonu
    // Firebase Phone Auth kullanılabilir
    return true;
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

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta adresi ile kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Hatalı şifre.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanımda.';
      case 'weak-password':
        return 'Şifre çok zayıf.';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi.';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmış.';
      case 'too-many-requests':
        return 'Çok fazla deneme yapıldı. Lütfen daha sonra tekrar deneyin.';
      case 'operation-not-allowed':
        return 'Bu işlem şu anda izin verilmiyor.';
      default:
        return 'Bir hata oluştu: $code';
    }
  }

  // Favori ürün yönetimi
  Future<bool> toggleFavorite(String productId) async {
    if (_currentUser == null) return false;

    try {
      final favorites = List<String>.from(_currentUser!.favorites);
      if (favorites.contains(productId)) {
        favorites.remove(productId);
      } else {
        favorites.add(productId);
      }

      await _firestore.collection('users').doc(_currentUser!.id).update({
        'favorites': favorites,
      });

      _currentUser = _currentUser!.copyWith(favorites: favorites);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Favori işlemi başarısız: $e');
      return false;
    }
  }

  // Görüntülenen ürün ekleme
  Future<void> addViewedProduct(String productId) async {
    if (_currentUser == null) return;

    try {
      final viewedProducts = List<String>.from(_currentUser!.viewedProducts);
      if (!viewedProducts.contains(productId)) {
        viewedProducts.add(productId);
        
        // Son 50 ürünü tut
        if (viewedProducts.length > 50) {
          viewedProducts.removeRange(0, viewedProducts.length - 50);
        }

        await _firestore.collection('users').doc(_currentUser!.id).update({
          'viewedProducts': viewedProducts,
        });

        _currentUser = _currentUser!.copyWith(viewedProducts: viewedProducts);
        notifyListeners();
      }
    } catch (e) {
      print('Görüntülenen ürün eklenemedi: $e');
    }
  }
} 