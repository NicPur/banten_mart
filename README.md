# Pasar Banten — Frontend Android (Flutter)

Frontend Android aplikasi marketplace UMKM lokal Banten untuk UAS Sistem Mobile.
Flutter + Dart, state management GetX, data lokal SQLite (sqflite), GPS (geolocator),
foto produk (image_picker). Tahap ini frontend demo — Firebase Auth/Firestore/Storage
diintegrasikan pada tahap berikutnya.

## Cara Menjalankan

```bash
# Dari folder FE
flutter pub get
flutter run          # di emulator/perangkat Android
flutter build apk --debug    # APK debug
flutter build apk --release  # APK release (perlu signing config dulu)
flutter analyze
flutter test
```

Prasyarat:
- Flutter SDK (stable, minimal versi yang terpasang saat ini: 3.47.x)
- Android SDK dengan minSdk 24 (sudah dikonfigurasi di android/app/build.gradle.kts)
- Emulator atau perangkat Android untuk `flutter run`

## Akun Demo

Kerangka login memakai akun demo lokal (tanpa kata sandi sungguhan):

| Peran   | Email Demo    | Catatan                         |
|---------|---------------|---------------------------------|
| Pembeli | budi@demo.id  | Buka shell pembeli              |
| Penjual | siti@demo.id  | Buka shell penjual              |

Kata sandi demo apa pun yang tidak kosong akan diterima (simulasi).
Data katalog/produk/seed juga demo — diberi penanda "Data demo".

## Struktur Folder (sesuai PRD)

```
lib/
  app/
    routes/      app_routes.dart, app_pages.dart
    bindings/    auth_binding.dart, catalog_binding.dart, cart_binding.dart, seller_binding.dart
    controllers/ auth_controller.dart, catalog_controller.dart, cart_controller.dart,
                 order_controller.dart, seller_controller.dart
    views/
      pages/     splash, login, register, buyer_shell, seller_shell, search,
                 shop_detail, product_detail, cart, checkout, order_success,
                 history, profile, seller_products, product_edit
      widgets/   list_state_view.dart, product_card.dart
    models/      user_model.dart, shop_model.dart, product_model.dart, order_model.dart
    services/    auth_service.dart, sqlite_service.dart, image_service.dart,
                 location_service.dart
  main.dart
```

## Alur yang Bisa Didemokan

1. **Katalog & pencarian** — tamu membuka katalog, cari nama produk/toko/kategori,
   filter kategori + rentang harga. Detail produk (harga, stok, toko), detail toko
   (alamat, jarak GPS bila izin diberikan).
2. **Keranjang multi-toko** — tambah/kurang/hapus item, grup per toko, total Rupiah
   bulat, keranjang tamu persisten via SQLite.
3. **Masuk & checkout simulasi** — jalur pembeli/penjual/tamu, checkout ongkir Rp0
   (ambil sendiri), "Bayar simulasi" → satu pesanan per toko dengan status selesai,
   halaman sukses + riwayat pesanan.
4. **Alur penjual** — 1 toko per penjual, CRUD produk (tambah/edit/nonaktif/hapus),
   form memvalidasi nama, harga>0, stok≥0, kategori, 1 foto (kamera/galeri lokal).
5. **Navigasi** — shell pembeli (Beranda–Cari–Keranjang–Riwayat–Profil),
   shell penjual (Beranda–Produk Saya–Tambah–Profil). Kondisi loading/kosong/gagal
   + retry tersedia di setiap daftar.

## Tema Visual

- Latar `#FFFCF6`, aksen utama `#125EAD`, teks utama `#132C4A`,
  teks sekunder `#486078`, pemisah `#DCE7F1`.
- Gradasi `#C1E2FF → #DDECFF → #FFF8E8` untuk sorotan beranda, kartu sambutan,
  dan konfirmasi checkout.
- Animasi: flutter_animate (fade/scale lembut), AnimatedSwitcher untuk jumlah &
  progress, shimmer saat loading.

## Bagian yang Masih Simulasi (belum terverifikasi di perangkat)

- Build APK: `flutter analyze` dan `flutter test` lulus. `flutter build apk --release`
  belum berhasil (error Gradle `copyJniLibs` pada lingkungan ini — build debug juga
  belum dijalankan). Verifikasi build APK di mesin yang punya Android SDK lengkap.
- Sesi login, keranjang, dan sesi penjual memakai GetStorage + SQLite lokal
  (demo) — belum memakai Firebase Auth/Firestore/Storage.
- GPS: fallback "izin ditolak" ditangani, tetapi urutan jarak terverifikasi hanya
  secara logika (Haversine) — belum diuji di perangkat nyata.
- Foto produk disimpan sebagai path lokal via image_picker — belum upload ke
  Firebase Storage.

## Catatan

- Proyek disimpan langsung di `C:\Sem5\Sistem Mobile\UAS\FE` (tidak bersarang).
- Desain acuan: `C:\Users\Fawwaz_Akira\Documents\Codex\2026-12-16\c\outputs\Pasar Banten.figcraft`
  (tidak dibaca ulang; panduan visual diambil dari PRD + prompt).
- Untuk push ke GitHub: init repo di folder FE, tambah .gitignore Flutter standar,
  commit & push.
