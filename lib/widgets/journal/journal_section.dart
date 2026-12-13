import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../models/journal_entry_model.dart';
import '../../presenters/journal_presenter.dart';
import '../../views/journal_view.dart';
import 'journal_compare_sheet.dart';
import 'journal_entry_editor.dart';
import 'journal_shared.dart';

class JournalSection extends StatefulWidget {
  const JournalSection({super.key});

  @override
  State<JournalSection> createState() => _JournalSectionState();
}

class _JournalSectionState extends State<JournalSection>
    implements JournalView {
  JournalPresenter? _presenter;
  StreamSubscription<User?>? _authSubscription;

  List<JournalEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (Firebase.apps.isNotEmpty) {
      // Re-connect whenever someone logs in/out so each user sees only
      // their own journal.
      _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
        _connect,
      );
    } else {
      // Firebase not initialized yet (it's commented out in main.dart):
      // use the mock so the screen still works. Entries aren't saved.
      _connect(null);
    }
  }

  void _connect(User? user) {
    _presenter?.dispose();
    final JournalRepository repository = user != null
        ? FirestoreJournalRepository(userId: user.uid)
        : InMemoryJournalRepository();
    _presenter = JournalPresenter(this, repository)..start();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _presenter?.dispose();
    super.dispose();
  }

  // ----- JournalView -----

  void _update(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  void showLoading() => _update(() => _loading = true);

  @override
  void showEntries(List<JournalEntry> entries) => _update(() {
    _entries = entries;
    _loading = false;
  });

  @override
  void showError(String message) {
    if (!mounted) return;
    _update(() => _loading = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ----- Actions -----

  Future<void> _openEditor([JournalEntry? existing]) async {
    final form = await JournalEntryEditor.open(context, initial: existing);
    if (form != null) await _presenter?.save(form, existing: existing);
  }

  Future<bool> _confirmDelete(JournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text(
          '${entry.positionTitle} at ${entry.companyName} will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _openCompare() {
    final presenter = _presenter;
    if (presenter == null) return;
    showJournalCompareSheet(context, rank: presenter.rank);
  }

  // ----- UI -----

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: _buildBody(context)),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            // Unique tag so this doesn't clash with a FAB on Career Goals.
            heroTag: 'journal_new_entry_fab',
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('New Entry'),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 32, 32, 96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.book_outlined,
                size: 56,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                'No journal entries yet',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Tap New Entry to log a company you applied to or '
                'interviewed with.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_entries.length} '
                '${_entries.length == 1 ? 'entry' : 'entries'}',
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              onPressed: (_presenter?.canCompare ?? false)
                  ? _openCompare
                  : null,
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Compare'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final entry in _entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Dismissible(
              key: ValueKey(entry.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => _confirmDelete(entry),
              onDismissed: (_) {
                // Remove right away; Dismissible requires it to leave the
                // tree immediately, before the repository stream updates.
                setState(() {
                  _entries = _entries.where((e) => e.id != entry.id).toList();
                });
                _presenter?.delete(entry.id);
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
              child: _EntryCard(entry: entry, onTap: () => _openEditor(entry)),
            ),
          ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onTap});

  final JournalEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final subtitle = [
      entry.companyName,
      entry.location,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.positionTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StageBadge(entry.stage),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              if (entry.salary != null || entry.interviewDate != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    if (entry.salary != null)
                      _Meta(
                        Icons.payments_outlined,
                        formatSalary(entry.salary!),
                      ),
                    if (entry.interviewDate != null)
                      _Meta(
                        Icons.event_outlined,
                        formatJournalDate(entry.interviewDate!),
                      ),
                  ],
                ),
              ],
              if (entry.interviewRating != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Interview',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: muted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StarRating(value: entry.interviewRating, size: 18),
                  ],
                ),
              ],
              if (entry.firstImpressions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  entry.firstImpressions,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
