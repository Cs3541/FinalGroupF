import '../models/journal_entry_model.dart';

/// Contract for the Journal screen. JournalSection implements this and
/// JournalPresenter calls it, so the presenter never touches widgets.
abstract class JournalView {
  void showLoading();
  void showEntries(List<JournalEntry> entries);
  void showError(String message);
}
