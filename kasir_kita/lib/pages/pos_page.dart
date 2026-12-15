import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';
import '../utils/currency.dart';
import 'scanner_page.dart';

class POSPage extends StatefulWidget {
  const POSPage({super.key});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  final List<CartItem> cart = [];

  double get totalTransaction =>
      cart.fold(0.0, (sum, item) => sum + item.subtotal);

  int get totalQuantity => cart.fold(0, (sum, item) => sum + item.quantity);

  Future<void> _openScanner() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );
    if (code != null && mounted) _processCode(code);
  }

  // Tugas 1: jika produk sudah ada di keranjang, tambah jumlahnya.
  void _addToCart(Product product) {
    final index = cart.indexWhere((i) => i.product.code == product.code);
    setState(() {
      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(product: product));
      }
    });
  }

  void _processCode(String code) {
    final cleanCode = code.trim();
    final product =
        storeProducts.where((p) => p.code == cleanCode).firstOrNull;

    if (product == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Produk Tidak Dikenal'),
          content: Text("Kode barang '$cleanCode' tidak ada di database."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    _addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Berhasil menambah: ${product.name}')),
    );
  }

  // Tambahan: input kode manual (berguna jika kamera tidak tersedia).
  Future<void> _enterCodeManually() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Masukkan Kode Manual'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Kode barang',
            hintText: 'BRG-001',
          ),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (code != null && code.trim().isNotEmpty && mounted) {
      _processCode(code);
    }
  }

  // Tugas 2: konfirmasi pembayaran.
  Future<void> _pay() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Text(
            'Total belanja ${currency.format(totalTransaction)}. Proses pembayaran?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      setState(cart.clear);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi Berhasil!')),
      );
    }
  }

  // Dialog konfirmasi umum (Batal / aksi).
  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  // SnackBar dengan tombol BATAL. clearSnackBars() menghapus SnackBar lama
  // seketika, sehingga yang baru langsung tampil (tidak antre).
  void _showUndoSnackBar(String message, VoidCallback onUndo) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        persist: false, // hapus baris ini jika muncul error "persist"
        action: SnackBarAction(label: 'BATAL', onPressed: onUndo),
      ),
    );
  }

  // Tugas 3: hapus satu item (dipanggil setelah konfirmasi geser).
  void _removeAt(int index) {
    final removed = cart[index];
    setState(() => cart.removeAt(index));
    _showUndoSnackBar('${removed.product.name} dihapus', () {
      setState(() {
        final at = index > cart.length ? cart.length : index;
        cart.insert(at, removed);
      });
    });
  }

  // Kosongkan seluruh keranjang, dengan konfirmasi dan opsi BATAL.
  Future<void> _clearCart() async {
    final ok = await _confirm(
      title: 'Kosongkan keranjang?',
      message: 'Semua barang ($totalQuantity) akan dihapus dari keranjang.',
      confirmLabel: 'Kosongkan',
    );
    if (!ok || !mounted) return;
    final backup = List<CartItem>.of(cart);
    setState(cart.clear);
    _showUndoSnackBar('Keranjang dikosongkan', () {
      setState(() {
        cart
          ..clear()
          ..addAll(backup);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KasirKita'),
        actions: [
          IconButton(
            tooltip: 'Masukkan kode manual',
            icon: const Icon(Icons.keyboard),
            onPressed: _enterCodeManually,
          ),
          IconButton(
            tooltip: 'Kosongkan keranjang',
            icon: const Icon(Icons.delete_outline),
            onPressed: cart.isEmpty ? null : _clearCart,
          ),
        ],
      ),
      body: Column(
        children: [
          // Total harga
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: colors.primary,
            child: Column(
              children: [
                Text('Total Transaksi',
                    style: TextStyle(color: colors.onPrimary)),
                Text(
                  currency.format(totalTransaction),
                  style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  '$totalQuantity barang',
                  style: TextStyle(color: colors.onPrimary),
                ),
              ],
            ),
          ),
          // Daftar keranjang
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('Keranjang kosong. Scan produk!'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Dismissible(
                        key: ValueKey(item.product.code),
                        direction: DismissDirection.endToStart,
                        // Sebelumnya Colors.red dan Colors.white
                        // -> error dan onError
                        background: Container(
                          color: colors.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: Icon(Icons.delete, color: colors.onError),
                        ),
                        confirmDismiss: (_) => _confirm(
                          title: 'Hapus dari keranjang?',
                          message:
                              'Hapus ${item.product.name} dari keranjang?',
                          confirmLabel: 'Hapus',
                        ),
                        onDismissed: (_) => _removeAt(index),
                        child: ListTile(
                          leading: const Icon(Icons.shopping_bag),
                          // Format: 2x Roti Coklat ... Rp 24.000
                          title: Text('${item.quantity}x ${item.product.name}'),
                          subtitle: Text(
                              '${item.product.code}  |  ${currency.format(item.product.price)} / pcs'),
                          trailing: Text(
                            currency.format(item.subtotal),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // Tugas 2: tombol besar "Bayar Sekarang", nonaktif jika keranjang kosong.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: cart.isEmpty ? null : _pay,
              icon: const Icon(Icons.payments),
              label: const Text('Bayar Sekarang',
                  style: TextStyle(fontSize: 18)),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan Produk'),
      ),
    );
  }
}
