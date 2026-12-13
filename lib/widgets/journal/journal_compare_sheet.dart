import 'package:flutter/material.dart';

import '../../models/journal_entry_model.dart';

/// (f) Bottom sheet: the user sets how much each criterion matters and the
/// positions re-rank live.
Future<void> showJournalCompareSheet(
  BuildContext context, {
  required List<RankedJournalEntry> Function(Map<PreferenceCriterion, int>)
      rank,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CompareSheet(rank: rank),
  );
}

class _CompareSheet extends StatefulWidget {
  const _CompareSheet({required this.rank});

  final List<RankedJournalEntry> Function(Map<PreferenceCriterion, int>) rank;

  @override
  State<_CompareSheet> createState() => _CompareSheetState();
}

class _CompareSheetState extends State<_CompareSheet> {
  final Map<PreferenceCriterion, int> _weights = {
    for (final c in PreferenceCriterion.values) c: 3,
  };

  static String _weightLabel(int w) => switch (w) {
        0 => "Don't care",
        1 => 'A little',
        2 => 'Somewhat',
        3 => 'Important',
        4 => 'Very important',
        _ => 'Must have',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ranked = widget.rank(_weights);
    final anyUnrated = ranked.any((r) => r.score == null);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text('Compare positions', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Set how much each thing matters to you. Positions are ranked by '
            'your star ratings, weighted by these.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final c in PreferenceCriterion.values)
            Row(
              children: [
                SizedBox(width: 130, child: Text(c.label)),
                Expanded(
                  child: Slider(
                    value: _weights[c]!.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    label: _weightLabel(_weights[c]!),
                    onChanged: (v) => setState(() => _weights[c] = v.round()),
                  ),
                ),
              ],
            ),
          const Divider(height: 32),
          Text('Ranking', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < ranked.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(ranked[i].entry.positionTitle),
              subtitle: Text(ranked[i].entry.companyName),
              trailing: Text(
                ranked[i].score == null
                    ? 'Not rated'
                    : '${ranked[i].score!.toStringAsFixed(1)} / 5',
                style: theme.textTheme.titleSmall,
              ),
            ),
          if (anyUnrated)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'To rank the rest, edit them and fill in "How it fits you".',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
