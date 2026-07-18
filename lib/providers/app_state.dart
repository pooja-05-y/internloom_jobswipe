import 'package:flutter/foundation.dart';

import '../data/jobs_data.dart';
import '../models/applied_job.dart';
import '../models/job.dart';
import '../models/student_profile.dart';

enum SwipeDirection { left, right }

/// Records enough about the last swipe to reverse it for Bonus C (Undo).
class _LastSwipe {
  final String jobId;
  final SwipeDirection direction;
  const _LastSwipe(this.jobId, this.direction);
}

/// Single source of truth for the whole app.
///
/// TRICKY PART 3 — STATE CONSISTENCY ACROSS SCREENS:
/// The Job Stack and My Activity screens both read from this one
/// [ChangeNotifier], provided once at the top of the widget tree via
/// `ChangeNotifierProvider` in main.dart and consumed with `context.watch`
/// / `Consumer` wherever needed. No screen keeps its own copy of job state
/// in local `setState` — every mutation (apply, skip, withdraw, save, undo)
/// goes through a method here and calls `notifyListeners()`, so every
/// screen that depends on this data rebuilds immediately and consistently,
/// no matter which screen triggered the change or how the user navigates
/// between them.
class AppState extends ChangeNotifier {
  /// Gate in front of the rest of the app — starts `false` on every fresh
  /// launch, so `flutter run` always shows the Welcome screen first. This
  /// is a UI gate, not real authentication (no backend, no accounts, per
  /// the "no network calls" constraint) — logging out does NOT clear the
  /// profile or swipe progress, it just re-locks the gate. Logging back in
  /// drops the student right back where they were.
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  StudentProfile? _profile;

  /// Ordered ids of jobs still in the swipeable stack. Only the first few
  /// are ever rendered (see JobStackScreen) — this list itself can safely
  /// hold all remaining jobs since it holds plain ids, not widgets.
  late List<String> _stackOrder;

  final List<AppliedJob> _appliedJobs = [];
  final Set<String> _skippedJobIds = {};
  final Set<String> _savedJobIds = {};

  _LastSwipe? _lastSwipe;

  AppState() {
    _stackOrder = kAllJobs.map((j) => j.id).toList();
    _seedDemoActivity();
  }

  /// Pre-seeds a few "already applied" entries with Viewed / Shortlisted
  /// status purely so the My Activity status-chip UI has something to show
  /// on first launch, per the problem statement's judging signal for
  /// Screen 4. These are treated as applications that happened before this
  /// session, so their jobs are removed from the live stack — otherwise a
  /// "shortlisted" job could still show up asking to be swiped on again,
  /// which would break Tricky Part 3's consistency guarantee.
  void _seedDemoActivity() {
    final seeds = <String, ApplicationStatus>{
      'J002': ApplicationStatus.viewed,
      'J009': ApplicationStatus.shortlisted,
      'J017': ApplicationStatus.viewed,
    };
    seeds.forEach((id, status) {
      _stackOrder.remove(id);
      _appliedJobs.add(AppliedJob(
        jobId: id,
        dateApplied: DateTime.now().subtract(const Duration(days: 1)),
        status: status,
      ));
    });
  }

  // ---------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------

  StudentProfile? get profile => _profile;
  bool get hasProfile => _profile != null;

  void setProfile(StudentProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Job stack
  // ---------------------------------------------------------------------

  List<Job> get stackJobs => _stackOrder.map(jobById).toList(growable: false);

  /// Applies to [id]. Returns true if this job is match-eligible, so the
  /// caller (JobStackScreen / JobDetailScreen) knows to show the Match
  /// screen once its own swipe/confirmation animation has finished.
  bool applyJob(String id) {
    if (!_stackOrder.remove(id)) {
      // Already removed (e.g. double-tap race) — no-op.
      return false;
    }
    _appliedJobs.add(AppliedJob(jobId: id, dateApplied: DateTime.now()));
    _lastSwipe = _LastSwipe(id, SwipeDirection.right);
    notifyListeners();
    return kMatchEligibleJobIds.contains(id);
  }

  void skipJob(String id) {
    if (!_stackOrder.remove(id)) return;
    _skippedJobIds.add(id);
    _lastSwipe = _LastSwipe(id, SwipeDirection.left);
    notifyListeners();
  }

  List<Job> get skippedJobs => _skippedJobIds.map(jobById).toList(growable: false);

  /// Puts a previously-skipped job back at the end of the stack so the
  /// student can reconsider it (used by the empty-state "review skipped
  /// jobs" flow).
  void restoreSkippedJob(String id) {
    if (!_skippedJobIds.remove(id)) return;
    _stackOrder.add(id);
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // My Activity — Applied
  // ---------------------------------------------------------------------

  List<AppliedJob> get appliedJobs {
    final list = List<AppliedJob>.from(_appliedJobs);
    list.sort((a, b) => b.dateApplied.compareTo(a.dateApplied));
    return list;
  }

  bool isApplied(String id) => _appliedJobs.any((a) => a.jobId == id);

  /// Withdraws an application. The job returns to the *end* of the
  /// remaining stack (not the top), per spec.
  void withdrawApplication(String id) {
    final wasApplied = _appliedJobs.any((a) => a.jobId == id);
    if (!wasApplied) return;
    _appliedJobs.removeWhere((a) => a.jobId == id);
    if (!_stackOrder.contains(id)) {
      _stackOrder.add(id);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // My Activity — Saved (Bonus A)
  // ---------------------------------------------------------------------

  bool isSaved(String id) => _savedJobIds.contains(id);

  void toggleSaved(String id) {
    if (_savedJobIds.contains(id)) {
      _savedJobIds.remove(id);
    } else {
      _savedJobIds.add(id);
    }
    notifyListeners();
  }

  List<Job> get savedJobs => _savedJobIds.map(jobById).toList(growable: false);

  // ---------------------------------------------------------------------
  // Undo last swipe (Bonus C)
  // ---------------------------------------------------------------------

  bool get canUndo => _lastSwipe != null;

  void undoLastSwipe() {
    final last = _lastSwipe;
    if (last == null) return;
    if (last.direction == SwipeDirection.right) {
      _appliedJobs.removeWhere((a) => a.jobId == last.jobId);
    } else {
      _skippedJobIds.remove(last.jobId);
    }
    if (!_stackOrder.contains(last.jobId)) {
      _stackOrder.insert(0, last.jobId);
    }
    _lastSwipe = null;
    notifyListeners();
  }
}
