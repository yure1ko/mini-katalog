# Mini Katalog - Maison Éclat

Flutter eğitimi kapsamında geliştirilmiş **Mini Katalog Uygulaması**.
Kurgusal bir lüks makyaj markasının (Maison Éclat) kataloğudur. Ürünler yerel
bir JSON dosyasından (API simülasyonu) okunur; ürün listesi, ürün detayı ve
alışveriş çantası ekranları bulunur. Arayüz tamamen Türkçedir.

## Özellikler

- 8 kategori, 28 ürün: Dudak, Göz, Yüz, Yanak, Tırnak, Fırça, Parfüm, Cilt Bakımı
- Ana sayfa: başlık, arama, banner, kategori filtresi, GridView ile ürün kartları
- Karanlık / aydınlık mod (ana sayfadaki düğme ile değişir)
- Ürün detay sayfası (Route Arguments ile ürün taşıma), ton (shade) seçimi
- Alışveriş çantası: ürün ekleme / silme, adet artırma-azaltma (− 1 +), toplam / sipariş simülasyonu
- Named routes ile sayfa geçişleri
- Model sınıfı (`fromJson` / `toJson`) ve `GridView.builder` / `ListView.builder`
- Basit state güncelleme (`setState`, `ChangeNotifier` + `ListenableBuilder`, `ValueNotifier`)
- Ekstra paket yok, sadece `material.dart`
- Özel font: Lora (OFL lisanslı, `assets/fonts` içinde, paket değil asset olarak)

## Kullanılan Flutter Sürümü

Flutter 3.50.3 (stable), Dart SDK >= 3.14.3
- Ek Bilgi: Eğer sürüm sıkıntısı yaşanıyor ise Android Studio üzerinden > More Actions > SDK Manager > SDK Tools (Show package details'e tıklayın) > NDK Versiyon: 28.2.13676358 indirilebilir. Ayriyetten aynı ekrandan Android SDK Command-line Tools(latest) indirilebilinir.

## Gereksinimler

- Flutter SDK ve Dart SDK
- Visual Studio Code
- Android Studio (emülatör için)
- Android Emülatör veya fiziksel Android cihaz

## Çalıştırma Adımları

Projeyi bilgisayarınıza indirin veya klonlayın, ardından proje klasöründe:

```bash
flutter create .        # android/ klasörünü oluşturur (ilk seferde)
flutter pub get
flutter run             # emülatör veya fiziksel cihaz açıkken
```

### Emülatörden çalıştırmak için

```bash
flutter emulators
flutter emulators --launch Medium_Phone_API_37.0
flutter run -d emulator-5554
```

`flutter emulators` komutu, bilgisayarınızdaki emülatörlerin kimliklerini (id) listeler. `Medium_Phone_API_37.0` yerine kendi emülatörünüzün kimliğini yazın. Emülatör açıldıktan sonra `flutter devices` komutuyla cihaz adını (örneğin `emulator-5554`) kontrol edebilirsiniz.

## Klasör Yapısı

```
lib/
  main.dart               # MaterialApp, tema modu, named routes
  models/product.dart     # Ürün ve ton modeli
  data/cart_store.dart    # Çanta durumu
  screens/
    home_screen.dart      # Ana sayfa + GridView + filtre
    detail_screen.dart    # Ürün detayı
    cart_screen.dart      # Alışveriş çantası
  theme/app_theme.dart    # Renk paletleri, font stilleri, tema
assets/
  products.json           # Ürün verisi (simülasyon)
  images/                 # Ürün görselleri ve banner
  fonts/                  # Lora font dosyaları
```

## Ekran Görüntüleri

![Ana sayfa](screenshots/home.png)
![Ürün detayı](screenshots/detail.png)
![Çanta](screenshots/cart.png)
![Boş çanta](screenshots/cart_empty.png)
![Karanlık mod](screenshots/dark.png)
