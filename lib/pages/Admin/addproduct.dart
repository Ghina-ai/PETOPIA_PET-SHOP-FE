import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  final Color orange = const Color(0xFFF28C52);
  final Color brown = const Color(0xFF754326);
  final Color cream = const Color.fromARGB(255, 255, 255, 255);

  Uint8List? imageBytes;
  String? imageName;

  List<Map<String, dynamic>> categories = [];
  int? selectedCategory;

  bool isLoadingCategories = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // GET CATEGORIES
  Future<void> fetchCategories() async {
    try {
      final response = await ApiServices.get('/categories');

      if (response is Map && response['success'] == true) {
        final categoryData = response['data'];

        final List<dynamic> categoryList = categoryData is List
            ? categoryData
            : categoryData is Map
                ? categoryData['categories'] ?? []
                : [];

        if (!mounted) return;

        setState(() {
          categories = categoryList
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoadingCategories = false;
        });
      } else {
        throw Exception('Gagal mengambil kategori');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCategories = false;
      });

      showMessage('Gagal mengambil kategori');
    }
  }

  // PICK IMAGE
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

  // FORMAT PRICE
  String formatPrice(String value) {
    final number = double.tryParse(value) ?? 0;

    return number.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }

  // SHOW MESSAGE
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // SUBMIT PRODUCT
  Future<void> submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (imageBytes == null) {
      showMessage('Silakan pilih foto produk terlebih dahulu');
      return;
    }

    if (selectedCategory == null) {
      showMessage('Silakan pilih kategori produk');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final data = {
        'name': nameController.text.trim(),
        'categoryId': selectedCategory.toString(),
        'price': priceController.text.trim(),
        'stock': stockController.text.trim(),
        'description': descriptionController.text.trim(),
      };

      final response = await ApiServices.uploadImage(
        '/products',
        data,
        imageBytes!,
        imageName!,
      );

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
        showMessage('Produk berhasil ditambahkan');

        Navigator.pop(context, true);
      } else {
        showMessage(
          response is Map
              ? response['message']?.toString() ?? 'Gagal menambahkan produk'
              : 'Gagal menambahkan produk',
        );
      }
    } catch (e) {
      showMessage('Terjadi kesalahan saat menambahkan produk');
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
        borderSide: const BorderSide(color: Color(0xFFF0D2BE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFF0D2BE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: orange, width: 1.5),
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
        style: TextStyle(
          color: brown,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // IMAGE UPLOAD CARD
  Widget imageUploadCard() {
    return GestureDetector(
      onTap: pickImage,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: orange,
          radius: 18,
        ),
        child: Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            borderRadius: BorderRadius.circular(18),
          ),
          child: imageBytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        imageBytes!,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 17,
                            color: orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Unggah foto produk',
                      style: TextStyle(
                        color: brown,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Ketuk untuk pilih dari galeri',
                      style: TextStyle(
                        color: Color(0xFFAA8874),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: brown,
            size: 20,
          ),
        ),
        title: Text(
          'Add Product',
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
                    decoration: inputDecoration('Masukkan nama produk'),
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
                  fieldLabel('Kategori'),
                  DropdownButtonFormField<int>(
                    value: selectedCategory,
                    isExpanded: true,
                    decoration: inputDecoration('Pilih kategori produk'),
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: brown,
                    ),
                    items: categories.map((category) {
                      final id = int.tryParse(
                        category['id'].toString(),
                      );

                      return DropdownMenuItem<int>(
                        value: id,
                        child: Text(
                          category['name']?.toString() ?? '',
                          style: TextStyle(
                            color: brown,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }).where((item) => item.value != null).toList(),
                    onChanged: isLoadingCategories
                        ? null
                        : (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Pilih kategori produk';
                      }
                      return null;
                    },
                    hint: Text(
                      isLoadingCategories
                          ? 'Memuat kategori...'
                          : categories.isEmpty
                              ? 'Kategori belum tersedia'
                              : 'Pilih kategori produk',
                      style: const TextStyle(
                        color: Color(0xFFB59A88),
                        fontSize: 13,
                      ),
                    ),
                  ),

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
                              decoration: inputDecoration('Jumlah stok'),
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
                    decoration: inputDecoration('Jelaskan produk...'),
                  ),

                  const SizedBox(height: 9),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 49,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : submitProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        disabledBackgroundColor: orange.withOpacity(0.6),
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
                              'Simpan Produk',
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

// CUSTOM DASHED BORDER
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;

      while (distance < metric.length) {
        final next = (distance + 7).clamp(0.0, metric.length);

        canvas.drawPath(
          metric.extractPath(distance, next),
          paint,
        );

        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}
