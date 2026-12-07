import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api.dart';

class EditProductPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductPage({
    super.key,
    required this.product,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFAF6);

  Uint8List? imageBytes;
  String? imageName;

  String? oldImage;
  String categoryName = '';

  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadProductData();
  }

  // MENGISI DATA PRODUK LAMA
  void loadProductData() {
    final product = widget.product;

    nameController.text =
        product['name']?.toString() ??
        product['product_name']?.toString() ??
        '';

    priceController.text =
        product['price']?.toString() ?? '';

    stockController.text =
        product['stock']?.toString() ?? '';

    descriptionController.text =
        product['description']?.toString() ?? '';

    oldImage =
        product['image']?.toString() ??
        product['image_url']?.toString();

    categoryName =
        product['categoryName']?.toString() ??
        product['category_name']?.toString() ??
        'No Category';
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // PILIH GAMBAR BARU
  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        showMessage('Ukuran foto maksimal 5 MB');
        return;
      }

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
        imageName = pickedFile.name;
      });
    } catch (e) {
      showMessage('Gagal memilih foto');
    }
  }

  // FORMAT HARGA
  String formatPrice(String value) {
    final number = double.tryParse(value) ?? 0;

    return number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  // PESAN
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // UPDATE PRODUCT
  Future<void> updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final productId = int.tryParse(
      widget.product['id']?.toString() ?? '',
    );

    if (productId == null) {
      showMessage('ID produk tidak valid');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final data = {
        'name': nameController.text.trim(),
        'price': priceController.text.trim(),
        'stock': stockController.text.trim(),
        'description': descriptionController.text.trim(),
      };

      final response = await ApiServices.updateImage(
        '/products/$productId',
        data,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        showMessage('Produk berhasil diperbarui');

        Navigator.pop(context, true);
      } else {
        showMessage(
          response is Map
              ? response['message']?.toString() ??
                  'Gagal memperbarui produk'
              : 'Gagal memperbarui produk',
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Terjadi kesalahan saat memperbarui produk');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // INPUT DECORATION
  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFB59A88),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFF0D2BE),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFF0D2BE),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: orange,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  // LABEL
  Widget fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          color: brown,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // PREVIEW GAMBAR
  Widget imageUploadCard() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: orange,
            width: 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageBytes != null)
                Image.memory(
                  imageBytes!,
                  fit: BoxFit.cover,
                )
              else if (oldImage != null && oldImage!.isNotEmpty)
                Image.network(
                  oldImage!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.broken_image_outlined,
                      color: orange,
                      size: 55,
                    );
                  },
                )
              else
                const Icon(
                  Icons.pets,
                  color: orange,
                  size: 55,
                ),

              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: orange,
                    size: 18,
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.black.withOpacity(0.45),
                  child: const Text(
                    'Tap to change product image',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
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

  // KATEGORI TETAP
  Widget categoryField() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F1ED),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE8D8CE),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.category_outlined,
            color: orange,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              categoryName,
              style: const TextStyle(
                color: brown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            Icons.lock_outline,
            color: Color(0xFFAA8874),
            size: 17,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: brown,
            size: 20,
          ),
        ),
        title: const Text(
          'Edit Product',
          style: TextStyle(
            color: brown,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FOTO PRODUK
                  imageUploadCard(),

                  const SizedBox(height: 13),

                  // NAMA PRODUK
                  fieldLabel('Nama Produk'),
                  TextFormField(
                    controller: nameController,
                    decoration: inputDecoration(
                      'Masukkan nama produk',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama produk harus diisi';
                      }

                      if (value.trim().length < 3) {
                        return 'Nama produk minimal 3 karakter';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 13),

                  // KATEGORI
                  fieldLabel('Kategori Produk'),
                  categoryField(),

                  const SizedBox(height: 13),

                  // HARGA DAN STOK
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fieldLabel('Harga'),
                            TextFormField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: inputDecoration('Rp 0'),
                              validator: (value) {
                                final price = double.tryParse(
                                  value ?? '',
                                );

                                if (price == null || price <= 0) {
                                  return 'Harga tidak valid';
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fieldLabel('Stok'),
                            TextFormField(
                              controller: stockController,
                              keyboardType: TextInputType.number,
                              decoration: inputDecoration(
                                'Jumlah stok',
                              ),
                              validator: (value) {
                                final stock = int.tryParse(
                                  value ?? '',
                                );

                                if (stock == null || stock < 0) {
                                  return 'Stok tidak valid';
                                }

                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  // DESKRIPSI
                  fieldLabel('Deskripsi'),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: inputDecoration(
                      'Jelaskan produk...',
                    ),
                  ),

                  const SizedBox(height: 18),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 49,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : updateProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        disabledBackgroundColor:
                            orange.withOpacity(0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
