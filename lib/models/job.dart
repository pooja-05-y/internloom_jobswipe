/// Work mode for a job listing.
enum WorkMode { remote, hybrid, onsite }

extension WorkModeLabel on WorkMode {
  String get label {
    switch (this) {
      case WorkMode.remote:
        return 'Remote';
      case WorkMode.hybrid:
        return 'Hybrid';
      case WorkMode.onsite:
        return 'On-site';
    }
  }
}

/// A single internship listing. All 20 jobs are hardcoded in `jobs_data.dart`.
/// No network calls are ever made to build this data.
class Job {
  final String id;
  final String title;
  final String company;
  final WorkMode workMode;
  final String city; // '' for fully remote roles with no base city
  final String stipend; // formatted string e.g. "₹8,000/mo"
  final List<String> requiredSkills; // full list, shown on Job Detail
  final List<String> preferredSkills; // "nice to have", shown on Job Detail
  final String description;
  final String duration;
  final List<String> relatedRoles;

  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.workMode,
    required this.city,
    required this.stipend,
    required this.requiredSkills,
    required this.preferredSkills,
    required this.description,
    required this.duration,
    required this.relatedRoles,
  });

  /// Top 3 required skills — used as chips on the swipe card (card content
  /// should stay light; the full skill list lives on the Job Detail screen).
  List<String> get topSkills => requiredSkills.take(3).toList();

  /// Short location label used on the card, e.g. "Remote" or "Hybrid · Blr".
  String get locationLabel => city.isEmpty ? workMode.label : '${workMode.label} · $city';
}
