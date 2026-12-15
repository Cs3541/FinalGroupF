import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/journal_entry_model.dart';
import '../views/journal_view.dart';

/// Everything the New Entry / Edit screen collects. The editor hands this to
/// the presenter, which turns it into a saved JournalEntry.
class JournalEntryForm {
  const JournalEntryForm({
    required this.companyName,
    required this.positionTitle,
    this.location = '',
    this.salary,
    this.stage = ApplicationStage.researching,
    this.interviewDate,
    this.firstImpressions = '',
    this.likes = '',
    this.challenges = '',
    this.improvementNotes = '',
    this.interviewRating,
    this.preferenceRatings = const {},
  });

  final String companyName;
  final String positionTitle;
  final String location;
  final double? salary;
  final ApplicationStage stage;
  final DateTime? interviewDate;
  final String firstImpressions;
  final String likes;
  final String challenges;
  final String improvementNotes;
  final int? interviewRating;
  final Map<PreferenceCriterion, int> preferenceRatings;

  /// Copies every form value onto [entry], including clearing fields the
  /// user emptied.
  JournalEntry applyTo(JournalEntry entry) => entry.copyWith(
    companyName: companyName,
    positionTitle: positionTitle,
    location: location,
    salary: salary,
    clearSalary: salary == null,
    stage: stage,
    interviewDate: interviewDate,
    clearInterviewDate: interviewDate == null,
    firstImpressions: firstImpressions,
    likes: likes,
    challenges: challenges,
    improvementNotes: improvementNotes,
    interviewRating: interviewRating,
    clearInterviewRating: interviewRating == null,
    preferenceRatings: preferenceRatings,
  );
}

class JournalPresenter {
  JournalPresenter(this._view, this._repository);

  final JournalView _view;
  final JournalRepository _repository;

  //Shared state for my calendar presenter to access the journal entries
  //speciifcally to display the dates
  static final ValueNotifier<List<JournalEntry>> latestEntries = ValueNotifier(
    const [],
  );

  StreamSubscription<List<JournalEntry>>? _subscription;
  List<JournalEntry> _entries = const [];

  List<JournalEntry> get entries => _entries;
  bool get canCompare => _entries.length >= 2;

  /// Starts listening; the view gets showEntries() on every change.
  void start() {
    _view.showLoading();
    latestEntries.value = const [];
    _subscription?.cancel();
    _subscription = _repository.watchEntries().listen(
      (entries) {
        _entries = entries;
        latestEntries.value = entries;
        _view.showEntries(entries);
      },
      onError: (Object _) =>
          _view.showError("Couldn't load your journal. Check your connection."),
    );
  }

  /// New entry if [existing] is null, otherwise saves the edits.
  Future<void> save(JournalEntryForm form, {JournalEntry? existing}) async {
    try {
      final base =
          existing ??
          await _repository.createEntry(
            companyName: form.companyName,
            positionTitle: form.positionTitle,
          );
      await _repository.updateEntry(form.applyTo(base));
    } on ArgumentError catch (e) {
      _view.showError('${e.message}');
    } catch (_) {
      _view.showError("Couldn't save that entry. Try again.");
    }
  }

  Future<void> delete(String id) async {
    try {
      await _repository.deleteEntry(id);
    } catch (_) {
      _view.showError("Couldn't delete that entry. Try again.");
    }
  }

  /// (f) Ranks the current entries by the user's weights. Synchronous so the
  /// Compare sheet can re-rank live as sliders move.
  List<RankedJournalEntry> rank(Map<PreferenceCriterion, int> weights) =>
      rankEntries(_entries, weights);

  void dispose() {
    _subscription?.cancel();
    _repository.dispose();
  }
}
