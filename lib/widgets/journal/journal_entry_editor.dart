import 'package:flutter/material.dart';

import '../../models/journal_entry_model.dart';
import '../../presenters/journal_presenter.dart';
import 'journal_shared.dart';

/// Full-screen New Entry / Edit screen. Returns a [JournalEntryForm] when the
/// user taps Save, or null if they back out.
class JournalEntryEditor extends StatefulWidget {
  const JournalEntryEditor({super.key, this.initial});

  final JournalEntry? initial;

  static Future<JournalEntryForm?> open(
    BuildContext context, {
    JournalEntry? initial,
  }) {
    return Navigator.of(context).push<JournalEntryForm>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => JournalEntryEditor(initial: initial),
      ),
    );
  }

  @override
  State<JournalEntryEditor> createState() => _JournalEntryEditorState();
}

class _JournalEntryEditorState extends State<JournalEntryEditor> {
  final _formKey = GlobalKey<FormState>();

  late final _company =
      TextEditingController(text: widget.initial?.companyName ?? '');
  late final _title =
      TextEditingController(text: widget.initial?.positionTitle ?? '');
  late final _location =
      TextEditingController(text: widget.initial?.location ?? '');
  late final _salary = TextEditingController(
      text: widget.initial?.salary?.toStringAsFixed(0) ?? '');
  late final _firstImpressions =
      TextEditingController(text: widget.initial?.firstImpressions ?? '');
  late final _likes = TextEditingController(text: widget.initial?.likes ?? '');
  late final _challenges =
      TextEditingController(text: widget.initial?.challenges ?? '');
  late final _improvement =
      TextEditingController(text: widget.initial?.improvementNotes ?? '');

  late ApplicationStage _stage =
      widget.initial?.stage ?? ApplicationStage.researching;
  late DateTime? _interviewDate = widget.initial?.interviewDate;
  late int? _interviewRating = widget.initial?.interviewRating;
  late final Map<PreferenceCriterion, int> _preferences =
      Map.of(widget.initial?.preferenceRatings ?? const {});

  @override
  void dispose() {
    for (final c in [
      _company,
      _title,
      _location,
      _salary,
      _firstImpressions,
      _likes,
      _challenges,
      _improvement,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parseSalary(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
    return cleaned.isEmpty ? null : double.tryParse(cleaned);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      JournalEntryForm(
        companyName: _company.text.trim(),
        positionTitle: _title.text.trim(),
        location: _location.text.trim(),
        salary: _parseSalary(_salary.text),
        stage: _stage,
        interviewDate: _interviewDate,
        firstImpressions: _firstImpressions.text.trim(),
        likes: _likes.text.trim(),
        challenges: _challenges.text.trim(),
        improvementNotes: _improvement.text.trim(),
        interviewRating: _interviewRating,
        preferenceRatings: Map.of(_preferences),
      ),
    );
  }

  Future<void> _pickInterviewDate() async {
    final current = _interviewDate ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _interviewDate != null
          ? TimeOfDay.fromDateTime(_interviewDate!)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    if (!mounted) return;
    setState(() {
      _interviewDate = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 9,
        time?.minute ?? 0,
      );
    });
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Required' : null;

  String? _validSalary(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return _parseSalary(value) == null ? 'Enter a number, e.g. 85000' : null;
  }

  Widget _header(String text, {String? subtitle}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: theme.textTheme.titleMedium),
          if (subtitle != null)
            Text(
              subtitle,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    bool multiline = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType:
            multiline ? TextInputType.multiline : keyboardType,
        textCapitalization: multiline
            ? TextCapitalization.sentences
            : TextCapitalization.words,
        minLines: multiline ? 2 : 1,
        maxLines: multiline ? 6 : 1,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
          alignLabelWithHint: multiline,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'New entry' : 'Edit entry'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _header('The job'),
            _field(_company, 'Company *', validator: _required),
            _field(_title, 'Position *', validator: _required),
            _field(_location, 'Location', hint: 'e.g. Minneapolis, MN'),
            _field(
              _salary,
              'Salary (per year)',
              hint: 'e.g. 85000',
              keyboardType: TextInputType.number,
              validator: _validSalary,
            ),

            _header('Status'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final stage in ApplicationStage.values)
                  ChoiceChip(
                    label: Text(stage.label),
                    selected: _stage == stage,
                    onSelected: (_) => setState(() => _stage = stage),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(
                _interviewDate == null
                    ? 'No interview scheduled'
                    : formatJournalDate(_interviewDate!),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_interviewDate != null)
                    IconButton(
                      tooltip: 'Clear date',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _interviewDate = null),
                    ),
                  TextButton(
                    onPressed: _pickInterviewDate,
                    child: Text(_interviewDate == null ? 'Set' : 'Change'),
                  ),
                ],
              ),
            ),

            _header('Your experience'),
            _field(_firstImpressions, 'First impressions', multiline: true),
            _field(_likes, 'What you like about the job / company',
                multiline: true),
            _field(_challenges, 'Challenges', multiline: true),
            _field(_improvement, 'What to improve for next interview',
                multiline: true),

            _header('Rate the interview',
                subtitle: 'Tap a star again to clear it.'),
            StarRating(
              value: _interviewRating,
              size: 36,
              onChanged: (v) => setState(() => _interviewRating = v),
            ),

            _header('How it fits you',
                subtitle: 'Used to compare positions. Skip any that '
                    "don't apply."),
            for (final criterion in PreferenceCriterion.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(criterion.label)),
                    StarRating(
                      value: _preferences[criterion],
                      size: 26,
                      onChanged: (v) => setState(() {
                        if (v == null) {
                          _preferences.remove(criterion);
                        } else {
                          _preferences[criterion] = v;
                        }
                      }),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(isNew ? 'Add to journal' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
