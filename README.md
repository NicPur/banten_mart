# Banten Mart UMKM

Aplikasi marketplace UMKM lokal Banten (Flutter) untuk UAS Sistem Mobile — pembeli dapat menjelajah katalog, memesan, dan melacak pesanan; penjual mengelola toko, produk, dan pesanan masuk. Backend memakai Firebase (Auth + Cloud Firestore), keranjang dan cache katalog disimpan lokal di SQLite.

## Fitur

**Pembeli**

- Katalog toko & produk dari Firestore, dengan pencarian (nama/kategori), filter kategori dan rentang harga, serta label jarak GPS (Haversine) dan urutan toko terdekat.
- Detail produk dan detail toko; keranjang multi-toko tersimpan lokal (SQLite) dan tetap bisa dibuka saat offline.
- Checkout menulis satu dokumen `orders` per toko ke Firestore dengan status awal `diproses`; stok divalidasi ulang terhadap data server sebelum pesanan dibuat.
- Riwayat pesanan dengan badge status (`Diproses` / `Siap Diambil` / `Selesai`) yang mengikuti status terbaru dari penjual.

**Penjual**

- Satu toko per akun; CRUD produk penuh (tambah, edit, nonaktifkan, hapus) dengan foto dari kamera/galeri.
- Halaman Pesanan Masuk: ubah status pesanan (`diproses` → `siap_diambil` → `selesai`).
- Edit profil toko (nama, alamat, deskripsi, jam operasional).

**Autentikasi**

- Login/daftar email + kata sandi, dan login Google (`google_sign_in` + Firebase Auth).
- Peran `buyer`/`seller` disimpan di dokumen `users/{uid}`; satu akun satu peran. Untuk akun Google baru, peran dipilih lewat dialog saat pertama kali masuk — akun yang sudah terdaftar langsung masuk dengan peran tersimpan.
- Sesi persisten: splash memeriksa `authStateChanges()` dan mencocokkannya dengan cache `GetStorage`, jadi pengguna tetap masuk setelah aplikasi ditutup.
- Di profil, pengguna dapat membuat kata sandi pertama (akun Google, via `linkWithCredential`) atau mengganti kata sandi (verifikasi ulang + `updatePassword`).

## Teknologi

| Aspek | Paket / teknologi |
|---|---|
| Framework | Flutter (Dart `^3.13.2`), Material 3 |
| State management & navigasi | GetX (`GetxController`, `Binding`, `GetPage`) |
| Backend | Firebase Auth, Cloud Firestore (`firebase_core`, `firebase_auth`, `cloud_firestore`) |
| Penyimpanan lokal | SQLite via `sqflite` (`pasar_banten.db`): cache katalog + keranjang; sesi via `get_storage` |
| Fitur perangkat | GPS (`geolocator`), kamera/galeri (`image_picker`) |
| Lainnya | `google_sign_in`, `flutter_animate` |

## Cara Menjalankan

Prasyarat: Flutter SDK stable, Android SDK dengan `minSdk 24`, dan proyek Firebase yang sudah dikonfigurasi (`lib/firebase_options.dart` + `android/app/google-services.json` sudah ada di repo). Provider **Email/Password** dan **Google** harus aktif di Firebase Console → Authentication, dan untuk login Google, fingerprint SHA-1/SHA-256 aplikasi Android harus terdaftar (OAuth client Android + Web client ID).

```bash
flutter pub get
flutter run                       # emulator/perangkat Android
flutter build apk --release       # APK release
flutter analyze
flutter test
```

## Struktur Proyek

```
banten_mart/
├── lib/
│   └── app/
│       ├── bindings/     # auth, catalog, cart, seller
│       ├── controllers/  # auth, catalog, cart, order, seller
│       ├── models/       # user, shop, product, order
│       ├── routes/       # app_routes.dart (18 route), app_pages.dart
│       ├── services/     # auth_service, buyer_firestore_service, seller_firestore_service, sqlite_service, image_service, location_service
│       └── views/
│           ├── pages/    # 18 halaman (splash s.d. shop_edit)
│           └── widgets/  # list_state_view, product_card, motion
└── test/                 # 28 test: auth, buyer, seller, cart, search, motion
```

Arsitektur mengikuti pola model–controller–view–service: view hanya menampilkan UI dan memanggil controller; akses Firestore/SQLite/GPS/kamera terpusat di `services/`, sehingga widget tidak memuat logika bisnis.

## Data

Koleksi Firestore: `users/{uid}` (peran, nama, email), `shops/{shopId}` (milik `sellerUid`), `products/{productId}` (`shopId`, `isActive`), `orders/{orderId}` (`buyerUid`, `shopId`, `items`, `total`, `status`, `createdAt`).

SQLite (`pasar_banten.db`) menyimpan `cached_shops`/`cached_products` sebagai cache katalog — hasil muat Firestore disinkronkan ke sana agar validasi stok keranjang dan fallback offline tetap jalan bila jaringan gagal — serta `cart_items` untuk keranjang lokal. Checkout adalah pengecualian yang memang butuh koneksi karena menulis ke Firestore dan memvalidasi ulang stok/harga terhadap dokumen produk asli.

## Catatan Batasan Demo

> [!NOTE]
> Foto produk disimpan sebagai Base64 (data URI) pada field `imagePath` di Firestore, bukan Firebase Storage.

> [!WARNING]
> File `firestore.rules`/`storage.rules` belum ada di repo; akses saat ini mengikuti rules yang diatur di Firebase Console.

Tema visual: latar `#FFFCF6`, aksen `#125EAD`, animasi lembut `flutter_animate`, dan keadaan loading (shimmer)/kosong/gagal + tombol coba lagi di setiap daftar.

## Verifikasi

```bash
flutter analyze   # bersih (1 info lint lama: prefer_initializing_formals)
flutter test      # 28 test lulus
```
