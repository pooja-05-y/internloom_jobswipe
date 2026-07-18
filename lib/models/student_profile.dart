enum YearOfStudy { first, second, third, fourth, passout }

extension YearOfStudyLabel on YearOfStudy {
  String get label {
    switch (this) {
      case YearOfStudy.first:
        return '1st Year';
      case YearOfStudy.second:
        return '2nd Year';
      case YearOfStudy.third:
        return '3rd Year';
      case YearOfStudy.fourth:
        return '4th Year';
      case YearOfStudy.passout:
        return 'Passout';
    }
  }
}

const List<String> kBranches = ['CSE', 'IT', 'ECE', 'Mech', 'Civil', 'Other'];

/// The student's profile, collected once on Screen 1 (Profile Setup) and
/// editable afterwards via "Edit Profile". Lives for the lifetime of the
/// app session in [AppState] — this is intentionally NOT persisted to disk,
/// per the "all data is local (hardcoded JSON or local state)" requirement.
class StudentProfile {
  final String name;
  final String college;
  final String branch;
  final YearOfStudy year;
  final double cgpa;
  final List<String> skills;
  final String resumeLink;
  final String linkedInUrl;
  final String githubUrl;

  const StudentProfile({
    required this.name,
    required this.college,
    required this.branch,
    required this.year,
    required this.cgpa,
    required this.skills,
    this.resumeLink = '',
    this.linkedInUrl = '',
    this.githubUrl = '',
  });

  StudentProfile copyWith({
    String? name,
    String? college,
    String? branch,
    YearOfStudy? year,
    double? cgpa,
    List<String>? skills,
    String? resumeLink,
    String? linkedInUrl,
    String? githubUrl,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      college: college ?? this.college,
      branch: branch ?? this.branch,
      year: year ?? this.year,
      cgpa: cgpa ?? this.cgpa,
      skills: skills ?? this.skills,
      resumeLink: resumeLink ?? this.resumeLink,
      linkedInUrl: linkedInUrl ?? this.linkedInUrl,
      githubUrl: githubUrl ?? this.githubUrl,
    );
  }
}
