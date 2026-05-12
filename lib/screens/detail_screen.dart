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
  bool _isEditing = false;
  late TextEditingController _captionCtrl;
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _captionCtrl = TextEditingController(text: _note.caption);
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveEdit() async {
    if (_captionCtrl.text.trim().isEmpty) return;
    final updated = _note.copyWith(caption: _captionCtrl.text.trim());
    await _db.updateNote(updated);
    setState(() {
      _note = updated;
      _isEditing = false;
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
              _isEditing = !_isEditing;
              if (!_isEditing) _captionCtrl.text = _note.caption;
            }),
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
          ),
          if (_isEditing)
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
                if (_isEditing) ...[
                  TextField(
                    controller: _captionCtrl,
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