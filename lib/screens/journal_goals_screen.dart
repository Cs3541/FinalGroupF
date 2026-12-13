import 'package:flutter/material.dart';

import '../widgets/goals/career_goals_section.dart';
import '../widgets/journal/journal_section.dart';

enum _JournalGoalsView { journal, goals }

class JournalGoalsScreen extends StatefulWidget {
  const JournalGoalsScreen({super.key});

  @override
  State<JournalGoalsScreen> createState() => _JournalGoalsScreenState();
}

class _JournalGoalsScreenState extends State<JournalGoalsScreen> {
  _JournalGoalsView _selected = _JournalGoalsView.journal;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_JournalGoalsView>(
              segments: const [
                ButtonSegment(
                  value: _JournalGoalsView.journal,
                  label: Text('Journal'),
                  icon: Icon(Icons.book_outlined),
                ),
                ButtonSegment(
                  value: _JournalGoalsView.goals,
                  label: Text('Career Goals'),
                  icon: Icon(Icons.flag_outlined),
                ),
              ],
              selected: {_selected},
              onSelectionChanged: (selection) {
                setState(() => _selected = selection.first);
              },
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selected.index,
            children: const [JournalSection(), CareerGoalsSection()],
          ),
        ),
      ],
    );
  }
}
