import 'produk.dart';

// Model representasi item dalam keranjang belanja kasir POS SmartKasir
class CartItem {
  // Objek produk yang dipilih dari katalog
  final Produk produk;

  // Jumlah kuantitas produk yang dibeli
  int kuantiti;

  // Konstruktor CartItem
  CartItem({required this.produk, this.kuantiti = 1});

  // Getter untuk menghitung subtotal harga produk
  double get subtotal => produk.hargaJual * kuantiti;

  // Menambah kuantitas dengan batas maksimal sesuai stok produk
  bool tambahKuantiti() {
    if (kuantiti < produk.stok) {
      kuantiti++;
      return true;
    }
    return false;
  }

  // Mengurangi kuantitas dengan batas minimal 1
  bool kurangiKuantiti() {
    if (kuantiti > 1) {
      kuantiti--;
      return true;
    }
    return false;
  }
}
