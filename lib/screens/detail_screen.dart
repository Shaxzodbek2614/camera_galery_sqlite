import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/photo_note.dart';
import '../service/database_service.dart';

class DetailScreen extends StatefulWidget {
  final PhotoNote note;
  const DetailScreen({super.key, required this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late PhotoNote _note;
  bool isEditing = false;
  late TextEditingController captionController;
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    captionController = TextEditingController(text: _note.caption);
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  Future<void> _saveEdit() async {
    if (captionController.text.trim().isEmpty) return;
    final updated = _note.copyWith(caption: captionController.text.trim());
    await _db.updateNote(updated);
    setState(() {
      _note = updated;
      isEditing = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Izoh yangilandi!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
    DateFormat('dd MMMM yyyy, HH:mm').format(_note.createdAt);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          DateFormat('dd.MM.yyyy').format(_note.createdAt),
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() {
              isEditing = !isEditing;
              if (!isEditing) captionController.text = _note.caption;
            }),
            icon: Icon(isEditing ? Icons.close : Icons.edit),
          ),
          if (isEditing)
            IconButton(
              onPressed: _saveEdit,
              icon: const Icon(Icons.check, color: Colors.greenAccent),
            ),
        ],
      ),
      body: Column(
        children: [
          // Rasm
          Expanded(
            child: InteractiveViewer(
              child: Image.file(
                File(_note.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Izoh qismi
          Container(
            color: const Color(0xFF1A1A1A),
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isEditing) ...[
                  TextField(
                    controller: captionController,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    maxLines: 3,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Izohni tahrirlang...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF2A2A2A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    _note.caption,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  dateStr,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}