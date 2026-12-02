import 'package:flutter/material.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';

class AestheticScreen extends StatelessWidget {
  const AestheticScreen({super.key, required this.user, required this.onSelected});

  final User user;
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        color: AppColors.brand,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow('Step 1 of 2'),
                    const SizedBox(height: 10),
                    Text('What is your vibe?', style: serif(36)),
                    const SizedBox(height: 8),
                    const Text(
                      'Pick the style that matches you best. We will theme the app around it.',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: aesthetics.length,
                  itemBuilder: (context, index) {
                    final a = aesthetics[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Icon(
                              aestheticIcon(a.id),
                              size: 32,
                              color: Color(a.color),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.name,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    a.vibe,
                                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_ios, size: 16),
                              onPressed: () async {
                                await db.setAesthetic(user.id, a.id);
                                onSelected(a.id);
                              },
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
    );
  }
}