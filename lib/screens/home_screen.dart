import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/photo_note.dart';
import '../service/database_service.dart';
import 'add_photo_screen.dart';
import 'detail_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _db = DatabaseService();
  List<PhotoNote> notes = [];
  List<PhotoNote> filteredNotes = [];
  final TextEditingController searchCtrl = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> loadNotes() async {
    setState(() => isLoading = true);
    final notes1 = await _db.getAllNotes();
    setState(() {
      notes = notes1;
      filteredNotes = notes1;
      isLoading = false;
    });
  }

  void onSearch(String query) async {
    if (query.isEmpty) {
      setState(() => filteredNotes = notes);
    } else {
      final results = await _db.searchNotes(query);
      setState(() => filteredNotes = results);
    }
  }

  Future<void> deleteNote(PhotoNote note) async {
    // Tasdiqlash dialogi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("O'chirishni tasdiqlang"),
        content: const Text("Bu yozuv butunlay o'chib ketadi."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("O'chir"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _db.deleteNote(note.id!);
      // Rasmni ham o'chirish
      final file = File(note.imagePath);
      if (await file.exists()) await file.delete();
      loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yozuv o'chirildi")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          '📸 Photo Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: searchCtrl,
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Izoh bo\'yicha qidirish...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredNotes.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_album_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Hali yozuvlar yo\'q', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 8),
            Text('+ tugmasini bosib yangi rasm qo\'shing',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.8,
        ),
        itemCount: filteredNotes.length,
        itemBuilder: (context, index) => _NoteCard(
          note: filteredNotes[index],
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(note: filteredNotes[index]),
              ),
            );
            loadNotes();
          },
          onDelete: () => deleteNote(filteredNotes[index]),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPhotoScreen()),
          );
          loadNotes();
        },
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Rasm qo\'sh'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final PhotoNote note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(note.imagePath);
    final dateStr = DateFormat('dd.MM.yyyy').format(note.createdAt);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rasm
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: file.existsSync()
                    ? Image.file(file, fit: BoxFit.cover, width: double.infinity)
                    : Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),

            // Izoh va sana
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateStr,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: onDelete,
                        child: const Icon(Icons.delete_outline,
                            size: 18, color: Colors.redAccent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}