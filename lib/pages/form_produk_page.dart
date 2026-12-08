import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/produk.dart';
import '../helpers/database_helper.dart';

// Halaman tambah dan edit produk SmartKasir
class FormProdukPage extends StatefulWidget {
  final Produk? produk;

  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();

  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaBeliController = TextEditingController();
  final _hargaJualController = TextEditingController();
  final _stokController = TextEditingController();
  final _diskonController = TextEditingController(text: '0');

  final ImagePicker _imagePicker = ImagePicker();

  String _kategoriTerpilih = 'Makanan';

  final List<String> _kategoriList = ['Makanan', 'Minuman', 'Snack', 'Lainnya'];

  String _gambarUrl =
      'https://images.unsplash.com/photo-1541167760496-1628856ab772?w=500';

  bool _sedangMenyimpan = false;

  bool get _isEditMode => widget.produk != null;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final p = widget.produk!;

      _kodeController.text = p.kodeProduk;
      _namaController.text = p.nama;

      _kategoriTerpilih = _kategoriList.contains(p.kategori)
          ? p.kategori
          : 'Lainnya';

      _hargaBeliController.text = p.hargaBeli.toInt().toString();
      _hargaJualController.text = p.hargaJual.toInt().toString();
      _stokController.text = p.stok.toString();
      _diskonController.text = p.diskonPersen.toString();

      _gambarUrl = p.gambarUrl;
    } else {
      _kodeController.text =
          'PRD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    }
  }

  // Mengambil foto produk dari kamera atau galeri
  Future<void> _ambilFotoProduk(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 480,
        maxHeight: 480,
        imageQuality: 75,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (!mounted) return;

      final b64Str = base64Encode(bytes);

      setState(() {
        _gambarUrl = 'data:image/jpeg;base64,$b64Str';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto produk berhasil diambil!'),
          backgroundColor: Color(0xFF1E3A8A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Menampilkan gambar dari URL atau Base64
  Widget _buildPreviewGambar() {
    if (_gambarUrl.startsWith('data:image')) {
      try {
        final String base64String = _gambarUrl.split(',').last;
        final bytes = base64Decode(base64String);

        return Image.memory(
          bytes,
          width: double.infinity,
          height: 145,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _gambarTidakTersedia();
          },
        );
      } catch (_) {
        return _gambarTidakTersedia();
      }
    }

    if (_gambarUrl.isNotEmpty) {
      return Image.network(
        _gambarUrl,
        width: double.infinity,
        height: 145,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _gambarTidakTersedia();
        },
      );
    }

    return _gambarTidakTersedia();
  }

  Widget _gambarTidakTersedia() {
    return Container(
      width: double.infinity,
      height: 145,
      color: Colors.grey.shade100,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 40,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text('Gambar tidak tersedia', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // Menyimpan atau memperbarui produk
  Future<void> _simpanKeDatabase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final double beli = double.parse(_hargaBeliController.text.trim());

      final double jual = double.parse(_hargaJualController.text.trim());

      final int stok = int.parse(_stokController.text.trim());

      final int diskon = int.tryParse(_diskonController.text.trim()) ?? 0;

      final produkData = Produk(
        id: _isEditMode ? widget.produk!.id : null,
        kodeProduk: _kodeController.text.trim(),
        nama: _namaController.text.trim(),
        kategori: _kategoriTerpilih,
        hargaBeli: beli,
        hargaJual: jual,
        stok: stok,
        gambarUrl: _gambarUrl,
        diskonPersen: diskon,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProduk(produkData);
      } else {
        await DatabaseHelper.instance.insertProduk(produkData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Produk "${produkData.nama}" berhasil diperbarui!'
                : 'Produk "${produkData.nama}" berhasil disimpan!',
          ),
          backgroundColor: const Color(0xFF1E3A8A),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan produk: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangMenyimpan = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _stokController.dispose();
    _diskonController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Data Produk' : 'Tambah Produk Baru'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner informasi
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isEditMode ? Icons.edit_note : Icons.playlist_add_check,
                      color: const Color(0xFF1E3A8A),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isEditMode
                            ? 'Anda sedang mengedit produk: ${widget.produk!.nama}'
                            : 'Pastikan harga jual lebih besar dari harga beli modal.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF1E3A8A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Foto produk
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 18,
                          color: Color(0xFF1E3A8A),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Foto Visual Produk',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _buildPreviewGambar(),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.photo_camera, size: 18),
                            label: const Text(
                              'Kamera',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1E3A8A),
                              side: const BorderSide(color: Color(0xFF1E3A8A)),
                            ),
                            onPressed: _sedangMenyimpan
                                ? null
                                : () => _ambilFotoProduk(ImageSource.camera),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 18,
                            ),
                            label: const Text(
                              'Galeri Foto',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _sedangMenyimpan
                                ? null
                                : () => _ambilFotoProduk(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Kode produk
              TextFormField(
                controller: _kodeController,
                readOnly: _isEditMode,
                decoration: InputDecoration(
                  labelText: 'Kode SKU Produk',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: _isEditMode ? Colors.grey.shade100 : Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kode wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Nama produk
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Produk Barang',
                  prefixIcon: const Icon(Icons.shopping_bag_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama barang tidak boleh kosong';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Kategori
              DropdownButtonFormField<String>(
                initialValue: _kategoriTerpilih,
                decoration: InputDecoration(
                  labelText: 'Kelompok Kategori',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _kategoriList.map((kat) {
                  return DropdownMenuItem<String>(value: kat, child: Text(kat));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _kategoriTerpilih = val;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              // Harga beli dan harga jual
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hargaBeliController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Harga Modal (Rp)',
                        prefixIcon: const Icon(Icons.monetization_on_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Wajib diisi';
                        }

                        final beli = double.tryParse(val);

                        if (beli == null || beli <= 0) {
                          return 'Harus > 0';
                        }

                        return null;
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: TextFormField(
                      controller: _hargaJualController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Harga Jual (Rp)',
                        prefixIcon: const Icon(Icons.price_check),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Wajib diisi';
                        }

                        final jual = double.tryParse(val) ?? 0;
                        final beli =
                            double.tryParse(_hargaBeliController.text) ?? 0;

                        if (jual <= 0) {
                          return 'Harus > 0';
                        }

                        if (jual <= beli) {
                          return 'Harus > Modal';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Stok dan diskon
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stokController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Stok Fisik',
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Stok wajib diisi';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: TextFormField(
                      controller: _diskonController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Diskon (%)',
                        prefixIcon: const Icon(Icons.discount_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) {
                        final d = int.tryParse(val ?? '0') ?? 0;

                        if (d < 0 || d > 100) {
                          return 'Isi 0 - 100%';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Tombol simpan
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _sedangMenyimpan ? null : _simpanKeDatabase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          _isEditMode
                              ? Icons.check_circle_outline
                              : Icons.save_outlined,
                        ),
                  label: Text(
                    _isEditMode
                        ? 'PERBARUI DATA PRODUK'
                        : 'SIMPAN PRODUK KE DATABASE',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
