import 'ai_risk_model.dart';
import 'job_search_model.dart';

class SkillCount {
  final String skill;
  final int named;
  final int likely;

  const SkillCount({
    required this.skill,
    required this.named,
    required this.likely,
  });

  int get total => named + likely;
}

class JobSkill {
  final List<String> skills;
  final bool isLikely;

  const JobSkill({required this.skills, required this.isLikely});

  String get label => 'Skill: ${skills.join(', ')}';

  static final Map<String, RegExp> _titlePatterns = {
    'Java': RegExp(r'\bjava\b', caseSensitive: false),
    'JavaScript': RegExp(
      r'javascript|typescript|\breact\b|\bangular\b|\bnode\b',
      caseSensitive: false,
    ),

    'Python': RegExp(r'\bpython\b', caseSensitive: false),
    'C#': RegExp(r'c#|\.net\b', caseSensitive: false),
    'C++': RegExp(r'c\+\+', caseSensitive: false),
    'Go': RegExp(r'\bgo\b|\bgolang\b', caseSensitive: false),
    'SQL': RegExp(r'\bsql\b', caseSensitive: false),
    'AWS': RegExp(r'\baws\b', caseSensitive: false),
    'Docker': RegExp(r'\bdocker\b|\bkubernetes\b', caseSensitive: false),
  };

  static const Map<String, String> _datasetSkills = {
    'Software Engineer': 'Java',
    'ML Engineer': 'Python',
    'Data Scientist': 'Python',
    'Data Analyst': 'SQL',
    'Cloud Engineer': 'AWS',
    'DevOps Engineer': 'Docker',
    'Cybersecurity Analyst': 'Security',
    'AI Researcher': 'Deep Learning',
    'Business Analyst': 'Excel',
    'Product Manager': 'Strategy',
  };

  static final Map<String, JobSkill> _cache = {};

  static JobSkill of(JobSearch job) =>
      _cache.putIfAbsent(job.jobTitle, () => _fromTitle(job.jobTitle));

  static JobSkill _fromTitle(String title) {
    final named = [
      for (final entry in _titlePatterns.entries)
        if (entry.value.hasMatch(title)) entry.key,
    ];

    if (named.isNotEmpty) return JobSkill(skills: named, isLikely: false);

    if (title.toLowerCase().contains('ai research')) {
      return const JobSkill(skills: ['Deep Learning'], isLikely: true);
    }

    final skill = _datasetSkills[AiRiskModel.mapTitle(title)] ?? 'Java';
    return JobSkill(skills: [skill], isLikely: true);
  }

  static List<SkillCount> countSkills(List<JobSearch> jobs) {
    final named = <String, int>{};
    final likely = <String, int>{};

    for (final job in jobs) {
      final jobSkill = JobSkill.of(job);
      final counts = jobSkill.isLikely ? likely : named;
      for (final skill in jobSkill.skills) {
        counts[skill] = (counts[skill] ?? 0) + 1;
      }
    }

    final result = [
      for (final skill in {
        ...named.keys,
        ...likely.keys,
        ..._datasetSkills.values,
      })
        SkillCount(
          skill: skill,
          named: named[skill] ?? 0,
          likely: likely[skill] ?? 0,
        ),
    ];
    result.sort((a, b) => b.total.compareTo(a.total));
    return result;
  }
}




