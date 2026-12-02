import 'dart:typed_data';
import 'package:flutter/material.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'camera_screen.dart';

class AddOutfitSheet extends StatefulWidget {
  const AddOutfitSheet({super.key, required this.user});

  final User user;

  @override
  State<AddOutfitSheet> createState() => _AddOutfitSheetState();
}

class _AddOutfitSheetState extends State<AddOutfitSheet> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  String _category = 'Top';
  Uint8List? _image;
  bool _busy = false;

  final _categories = ['Top', 'Bottom', 'Outerwear', 'Shoes', 'Accessory'];

  Future<void> _takePhoto() async {
    final img = await CameraScreen.takePhoto(context);
    if (img != null) setState(() => _image = img);
  }

  Future<void> _save() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please take a photo first.')),
      );
      return;
    }
    setState(() => _busy = true);
    await db.addOutfit(
      userId: widget.user.id,
      category: _category,
      title: _title.text,
      notes: _notes.text,
      image: _image!,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New fit', style: serif(28)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _takePhoto,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: _image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.memory(_image!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 48, color: Colors.white54),
                          SizedBox(height: 12),
                          Text('Tap to take a photo', style: TextStyle(color: Colors.white54)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title (e.g. Friday Night)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save Fit'),
            ),
          ],
        ),
      ),
    );
  }
}