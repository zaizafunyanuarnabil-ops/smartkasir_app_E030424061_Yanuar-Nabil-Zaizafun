// Model entitas Transaksi Induk dan Rincian Detail Transaksi SmartKasir

// 1. MODEL TRANSAKSI INDUK (MASTER TRANSACTION)
class Transaksi {
  // ID unik transaksi (auto-increment di SQLite)
  final int? id;

  // Nomor faktur resmi
  final String nomorFaktur;

  // Waktu pencatatan transaksi format ISO 8601
  final String tanggalTransaksi;

  // ID staf kasir yang melayani
  final int idKaryawan;

  // ID pelanggan (opsional / nullable)
  final int? idPelanggan;

  // Total kuantitas seluruh item yang dibeli
  final int totalItem;

  // Total nominal belanja
  final double totalBelanja;

  // Nominal pembayaran yang diterima
  final double nominalBayar;

  // Nominal uang kembalian
  final double nominalKembali;

  // Metode pembayaran: TUNAI, QRIS, atau TRANSFER
  final String metodePembayaran;

  // Status transaksi: SELESAI atau BATAL
  final String statusTransaksi;

  // Nama kasir dan pelanggan untuk tampilan riwayat transaksi
  final String? namaKaryawan;
  final String? namaPelanggan;

  // Konstruktor Transaksi
  const Transaksi({
    this.id,
    required this.nomorFaktur,
    required this.tanggalTransaksi,
    required this.idKaryawan,
    this.idPelanggan,
    required this.totalItem,
    required this.totalBelanja,
    required this.nominalBayar,
    required this.nominalKembali,
    required this.metodePembayaran,
    this.statusTransaksi = 'SELESAI',
    this.namaKaryawan,
    this.namaPelanggan,
  });

  // Mengonversi objek Transaksi menjadi Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomor_faktur': nomorFaktur,
      'tanggal_transaksi': tanggalTransaksi,
      'id_karyawan': idKaryawan,
      'id_pelanggan': idPelanggan,
      'total_item': totalItem,
      'total_belanja': totalBelanja,
      'nominal_bayar': nominalBayar,
      'nominal_kembali': nominalKembali,
      'metode_pembayaran': metodePembayaran,
      'status_transaksi': statusTransaksi,
    };
  }

  // Mengonversi Map hasil SELECT SQLite menjadi objek Transaksi
  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'] as int?,
      nomorFaktur: map['nomor_faktur'] as String,
      tanggalTransaksi: map['tanggal_transaksi'] as String,
      idKaryawan: map['id_karyawan'] as int,
      idPelanggan: map['id_pelanggan'] as int?,
      totalItem: map['total_item'] as int,
      totalBelanja: (map['total_belanja'] as num).toDouble(),
      nominalBayar: (map['nominal_bayar'] as num).toDouble(),
      nominalKembali: (map['nominal_kembali'] as num).toDouble(),
      metodePembayaran: map['metode_pembayaran'] as String,
      statusTransaksi: map['status_transaksi'] as String? ?? 'SELESAI',
      namaKaryawan: map['nama_karyawan'] as String?,
      namaPelanggan: map['nama_pelanggan'] as String?,
    );
  }
}

// 2. MODEL DETAIL TRANSAKSI (TRANSACTION ITEM DETAILS)
class DetailTransaksi {
  // ID unik baris rincian transaksi
  final int? id;

  // ID transaksi induk
  final int idTransaksi;

  // ID produk yang dibeli
  final int idProduk;

  // Nama produk saat transaksi terjadi
  final String namaProduk;

  // Harga satuan produk saat transaksi terjadi
  final double hargaSatuan;

  // Jumlah kuantitas barang yang dibeli
  final int jumlahQty;

  // Subtotal (harga satuan * jumlah kuantitas)
  final double subtotal;

  // Konstruktor DetailTransaksi
  const DetailTransaksi({
    this.id,
    required this.idTransaksi,
    required this.idProduk,
    required this.namaProduk,
    required this.hargaSatuan,
    required this.jumlahQty,
    required this.subtotal,
  });

  // Mengonversi objek DetailTransaksi menjadi Map SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_transaksi': idTransaksi,
      'id_produk': idProduk,
      'nama_produk': namaProduk,
      'harga_satuan': hargaSatuan,
      'jumlah_qty': jumlahQty,
      'subtotal': subtotal,
    };
  }

  // Mengonversi Map SQLite menjadi objek DetailTransaksi
  factory DetailTransaksi.fromMap(Map<String, dynamic> map) {
    return DetailTransaksi(
      id: map['id'] as int?,
      idTransaksi: map['id_transaksi'] as int,
      idProduk: map['id_produk'] as int,
      namaProduk: map['nama_produk'] as String,
      hargaSatuan: (map['harga_satuan'] as num).toDouble(),
      jumlahQty: map['jumlah_qty'] as int,
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }
}
