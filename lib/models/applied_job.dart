/// Status of an application shown as a colored chip in My Activity.
enum ApplicationStatus { applied, viewed, shortlisted }

extension ApplicationStatusLabel on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.viewed:
        return 'Viewed by Company';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
    }
  }
}

/// One entry in the "Applied" tab of My Activity — a job the student swiped
/// right on (or applied to from Job Detail), plus when and its status.
class AppliedJob {
  final String jobId;
  final DateTime dateApplied;
  final ApplicationStatus status;

  const AppliedJob({
    required this.jobId,
    required this.dateApplied,
    this.status = ApplicationStatus.applied,
  });

  AppliedJob copyWith({ApplicationStatus? status}) {
    return AppliedJob(
      jobId: jobId,
      dateApplied: dateApplied,
      status: status ?? this.status,
    );
  }
}
