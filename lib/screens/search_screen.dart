import 'package:flutter/material.dart';

import 'job_search_screen.dart';
import 'ai_career_search_screen.dart';

enum _SearchView {
  jobs,
  aiCareers,
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  _SearchView _selected = _SearchView.jobs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_SearchView>(
              segments: const [
                ButtonSegment(
                  value: _SearchView.jobs,
                  label: Text('Job Search'),
                  icon: Icon(Icons.work_outline),
                ),
                ButtonSegment(
                  value: _SearchView.aiCareers,
                  label: Text('AI Careers'),
                  icon: Icon(Icons.psychology_outlined),
                ),
              ],
              selected: {_selected},
              onSelectionChanged: (selection) {
                FocusManager.instance.primaryFocus?.unfocus();

                setState(() {
                  _selected = selection.first;
                });
              },
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selected.index,
            children: const [
              JobSearchScreen(),
              AiCareerSearchScreen(),
            ],
          ),
        ),
      ],
    );
  }
}