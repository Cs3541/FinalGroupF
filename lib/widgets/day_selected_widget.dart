import 'package:flutter/material.dart';
import '../models/journal_entry_model.dart';
import 'journal/journal_shared.dart';

class DaySelectedWidget extends StatelessWidget {
  const DaySelectedWidget({
    super.key,
    required this.dayLabel,
    required this.agenda,
    required this.upcoming,
  });

  final String dayLabel;
  final List<JournalEntry> agenda;
  final List<JournalEntry> upcoming;

   @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
  

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dayLabel, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            if (agenda.isEmpty)
              const Text('Nothing on the agenda.')
            else
              for (final entry in agenda)
                _InterviewTile(
                  entry: entry,
                  icon: Icons.event_available,
                  when: TimeOfDay.fromDateTime(
                    entry.interviewDate!,
                  ).format(context),
                ),
            const Divider(height: 32),
            Text('Next upcoming', style: textTheme.titleMedium),
            const SizedBox(height: 8),
             if (upcoming.isEmpty)
              const Text('No upcoming interviews.')
            else
              for (final entry in upcoming)
                _InterviewTile(
                  entry: entry,
                  icon: Icons.event,
                  when: formatJournalDate(entry.interviewDate!),
                ),
          ],
        ),
      ),
    );
  }
}

class _InterviewTile extends StatelessWidget {
  const _InterviewTile({
    required this.entry,
    required this.icon,
    required this.when,
  });

  final JournalEntry entry;
  final IconData icon;
  final String when;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text('Interview: ${entry.positionTitle}'),
      subtitle: Text('${entry.companyName}\n$when'),
      isThreeLine: true,
    );
  }
}


//to be added
