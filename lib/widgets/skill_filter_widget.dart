import 'package:flutter/material.dart';

import '../presenters/job_search_presenter.dart';

class SkillFilterWidget extends StatefulWidget {
  const SkillFilterWidget({super.key, required this.presenter});

  final JobSearchPresenter presenter;

  @override
  State<SkillFilterWidget> createState() => _SkillFilterWidgetState();
}

class _SkillFilterWidgetState extends State<SkillFilterWidget> {
  @override
  Widget build(BuildContext context) {
    final presenter = widget.presenter;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Filter by skill', style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Out of ${presenter.jobs.length} listings, most in-demand first',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final count in presenter.skillCounts)
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: presenter.selectedSkills.contains(count.skill),
                  title: Text(count.skill),
                  secondary: Text(
                    '${count.total}',
                    style: textTheme.titleMedium,
                  ),
                  onChanged: (_) =>
                      setState(() => presenter.toggleSkill(count.skill)),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.all(16),
          child: Row(
            children: [
              TextButton(
                onPressed: presenter.selectedSkills.isEmpty
                    ? null
                    : () => setState(presenter.clearSkills),
                child: const Text('Clear'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Show ${presenter.searchResults.length} listings'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


