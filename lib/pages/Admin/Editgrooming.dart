import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api.dart';

class EditGroomingPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const EditGroomingPage({
    super.key,
    required this.service,
  });

  @override
  State<EditGroomingPage> createState() => _EditGroomingPageState();
}

class _EditGroomingPageState extends State<EditGroomingPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFAF6);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _treatmentsController = TextEditingController();
  final _priceController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Uint8List? _imageBytes;
  String? _imageName;

  String _oldImage = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    final service = widget.service;

    _nameController.text = service['name']?.toString() ?? '';
    _descriptionController.text =
        service['description']?.toString() ?? '';
    _treatmentsController.text =
        service['treatments']?.toString() ?? '';
    _priceController.text =
        _formatInitialPrice(service['price']);

    _oldImage = service['image']?.toString() ??
        service['image_url']?.toString() ??
        '';
  }

  String _formatInitialPrice(dynamic value) {
    final price = double.tryParse(value?.toString() ?? '');
    if (price == null) return '';

    return price.toInt().toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _treatmentsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    } catch (e) {
      showMessage('Failed to select image: $e', isError: true);
    }
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> updateGrooming() async {
    if (!_formKey.currentState!.validate()) return;

    final id = int.tryParse(widget.service['id']?.toString() ?? '');

    if (id == null) {
      showMessage('Grooming service ID is invalid.', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiServices.updateImage(
        '/grooming/$id',
        {
          'name': _nameController.text.trim(),
          'description': _descriptionController.text.trim(),
          'treatments': _treatmentsController.text.trim(),
          'price': _priceController.text.trim(),
        },
        imageBytes: _imageBytes,
        imageName: _imageName,
      );

      if (!mounted) return;

      if (response is Map && response['success'] == false) {
        throw Exception(
          response['message'] ?? 'Failed to update grooming service',
        );
      }

      showMessage('Grooming service updated successfully!');

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: brown,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label is required';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
            filled: true,
            fillColor: cream,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFF0E8E2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFF0E8E2),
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
          ),
        ),
      ],
    );
  }

  Widget buildImagePreview() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        height: 190,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFF0E8E2),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: _imageBytes != null
              ? Image.memory(
                  _imageBytes!,
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.cover,
                )
              : _oldImage.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _oldImage,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: orange,
                                size: 45,
                              ),
                            );
                          },
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: brown,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    )
                  : const Center(
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: orange,
                        size: 45,
                      ),
                    ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: brown,
            size: 20,
          ),
        ),
        title: const Text(
          'Edit Grooming Service',
          style: TextStyle(
            color: brown,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Service Image',
              style: TextStyle(
                color: brown,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            buildImagePreview(),

            const SizedBox(height: 23),

            buildTextField(
              label: 'Service Name',
              controller: _nameController,
              hint: 'Enter grooming service name',
            ),

            const SizedBox(height: 18),

            buildTextField(
              label: 'Service Description',
              controller: _descriptionController,
              hint: 'Describe the grooming service',
              maxLines: 4,
            ),

            const SizedBox(height: 18),

            buildTextField(
              label: 'Treatments Included',
              controller: _treatmentsController,
              hint: 'Enter treatments included',
              maxLines: 4,
            ),

            const SizedBox(height: 18),

            buildTextField(
              label: 'Price (Rp)',
              controller: _priceController,
              hint: 'Enter service price',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : updateGrooming,
                style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  disabledBackgroundColor: orange.withOpacity(0.5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
