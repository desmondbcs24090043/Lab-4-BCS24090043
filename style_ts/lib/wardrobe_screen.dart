import 'package:flutter/material.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'add_outfit_sheet.dart';
import 'outfit_view_page.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({
    super.key,
    required this.user,
    required this.aesthetic,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final User user;
  final Aesthetic aesthetic;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  List<Outfit> _outfits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOutfits();
  }

  Future<void> _loadOutfits() async {
    setState(() => _loading = true);
    final list = await db.outfits(widget.user.id);
    setState(() {
      _outfits = list;
      _loading = false;
    });
  }

  void _openAddSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddOutfitSheet(user: widget.user),
    );
    if (added == true) _loadOutfits();
  }

  void _openOutfit(Outfit outfit) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OutfitViewPage(outfit: outfit),
      ),
    );
    if (deleted == true) _loadOutfits();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 阻止 Android 返回鍵直接退出 App
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // 這裡可以加入確認登出的邏輯，目前先不做事
      },
      child: Scaffold(
        body: GlowBackground(
          color: Color(widget.aesthetic.color),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow('Wardrobe', color: Color(widget.aesthetic.color)),
                          const SizedBox(height: 6),
                          Text(
                            'My Fits',
                            style: serif(36, color: widget.isDarkMode ? Colors.white : Colors.black),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // 🌟 主題切換按鈕
                          IconButton(
                            icon: Icon(
                              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                              color: widget.isDarkMode ? Colors.white70 : Colors.black54,
                            ),
                            onPressed: widget.onToggleTheme,
                          ),
                          const SizedBox(width: 8),
                          StylePill(aesthetic: widget.aesthetic),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _outfits.isEmpty
                          ? Center(
                              child: Text(
                                'No fits yet.\nTap + to add your first look!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: widget.isDarkMode ? Colors.white54 : Colors.black54,
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.75,
                              ),
                              itemCount: _outfits.length,
                              itemBuilder: (context, index) {
                                final o = _outfits[index];
                                return GestureDetector(
                                  onTap: () => _openOutfit(o),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.memory(o.image, fit: BoxFit.cover),
                                        Positioned(
                                          bottom: 0,
                                          left: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withValues(alpha: 0.8),
                                                ],
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  o.title,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  o.category,
                                                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddSheet,
          icon: const Icon(Icons.add),
          label: const Text('New Fit'),
        ),
      ),
    );
  }
}