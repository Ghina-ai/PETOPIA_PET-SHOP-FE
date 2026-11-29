import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api.dart';

class TambahHewanPage extends StatefulWidget {
  const TambahHewanPage({super.key});

  @override
  State<TambahHewanPage> createState() => _TambahHewanPageState();
}

class _TambahHewanPageState extends State<TambahHewanPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final typeController = TextEditingController();
  final breedController = TextEditingController();
  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final notesController = TextEditingController();

  final Color orange = const Color(0xFFF28C52);
  final Color brown = const Color(0xFF754326);
  final Color cream = const Color.fromARGB(255, 255, 255, 255);

  String? selectedGender;

  Uint8List? imageBytes;
  String? imageName;

  bool isLoading = false;

  Future<void> pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Photo Source',
                style: TextStyle(
                  color: brown,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: orange),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  selectImage(ImageSource.camera);
                },
              ),

              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: orange),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  selectImage(ImageSource.gallery);
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<void> selectImage(ImageSource source) async {
    try {
      final picker = ImagePicker();

      final picked = await picker.pickImage(source: source, imageQuality: 80);

      if (picked == null) return;

      final bytes = await picked.readAsBytes();

      setState(() {
        imageBytes = bytes;
        imageName = picked.name;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select photo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> savePet() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your pet gender')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final data = {
        'name': nameController.text.trim(),
        'type': typeController.text.trim(),
        'breed': breedController.text.trim(),
        'gender': selectedGender!,
        'age': ageController.text.trim(),
        'weight': weightController.text.trim(),
        'notes': notesController.text.trim(),
      };

      dynamic response;

      if (imageBytes != null && imageName != null) {
        response = await ApiServices.uploadImage(
          '/pets',
          data,
          imageBytes!,
          imageName!,
        );
      } else {
        response = await ApiServices.post('/pets', data);
      }

      if (!mounted) return;

      if (response is Map && response['success'] == true) {
      nameController.clear();
      typeController.clear();
      breedController.clear();
      ageController.clear();
      weightController.clear();
      notesController.clear();

      setState(() {
        selectedGender = null;
        imageBytes = null;
        imageName = null;
      });

      _formKey.currentState!.reset();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pet successfully added!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      throw Exception('Failed to save pet data');
    }
     
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save pet: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: orange),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: orange),
            ),
          ),
          hint: Text(hint, style: const TextStyle(fontSize: 13)),
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    typeController.dispose();
    breedController.dispose();
    ageController.dispose();
    weightController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Add Pet',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: IconThemeData(color: brown),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: imageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.memory(
                              imageBytes!,
                              width: double.infinity,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                color: orange,
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Upload Pet Photo',
                                style: TextStyle(
                                  color: brown,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              buildField(
                label: 'Pet Name',
                controller: nameController,
                hint: 'Enter your pet name',
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  if (value.trim().length > 100) {
                    return 'Name cannot exceed 100 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              buildField(
                label: 'Pet Type',
                controller: typeController,
                hint: 'Example: Cat, Dog, Rabbit',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your pet type';
                  }
                  if (value.trim().length > 50) {
                    return 'Pet type cannot exceed 50 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              buildField(
                label: 'Breed',
                controller: breedController,
                hint: 'Example: Persian, Golden Retriever',
              ),

              const SizedBox(height: 18),

              buildDropdown(
                label: 'Gender',
                value: selectedGender,
                items: const ['male', 'female'],
                hint: 'Select gender',
                onChanged: (value) {
                  setState(() => selectedGender = value);
                },
              ),

              const SizedBox(height: 18),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: buildField(
                      label: 'Age (years)',
                      controller: ageController,
                      hint: 'Example: 2',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }

                        final age = int.tryParse(value.trim());

                        if (age == null || age < 0) {
                          return 'Invalid age';
                        }

                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: buildField(
                      label: 'Weight (kg)',
                      controller: weightController,
                      hint: 'Example: 4.5',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }

                        final weight = double.tryParse(value.trim());

                        if (weight == null || weight <= 0) {
                          return 'Invalid weight';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              buildField(
                label: 'Additional Notes',
                controller: notesController,
                hint: 'Add any additional information...',
                maxLines: 3,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : savePet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save Pet',
                          style: TextStyle(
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
