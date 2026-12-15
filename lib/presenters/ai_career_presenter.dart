import '../models/ai_career_model.dart';

class AiCareerPresenter {
  List<AiCareer> careers = [];
  List<AiCareer> searchResults = [];

  bool isLoading = false;
  String? errorMessage;
  String _query = '';

  void Function()? onCareersUpdated;

  Future<void> loadCareers() async {
    isLoading = true;
    errorMessage = null;
    onCareersUpdated?.call();

    try {
      careers = await AiCareer.fetchCareers();
      _filterCareers();
    } catch (e) {
      errorMessage = 'Unable to load career data.';
    } finally {
      isLoading = false;
      onCareersUpdated?.call();
    }
  }

  void searchCareers(String query) {
    _query = query;
    _filterCareers();
    onCareersUpdated?.call();
  }

  void _filterCareers() {
    if (_query.trim().isEmpty) {
      searchResults = [];
      return;
    }

    searchResults = careers
        .where((career) => career.matches(_query))
        .toList();
  }

  void clearSearch() {
    searchCareers('');
  }
}