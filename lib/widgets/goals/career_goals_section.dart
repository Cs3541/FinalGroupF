import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../models/career_goal_model.dart';

String _formatDate(DateTime date) =>
    '${date.month}/${date.day}/${date.year}';

class CareerGoalsSection extends StatefulWidget {
  const CareerGoalsSection({super.key});

  @override
  State<CareerGoalsSection> createState() => _CareerGoalsSectionState();
}

class _CareerGoalsSectionState extends State<CareerGoalsSection> {
  final List<CareerGoal> _goals = [];
  bool _loading = true;
  final _confettiController =
      ConfettiController(duration: const Duration(milliseconds: 800));

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  //Reads the saved goals from the device database.
  Future<void> _loadGoals() async {
    try {
      final saved = await CareerGoalDatabase.fetchGoals();
      if (!mounted) return;
      setState(() {
        _goals
          ..clear()
          ..addAll(saved);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showSaveError('load');
    }
  }

  //Runs a database write. The list on screen has already been updated, so
  //if the write fails the user is told the change may not be kept.
  Future<void> _persist(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      if (mounted) _showSaveError('save');
    }
  }

  void _showSaveError(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not $action your goals on this device')),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  //Open goals first (soonest deadline on top), completed goals last.
  List<CareerGoal> get _sortedGoals {
    final sorted = [..._goals];
    sorted.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.targetDate.compareTo(b.targetDate);
    });
    return sorted;
  }

  //Shows the create/edit dialog. Pass [existing] to edit a goal.
  Future<void> _openGoalDialog({CareerGoal? existing}) async {
    final result = await showDialog<CareerGoal>(
      context: context,
      builder: (_) => _GoalDialog(existing: existing),
    );
    if (result == null || !mounted) return;

    if (existing == null) {
      setState(() => _goals.add(result));
      await _persist(() => CareerGoalDatabase.insertGoal(result));
    } else {
      setState(() {
        existing.title = result.title;
        existing.targetDate = result.targetDate;
      });
      await _persist(() => CareerGoalDatabase.updateGoal(existing));
    }
  }

  void _toggleCompleted(CareerGoal goal, bool? value) {
    final completed = value ?? false;
    //Only celebrate when a goal goes from open to done, not when unchecking.
    if (completed && !goal.isCompleted) {
      _confettiController.play();
    }
    setState(() => goal.isCompleted = completed);
    _persist(() => CareerGoalDatabase.updateGoal(goal));
  }

  void _deleteGoal(CareerGoal goal) {
    setState(() => _goals.remove(goal));
    _persist(() => CareerGoalDatabase.deleteGoal(goal));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${goal.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _goals.add(goal));
            _persist(() => CareerGoalDatabase.insertGoal(goal));
          },
        ),
      ),
    );
  }

  //"Due in 5 days", "Due today", "3 days overdue", or "Completed".
  String _timelineLabel(CareerGoal goal) {
    if (goal.isCompleted) return 'Completed';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      goal.targetDate.year,
      goal.targetDate.month,
      goal.targetDate.day,
    );
    final days = due.difference(today).inDays;
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    if (days > 1) return 'Due in $days days';
    if (days == -1) return '1 day overdue';
    return '${-days} days overdue';
  }

  bool _isOverdue(CareerGoal goal) {
    if (goal.isCompleted) return false;
    final now = DateTime.now();
    return goal.targetDate.isBefore(DateTime(now.year, now.month, now.day));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goals = _sortedGoals;
    final completedCount = _goals.where((g) => g.isCompleted).length;

    final page = Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'career_goals_new_goal_fab',
        onPressed: () => _openGoalDialog(),
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _goals.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No career goals yet.\nTap "New Goal" to add one.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Text(
                  '$completedCount of ${_goals.length} goals completed',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: completedCount / _goals.length,
                ),
                const SizedBox(height: 16),
                for (final goal in goals)
                  Dismissible(
                    key: ObjectKey(goal),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      color: Colors.red,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => _deleteGoal(goal),
                    child: Card(
                      child: CheckboxListTile(
                        value: goal.isCompleted,
                        onChanged: (value) => _toggleCompleted(goal, value),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          goal.title,
                          style: goal.isCompleted
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        subtitle: Text(
                          '${_formatDate(goal.targetDate)} · '
                          '${_timelineLabel(goal)}',
                          style: TextStyle(
                            color: _isOverdue(goal) ? Colors.red : null,
                          ),
                        ),
                        secondary: IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit goal',
                          onPressed: () => _openGoalDialog(existing: goal),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );

    return Stack(
      children: [
        page,
        //Confetti bursts from the top center and falls over the list.
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 25,
            maxBlastForce: 20,
            minBlastForce: 8,
            gravity: 0.3,
            shouldLoop: false,
            colors: const [
              Colors.purple,
              Colors.amber,
              Colors.pink,
              Colors.lightBlue,
              Colors.green,
            ],
          ),
        ),
      ],
    );
  }
}

//Create/edit dialog for a goal. Pops with a new [CareerGoal] holding the
//entered title and date, or null if cancelled.

//This is its own StatefulWidget so the text controller is disposed in
//[dispose], after the dialog has fully closed. Disposing it right after
//showDialog returns crashes, because the dialog is still animating out
//and its text field is still using the controller.
class _GoalDialog extends StatefulWidget {
  const _GoalDialog({this.existing});

  final CareerGoal? existing;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController =
      TextEditingController(text: widget.existing?.title ?? '');
  late DateTime? _targetDate = widget.existing?.targetDate;
  bool _showDateError = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() {
        _targetDate = picked;
        _showDateError = false;
      });
    }
  }

  void _save() {
    final titleValid = _formKey.currentState!.validate();
    if (_targetDate == null) {
      setState(() => _showDateError = true);
    }
    if (!titleValid || _targetDate == null) return;

    Navigator.of(context).pop(
      CareerGoal(
        title: _titleController.text.trim(),
        targetDate: _targetDate!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.existing == null ? 'New Goal' : 'Edit Goal'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Goal',
                hintText: 'e.g. Apply to 10 internships',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a goal'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _targetDate == null
                        ? 'No target date set'
                        : 'Due ${_formatDate(_targetDate!)}',
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Pick date'),
                  onPressed: _pickDate,
                ),
              ],
            ),
            if (_showDateError)
              Text(
                'Please pick a target date',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
