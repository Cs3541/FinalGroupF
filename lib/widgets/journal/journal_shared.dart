import 'package:flutter/material.dart';

import '../../models/journal_entry_model.dart';

/// 1–5 stars. Pass [onChanged] to make it tappable; tapping the current
/// value again clears it (null).
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 28,
  });

  final int? value;
  final ValueChanged<int?>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = JournalEntry.minRating; i <= JournalEntry.maxRating; i++)
          _star(i, outline),
      ],
    );
  }

  Widget _star(int i, Color outline) {
    final filled = (value ?? 0) >= i;
    final icon = Icon(
      filled ? Icons.star_rounded : Icons.star_outline_rounded,
      size: size,
      color: filled ? Colors.amber.shade600 : outline,
    );
    final change = onChanged;
    if (change == null) return icon;
    return InkResponse(
      onTap: () => change(value == i ? null : i),
      radius: size * 0.7,
      child: Padding(padding: const EdgeInsets.all(2), child: icon),
    );
  }
}

Color stageColor(ApplicationStage stage) => switch (stage) {
      ApplicationStage.researching => Colors.blueGrey,
      ApplicationStage.applied => Colors.blue,
      ApplicationStage.interviewing => Colors.deepPurple,
      ApplicationStage.offer => Colors.green,
      ApplicationStage.rejected => Colors.red,
      ApplicationStage.withdrawn => Colors.grey,
    };

class StageBadge extends StatelessWidget {
  const StageBadge(this.stage, {super.key});

  final ApplicationStage stage;

  @override
  Widget build(BuildContext context) {
    final color = stageColor(stage);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(31),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        stage.label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// e.g. "Dec 20, 2026 · 10:00 AM" (no intl package needed).
String formatJournalDate(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour < 12 ? 'AM' : 'PM';
  return '${_months[d.month - 1]} ${d.day}, ${d.year} · $hour:$minute $period';
}

/// e.g. 85000 -> "$85k".
String formatSalary(double salary) => salary >= 1000
    ? '\$${(salary / 1000).round()}k'
    : '\$${salary.round()}';
