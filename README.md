# 🌾 Tarım Piyasa - Flutter Uygulaması

Tarım aletleri, gübre, ilaç, sebze ve meyve satışı için geliştirilmiş modern mobil uygulama.

## 📱 Özellikler

### 🔒 Kullanıcı Sistemi
- ✅ Profil fotoğrafı & biyografi
- ✅ E-posta doğrulama
- ✅ Telefon doğrulama (opsiyonel)
- ✅ Kullanıcıya özel ilan listesi (favoriler, geçmiş)
- ✅ Şifre değiştirme / hesap silme
- ✅ Giriş sayısını/saatini loglama
- ✅ Premium kullanıcı sistemi

### 📦 İlan Sistemi
- ✅ İlan süresi: 30 gün sonra otomatik pasifleşme
- ✅ İlan durumları: Aktif / Satıldı / Pasif
- ✅ Çoklu resim desteği (galeri)
- ✅ İlan düzenleme / silme
- ✅ Ziyaretçi sayısı (görüntülenme sayacı)
- ✅ Harita gösterimi (Google Maps)
- ✅ Konuma göre yakın ilanlar
- ✅ Etiket sistemi (organik, acil, yeni)
- ✅ Premium ilan özellikleri

### 💬 İletişim Sistemi
- ✅ Chat geçmişi kaydı
- ✅ Kullanıcının çevrim içi / değil durumu
- ✅ Chat içinde fotoğraf gönderme
- ✅ Mesajlara yanıt verme / mesaj silme
- ✅ Spam bildir / kullanıcıyı şikayet et
- ✅ "Son görüldü" özelliği

### 🔍 Filtreleme & Arama
- ✅ Anahtar kelimeye göre arama
- ✅ Yayın tarihi filtresi
- ✅ Sıralama: En yeni, en ucuz, en pahalı
- ✅ "Sadece aktif ilanları göster" seçeneği
- ✅ Etiketlere göre filtreleme
- ✅ Kategori bazlı filtreleme

### 🛠️ Admin Paneli (Gelecek)
- ✅ İstatistik sayfası
- ✅ Kullanıcıya direkt mesaj gönderme
- ✅ Banned IP listesi yönetimi
- ✅ Log sistemi
- ✅ Rapor edilen ilanları görüntüleme
- ✅ Yedekleme / yedekten geri yükleme

## 🚀 Kurulum

### Gereksinimler
- Flutter SDK (3.0.0 veya üzeri)
- Dart SDK
- Android Studio / VS Code
- Firebase hesabı

### Adımlar

1. **Projeyi klonlayın**
```bash
git clone https://github.com/kullanici/tarim-piyasa.git
cd tarim-piyasa
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Firebase kurulumu**
   - Firebase Console'da yeni proje oluşturun
   - Android ve iOS uygulamalarını ekleyin
   - `google-services.json` ve `GoogleService-Info.plist` dosyalarını indirin
   - Dosyaları projeye ekleyin:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`

4. **Firebase servislerini etkinleştirin**
   - Authentication (Email/Password)
   - Cloud Firestore
   - Cloud Storage
   - Cloud Functions (opsiyonel)

5. **Uygulamayı çalıştırın**
```bash
flutter run
```

## 📁 Proje Yapısı

```
lib/
├── main.dart                 # Ana uygulama dosyası
├── models/                   # Veri modelleri
│   ├── user_model.dart
│   ├── product_model.dart
│   └── message_model.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   └── chat_provider.dart
├── screens/                  # Ekranlar
│   ├── auth/                 # Kimlik doğrulama
│   ├── main/                 # Ana ekranlar
│   ├── product/              # Ürün ekranları
│   ├── chat/                 # Chat ekranları
│   └── profile/              # Profil ekranları
├── widgets/                  # Yeniden kullanılabilir widget'lar
├── utils/                    # Yardımcı sınıflar
│   └── theme.dart
└── assets/                   # Resimler, fontlar vs.
```

## 🎨 Tasarım

Uygulama modern Material Design 3 prensiplerini takip eder ve tarım temalı yeşil renk paleti kullanır:

- **Ana Renk**: Yeşil (#2E7D32)
- **Aksan Renk**: Turuncu (#FF9800)
- **Font**: Poppins

## 🔧 Teknolojiler

- **Framework**: Flutter
- **Dil**: Dart
- **Backend**: Firebase
  - Authentication
  - Cloud Firestore
  - Cloud Storage
- **State Management**: Provider
- **Harita**: Google Maps
- **Resim**: Cached Network Image
- **Animasyonlar**: Flutter Animate

## 📱 Ekran Görüntüleri

### Ana Ekranlar
- Splash Screen
- Giriş / Kayıt
- Ana Sayfa (Ürün Listesi)
- Chat Listesi
- Profil

### Özellikler
- Ürün Detayı
- İlan Ekleme
- Chat Ekranı
- Filtreleme

## 🔐 Güvenlik

- Firebase Authentication ile güvenli giriş
- E-posta doğrulama
- Şifre sıfırlama
- Güvenli veri transferi
- Kullanıcı verilerinin korunması

## 📊 Performans

- Lazy loading ile hızlı yükleme
- Resim önbellekleme
- Optimize edilmiş veri yapıları
- Minimal ağ kullanımı

## 🚀 Gelecek Özellikler

- [ ] Push bildirimleri
- [ ] Sesli mesajlaşma
- [ ] Video paylaşımı
- [ ] Canlı müzayede
- [ ] Ödeme sistemi entegrasyonu
- [ ] Çoklu dil desteği
- [ ] Dark mode
- [ ] Offline mod

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/AmazingFeature`)
3. Commit yapın (`git commit -m 'Add some AmazingFeature'`)
4. Push yapın (`git push origin feature/AmazingFeature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 📞 İletişim

- **Geliştirici**: [Adınız]
- **E-posta**: [email@example.com]
- **Proje Linki**: [https://github.com/kullanici/tarim-piyasa](https://github.com/kullanici/tarim-piyasa)

## 🙏 Teşekkürler

- Flutter ekibine
- Firebase ekibine
- Tüm açık kaynak katkıda bulunanlara

---

⭐ Bu projeyi beğendiyseniz yıldız vermeyi unutmayın! 