import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/product_model.dart';
import '../utils/currency.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Produk (Untuk Scan)')),
      body: ListView.builder(
        itemCount: storeProducts.length,
        itemBuilder: (context, index) {
          final product = storeProducts[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  // SENGAJA tetap putih: QR butuh kontras hitam di atas putih
                  // agar terbaca kamera, termasuk di mode gelap. Padding
                  // memberi ruang kosong (quiet zone) di sekeliling QR.
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: QrImageView(
                      data: product.code,
                      size: 100,
                      version: QrVersions.auto,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        // Sebelumnya Colors.grey -> onSurfaceVariant
                        Text(product.code,
                            style: TextStyle(color: colors.onSurfaceVariant)),
                        // Sebelumnya Colors.green -> primary
                        Text(currency.format(product.price),
                            style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
