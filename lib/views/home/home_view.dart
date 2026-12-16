import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog UMKM Banten')),
      body: const Center(
        child: Text('Halaman Katalog Produk UMKM Lokal Banten'),
      ),
    );
  }
}