import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lyrics/screens/homePage.dart';

class AddBhajanPage extends StatefulWidget {
  const AddBhajanPage({super.key});

  @override
  State<AddBhajanPage> createState() => _AddBhajanPageState();
}

class _AddBhajanPageState extends State<AddBhajanPage> {
  final _picker = ImagePicker();

  final nameController = TextEditingController();
  final hindiNameController = TextEditingController();
  final singerController = TextEditingController();
  final godCategoryController = TextEditingController();
  final festivalCategoryController = TextEditingController();
  final bhajanController = TextEditingController();

  File? selectedImage;
  bool isLoading = false;

  //---------------------------------
  // CAMERA OCR
  //---------------------------------

  Future<void> pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image == null) return;

      setState(() {
        selectedImage = File(image.path);
      });

      await processSingleImage(File(image.path));
    } catch (e) {
      showError(e);
    }
  }

  //---------------------------------
  // GALLERY OCR
  //---------------------------------

  Future<void> pickFromGallery() async {
    try {
      final List<XFile> images =
      await _picker.pickMultiImage(
        imageQuality: 80,
      );

      if (images.isEmpty) return;

      if (images.length > 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
            Text("Maximum 4 images allowed"),
          ),
        );
        return;
      }

      setState(() {
        selectedImage = File(images.first.path);
      });

      setState(() {
        isLoading = true;
      });

      String finalText = '';

      for (final image in images) {
        final text = await extractText(
          File(image.path),
        );

        finalText += '\n$text';
      }

      bhajanController.text = finalText.trim();
    } catch (e) {
      showError(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  //---------------------------------
  // OCR
  //---------------------------------

  Future<void> processSingleImage(
      File file) async {
    try {
      setState(() {
        isLoading = true;
      });

      final text = await extractText(file);

      bhajanController.text = text;
    } catch (e) {
      showError(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<String> extractText(File file) async {
    final inputImage = InputImage.fromFile(file);

    final textRecognizer = TextRecognizer(
      script: TextRecognitionScript.devanagiri,
    );

    try {
      final RecognizedText recognizedText =
      await textRecognizer.processImage(inputImage);

      return recognizedText.text;
    } catch (e) {
      debugPrint("OCR Error: $e");
      return '';
    } finally {
      await textRecognizer.close();
    }
  }

  //---------------------------------
  // FIREBASE STORAGE
  //---------------------------------

  // Future<String> uploadImage(File image) async {
  //   final fileName = DateTime.now().millisecondsSinceEpoch;
  //
  //   final ref = FirebaseStorage.instance
  //       .ref()
  //       .child('bhajans/$fileName.jpg');
  //
  //   await ref.putFile(image);
  //
  //   return await ref.getDownloadURL();
  // }

  //---------------------------------
  // SAVE BHajan
  //---------------------------------

  Future<void> saveBhajan() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select image"),),
      );
      return;
    }

    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter Bhajan Name"),),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      // final imageUrl = await uploadImage(selectedImage!);

      await FirebaseFirestore.instance
          .collection('bhajans')
          .add({
        'name': nameController.text.trim(),

        'hindiName': hindiNameController.text.trim(),

        'singer': singerController.text.trim(),

        'godCategory': godCategoryController.text.trim().toLowerCase(),

        'festivalCategory': festivalCategoryController.text.trim().toLowerCase(),

        'bhajan': bhajanController.text.trim(),

        // 'image': imageUrl,

        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text("Bhajan Added Successfully"),
        ),
      );

      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const HomePage()), (route) => false,);
      // Navigator.pop(context);
    } catch (e) {
      showError(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  //---------------------------------
  // ERROR
  //---------------------------------

  void showError(dynamic e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(e.toString()),
      ),
    );
  }

  //---------------------------------
  // TEXTFIELD
  //---------------------------------

  Widget buildTextField({
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.white70,
          ),
          filled: true,
          fillColor:
          Colors.white.withOpacity(.1),
          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  //---------------------------------
  // UI
  //---------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Add Bhajan",
          style:
          TextStyle(color: Colors.white),
        ),
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            padding:
            const EdgeInsets.all(20),
            child: Column(
              children: [
                if (selectedImage != null)
                  ClipRRect(
                    borderRadius:
                    BorderRadius.circular(
                        16),
                    child: Image.file(
                      selectedImage!,
                      height: 220,
                      width:
                      double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                        pickFromCamera,
                        child: const Text(
                            "Camera OCR"),
                      ),
                    ),

                    const SizedBox(
                        width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                        pickFromGallery,
                        child: const Text(
                            "Gallery OCR"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                buildTextField(
                  hint: "English Name",
                  controller:
                  nameController,
                ),

                buildTextField(
                  hint: "Hindi Name",
                  controller:
                  hindiNameController,
                ),

                buildTextField(
                  hint: "Singer",
                  controller:
                  singerController,
                ),

                buildTextField(
                  hint: "God Category",
                  controller:
                  godCategoryController,
                ),

                buildTextField(
                  hint:
                  "Festival Category",
                  controller:
                  festivalCategoryController,
                ),

                buildTextField(
                  hint: "Bhajan Lyrics",
                  controller:
                  bhajanController,
                  maxLines: 15,
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed:
                    saveBhajan,
                    child: const Text(
                        "Save Bhajan"),
                  ),
                ),
              ],
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child:
                CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}