import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/photo_note.dart';
import '../service/database_service.dart';

class AddPhotoScreen extends StatefulWidget {
  const AddPhotoScreen({super.key});

  @override
  State<AddPhotoScreen> createState() => _AddPhotoScreenState();
}

class _AddPhotoScreenState extends State<AddPhotoScreen> {
  File? imageFile;
  final TextEditingController captionController = TextEditingController();
  final DatabaseService _db = DatabaseService();
  bool isSaving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  // Kamera yoki galereyadan rasm olish
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked != null) {
        setState(() => imageFile = File(picked.path));
      }
    } catch (e) {
      showError('Rasm olishda xato: $e');
    }
  }

  // Manba tanlash dialogi
  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Rasm manbasi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE3F2FD),
                child: Icon(Icons.camera_alt, color: Colors.blue),
              ),
              title: const Text('Kamera'),
              subtitle: const Text('Yangi rasm olish'),
              onTap: () {
                Navigator.pop(ctx);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF3E5F5),
                child: Icon(Icons.photo_library, color: Colors.purple),
              ),
              title: const Text('Galereya'),
              subtitle: const Text('Mavjud rasmdan tanlash'),
              onTap: () {
                Navigator.pop(ctx);
                pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  //  Saqlash
  Future<void> save() async {
    if (imageFile == null) {
      showError('Iltimos, avval rasm tanlang');
      return;
    }
    if (captionController.text.trim().isEmpty) {
      showError('Iltimos, izoh kiriting');
      return;
    }

    setState(() => isSaving = true);

    try {
      // Rasmni ilovaning doimiy papkasiga ko'chirish
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(appDir.path, fileName);
      await imageFile!.copy(savedPath);

      // SQLite ga saqlash
      final note = PhotoNote(
        imagePath: savedPath,
        caption: captionController.text.trim(),
        createdAt: DateTime.now(),
      );
      await _db.insertNote(note);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Muvaffaqiyatli saqlandi!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      showError('Saqlashda xato: $e');
    } finally {
      setState(() => isSaving = false);
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Yangi yozuv'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          if (isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton.icon(
              onPressed: save,
              icon: const Icon(Icons.save),
              label: const Text('Saqlash'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Rasm ko'rsatish / tanlash maydoni
            GestureDetector(
              onTap: _showPickerOptions,
              child: Container(
                height: 280,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: imageFile != null
                        ? Colors.transparent
                        : Colors.grey.shade300,
                    width: 2,
                    style: imageFile != null
                        ? BorderStyle.none
                        : BorderStyle.solid,
                  ),
                  boxShadow: [
                    if (imageFile != null)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: imageFile != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Image.file(
                        imageFile!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                      // O'zgartirish tugmasi
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: _showPickerOptions,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.edit, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text('O\'zgartir',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                        size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text('Rasm tanlash',
                        style: TextStyle(
                            fontSize: 16, color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    Text('Kamera yoki galereya',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey[400])),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Izoh kiritish
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Izoh',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: captionController,
                    maxLines: 4,
                    maxLength: 300,
                    decoration: const InputDecoration(
                      hintText: 'Bu rasm haqida yozing...',
                      border: InputBorder.none,
                      counterStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Saqlash tugmasi
            ElevatedButton.icon(
              onPressed: isSaving ? null : save,
              icon: const Icon(Icons.save_alt),
              label: Text(isSaving ? 'Saqlanmoqda...' : 'Saqlash'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}