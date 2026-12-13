import 'package:flutter/material.dart';

class JournalSection extends StatefulWidget {
  const JournalSection({super.key});

  @override
  State<JournalSection> createState() => _JournalSectionState();
}

class _JournalSectionState extends State<JournalSection> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          children: const [
            Center(child: Text('Job Search Journal entries go here')),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () {
              // Open add journal entry modal/dialog
            },
            icon: const Icon(Icons.add),
            label: const Text('New Entry'),
          ),
        ),
      ],
    );
  }
}
