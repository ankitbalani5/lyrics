import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class AddBhajanPage extends StatefulWidget {
  const AddBhajanPage({super.key});

  @override
  State<AddBhajanPage> createState() =>
      _AddBhajanPageState();
}

class _AddBhajanPageState
    extends State<AddBhajanPage> {

  final nameController =
  TextEditingController();

  final hindiNameController =
  TextEditingController();

  final singerController =
  TextEditingController();

  final godCategoryController =
  TextEditingController();

  final festivalCategoryController =
  TextEditingController();

  final bhajanController =
  TextEditingController();

  File? selectedImage;

  bool isLoading = false;

  // CAMERA OCR
  Future<void> pickFromCamera() async {

    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image == null) return;

    selectedImage = File(image.path);

    setState(() {});

    await extractTextFromSingleImage(
      File(image.path),
    );
  }

  // GALLERY OCR MULTIPLE
  Future<void> pickMultipleImages() async {

    final picker = ImagePicker();

    final images =
    await picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images.isEmpty) return;

    if (images.length > 4) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Maximum 4 images allowed',
          ),
        ),
      );

      return;
    }

    selectedImage = File(images.first.path);

    setState(() {});

    String finalText = '';

    for (XFile image in images) {

      final text =
      await extractText(File(image.path));

      finalText += '\n$text';
    }

    bhajanController.text = finalText;
  }

  // OCR
  Future<void> extractTextFromSingleImage(
      File file,
      ) async {

    final text = await extractText(file);

    bhajanController.text = text;
  }

  Future<String> extractText(
      File file,
      ) async {

    final inputImage =
    InputImage.fromFile(file);

    final textRecognizer =
    TextRecognizer(
      script: TextRecognitionScript.devanagiri,
    );

    final RecognizedText recognizedText =
    await textRecognizer.processImage(
      inputImage,
    );

    await textRecognizer.close();

    return recognizedText.text;
  }

  // UPLOAD IMAGE
  Future<String> uploadImage(
      File image,
      ) async {

    final fileName =
    DateTime.now()
        .millisecondsSinceEpoch
        .toString();

    final ref = FirebaseStorage.instance
        .ref()
        .child('bhajans/$fileName.jpg');

    await ref.putFile(image);

    return await ref.getDownloadURL();
  }

  // SAVE DATA
  Future<void> saveBhajan() async {

    if (selectedImage == null) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Please select image',
          ),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final imageUrl =
      await uploadImage(selectedImage!);

      await FirebaseFirestore.instance
          .collection('bhajans')
          .add({

        'name':
        nameController.text.trim(),

        'hindiName':
        hindiNameController.text.trim(),

        'singer':
        singerController.text.trim(),

        'godCategory':
        godCategoryController.text
            .trim()
            .toLowerCase(),

        'festivalCategory':
        festivalCategoryController
            .text
            .trim()
            .toLowerCase(),

        'image': imageUrl,

        'bhajan':
        bhajanController.text.trim(),

        'createdAt':
        Timestamp.now(),
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text('Bhajan Added'),
        ),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    }

    setState(() {
      isLoading = false;
    });
  }

  Widget textField({
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {

    return Padding(
      padding:
      const EdgeInsets.only(bottom: 15),
      child: TextFormField(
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
          Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Add Bhajan',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            if (selectedImage != null)
              ClipRRect(
                borderRadius:
                BorderRadius.circular(15),
                child: Image.file(
                  selectedImage!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton(
                    onPressed: pickFromCamera,
                    child: const Text(
                      'Camera OCR',
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    onPressed:
                    pickMultipleImages,
                    child: const Text(
                      'Gallery OCR',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            textField(
              hint: 'English Name',
              controller: nameController,
            ),

            textField(
              hint: 'Hindi Name',
              controller:
              hindiNameController,
            ),

            textField(
              hint: 'Singer',
              controller:
              singerController,
            ),

            textField(
              hint: 'God Category',
              controller:
              godCategoryController,
            ),

            textField(
              hint:
              'Festival Category (Optional)',
              controller:
              festivalCategoryController,
            ),

            textField(
              hint: 'Bhajan Lyrics',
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
                isLoading
                    ? null
                    : saveBhajan,

                child:
                isLoading
                    ? const CircularProgressIndicator()
                    : const Text(
                  'Save Bhajan',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}