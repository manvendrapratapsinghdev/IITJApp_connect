class NetworkFilters {
  final List<CompanyFilter> companies;
  final List<ExpertiseFilter> expertises;
  final RangeStats experienceStats;
  final RangeStats ageStats;

  NetworkFilters({
    required this.companies,
    required this.expertises,
    required this.experienceStats,
    required this.ageStats,
  });

  factory NetworkFilters.fromJson(Map<String, dynamic> json) {
    return NetworkFilters(
      companies: (json['companies'] as List)
          .map((e) => CompanyFilter.fromJson(e))
          .toList(),
      expertises: (json['expertises'] as List)
          .map((e) => ExpertiseFilter.fromJson(e))
          .toList(),
      experienceStats: RangeStats.fromJson(json['experience_stats']),
      ageStats: RangeStats.fromJson(json['age_stats']),
    );
  }
}

class CompanyFilter {
  final String company;
  final int count;

  CompanyFilter({required this.company, required this.count});

  factory CompanyFilter.fromJson(Map<String, dynamic> json) {
    return CompanyFilter(
      company: json['company'] as String,
      count: json['count'] as int,
    );
  }
}

class ExpertiseFilter {
  final String name;
  final int count;

  ExpertiseFilter({required this.name, required this.count});

  factory ExpertiseFilter.fromJson(Map<String, dynamic> json) {
    return ExpertiseFilter(
      name: json['name'] as String,
      count: json['count'] as int,
    );
  }
}

class RangeStats {
  final int min;
  final int max;
  final double average;

  RangeStats({required this.min, required this.max, required this.average});

  factory RangeStats.fromJson(Map<String, dynamic> json) {
    return RangeStats(
      min: json['min'] as int,
      max: json['max'] as int,
      average: (json['average'] as num).toDouble(),
    );
  }
}
