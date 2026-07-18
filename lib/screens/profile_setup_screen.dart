import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/skills_data.dart';
import '../models/student_profile.dart';
import '../providers/app_state.dart';

/// Screen 1 — Profile Setup.
///
/// Shown once, automatically, the very first time the app is launched
/// (see AppRoot in main.dart, which swaps its `home` widget based on
/// `AppState.hasProfile`). After that, this same screen is reused for the
/// "Edit Profile" flow, reachable only via a dedicated menu action —
/// controlled here by [isEditing].
class ProfileSetupScreen extends StatefulWidget {
  final bool isEditing;

  const ProfileSetupScreen({super.key, this.isEditing = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _collegeController;
  late final TextEditingController _cgpaController;
  late final TextEditingController _resumeController;
  late final TextEditingController _linkedinController;
  late final TextEditingController _githubController;

  String? _branch;
  YearOfStudy? _year;
  final Set<String> _selectedSkills = {};

  bool _nameTouched = false;
  bool _collegeTouched = false;
  bool _cgpaTouched = false;
  bool _resumeTouched = false;
  bool _linkedinTouched = false;
  bool _githubTouched = false;

  @override
  void initState() {
    super.initState();
    final existing = context.read<AppState>().profile;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _collegeController = TextEditingController(text: existing?.college ?? '');
    _cgpaController =
        TextEditingController(text: existing != null ? existing.cgpa.toString() : '');
    _resumeController = TextEditingController(text: existing?.resumeLink ?? '');
    _linkedinController = TextEditingController(text: existing?.linkedInUrl ?? '');
    _githubController = TextEditingController(text: existing?.githubUrl ?? '');
    _branch = existing?.branch;
    _year = existing?.year;
    if (existing != null) _selectedSkills.addAll(existing.skills);

    for (final c in [
      _nameController,
      _collegeController,
      _cgpaController,
      _resumeController,
      _linkedinController,
      _githubController,
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _collegeController.dispose();
    _cgpaController.dispose();
    _resumeController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    super.dispose();
  }

  /// Letters, spaces, apostrophes, hyphens, and periods only — so "Mary-Jane
  /// O'Brien" or "St. Xavier's College" pass, but anything with a digit
  /// ("John3", "College 42") is rejected.
  static final RegExp _lettersOnlyPattern = RegExp(r"^[A-Za-z][A-Za-z .'-]*$");

  bool get _isNameValid => _lettersOnlyPattern.hasMatch(_nameController.text.trim());
  bool get _isCollegeValid => _lettersOnlyPattern.hasMatch(_collegeController.text.trim());
  bool get _isBranchValid => _branch != null;
  bool get _isYearValid => _year != null;

  double? get _parsedCgpa => double.tryParse(_cgpaController.text.trim());

  bool get _isCgpaValid {
    final v = _parsedCgpa;
    return v != null && v >= 0.0 && v <= 10.0;
  }

  bool get _isSkillsValid => _selectedSkills.isNotEmpty;

  /// Resume / LinkedIn / GitHub are optional — an empty field is valid.
  /// But if the student *does* type something, it must actually look like
  /// a link (has an http/https scheme and a host with a dot in it), not
  /// just a random word. This rejects things like "n/a" or "resume.pdf"
  /// while accepting real URLs such as "https://drive.google.com/...".
  static bool _looksLikeUrl(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return true;
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return false;
    if (uri.host.isEmpty || !uri.host.contains('.')) return false;
    return true;
  }

  bool get _isResumeValid => _looksLikeUrl(_resumeController.text);
  bool get _isLinkedinValid => _looksLikeUrl(_linkedinController.text);
  bool get _isGithubValid => _looksLikeUrl(_githubController.text);

  bool get _isFormValid =>
      _isNameValid &&
      _isCollegeValid &&
      _isBranchValid &&
      _isYearValid &&
      _isCgpaValid &&
      _isSkillsValid &&
      _isResumeValid &&
      _isLinkedinValid &&
      _isGithubValid;

  void _handleSubmit() {
    if (!_isFormValid) return;
    final profile = StudentProfile(
      name: _nameController.text.trim(),
      college: _collegeController.text.trim(),
      branch: _branch!,
      year: _year!,
      cgpa: _parsedCgpa!,
      skills: _selectedSkills.toList(),
      resumeLink: _resumeController.text.trim(),
      linkedInUrl: _linkedinController.text.trim(),
      githubUrl: _githubController.text.trim(),
    );
    context.read<AppState>().setProfile(profile);
    if (widget.isEditing) {
      Navigator.of(context).pop();
    }
    // First-run case: AppRoot's Consumer<AppState> automatically swaps
    // `home` from ProfileSetupScreen to HomeShell once hasProfile flips
    // to true — no manual navigation needed here.
  }

  /// Logout only exists in the Edit Profile flow. It doesn't clear the
  /// profile or swipe progress — it's a session gate, not real
  /// authentication (see `AppState.logout`) — so logging back in from the
  /// Welcome screen drops the student right back where they left off.
  ///
  /// `popUntil((route) => route.isFirst)` is required here, not just
  /// `AppState.logout()` alone: this screen was reached by *pushing* a
  /// route on top of HomeShell, so simply flipping `isLoggedIn` would swap
  /// what's underneath without dismissing this pushed route — the student
  /// would still be looking at Edit Profile. Popping back to the root
  /// route first means AppRoot's reactive rebuild (already showing
  /// WelcomeScreen, since `logout()` already ran) is what the student
  /// actually lands on.
  void _handleLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
          "You'll be taken back to the welcome screen. Your profile and "
          "swipe activity stay saved for next time.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AppState>().logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Profile' : 'Set up your profile'),
        automaticallyImplyLeading: widget.isEditing,
        actions: widget.isEditing
            ? [
                IconButton(
                  tooltip: 'Logout',
                  icon: const Icon(Icons.logout),
                  onPressed: _handleLogout,
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            if (!widget.isEditing) ...[
              const Text(
                'One profile. Infinite applications.',
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 20),
            ],
            _sectionLabel('Name'),
            TextField(
              controller: _nameController,
              // Digits can't even be typed or pasted in; the validator
              // below is a second line of defense against other stray
              // symbols (numbers are the specific "not a name" signal).
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[0-9]'))],
              onChanged: (_) => setState(() => _nameTouched = true),
              onTapOutside: (_) => setState(() => _nameTouched = true),
              decoration: InputDecoration(
                hintText: 'Your full name',
                border: const OutlineInputBorder(),
                errorText: _nameTouched && !_isNameValid
                    ? 'Letters only — no numbers or symbols'
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _sectionLabel('College'),
            TextField(
              controller: _collegeController,
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[0-9]'))],
              onChanged: (_) => setState(() => _collegeTouched = true),
              onTapOutside: (_) => setState(() => _collegeTouched = true),
              decoration: InputDecoration(
                hintText: 'Your college name',
                border: const OutlineInputBorder(),
                errorText: _collegeTouched && !_isCollegeValid
                    ? 'Letters only — no numbers or symbols'
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _sectionLabel('Branch'),
            DropdownButtonFormField<String>(
              value: _branch,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              hint: const Text('Select branch'),
              items: kBranches
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (v) => setState(() => _branch = v),
            ),
            const SizedBox(height: 18),
            _sectionLabel('Year of Study'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: YearOfStudy.values.map((y) {
                final selected = _year == y;
                return ChoiceChip(
                  label: Text(y.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _year = y),
                  selectedColor: Theme.of(context).colorScheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            _sectionLabel('CGPA'),
            TextField(
              controller: _cgpaController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _cgpaTouched = true),
              onTapOutside: (_) => setState(() => _cgpaTouched = true),
              decoration: InputDecoration(
                hintText: 'e.g. 8.4',
                border: const OutlineInputBorder(),
                errorText: _cgpaTouched && !_isCgpaValid
                    ? 'Enter a value between 0.0 and 10.0'
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _sectionLabel('Skills (select at least 1)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kAllSkills.map((skill) {
                final selected = _selectedSkills.contains(skill);
                return FilterChip(
                  label: Text(skill),
                  selected: selected,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _selectedSkills.add(skill);
                    } else {
                      _selectedSkills.remove(skill);
                    }
                  }),
                  selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).colorScheme.primary,
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            _sectionLabel('Resume link (optional)'),
            TextField(
              controller: _resumeController,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() => _resumeTouched = true),
              onTapOutside: (_) => setState(() => _resumeTouched = true),
              decoration: InputDecoration(
                hintText: 'https://drive.google.com/...',
                border: const OutlineInputBorder(),
                errorText: _resumeTouched && !_isResumeValid
                    ? 'Enter a full link starting with https://, or leave blank'
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _sectionLabel('LinkedIn (optional)'),
            TextField(
              controller: _linkedinController,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() => _linkedinTouched = true),
              onTapOutside: (_) => setState(() => _linkedinTouched = true),
              decoration: InputDecoration(
                hintText: 'https://linkedin.com/in/...',
                border: const OutlineInputBorder(),
                errorText: _linkedinTouched && !_isLinkedinValid
                    ? 'Enter a full link starting with https://, or leave blank'
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _sectionLabel('GitHub (optional)'),
            TextField(
              controller: _githubController,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() => _githubTouched = true),
              onTapOutside: (_) => setState(() => _githubTouched = true),
              decoration: InputDecoration(
                hintText: 'https://github.com/...',
                border: const OutlineInputBorder(),
                errorText: _githubTouched && !_isGithubValid
                    ? 'Enter a full link starting with https://, or leave blank'
                    : null,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                // Truly disabled (onPressed: null) until every required
                // field is valid — the button's enabled state is derived
                // live from `_isFormValid` on every rebuild, so it flips
                // the instant the last required field becomes valid.
                onPressed: _isFormValid ? _handleSubmit : null,
                child: Text(widget.isEditing ? 'Save Changes' : 'Start Swiping'),
              ),
            ),
            if (!_isFormValid) ...[
              const SizedBox(height: 10),
              Text(
                'Missing: ${_missingFieldsSummary()}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _missingFieldsSummary() {
    final missing = <String>[];
    if (!_isNameValid) missing.add('Name');
    if (!_isCollegeValid) missing.add('College');
    if (!_isBranchValid) missing.add('Branch');
    if (!_isYearValid) missing.add('Year of study');
    if (!_isCgpaValid) missing.add('Valid CGPA (0.0–10.0)');
    if (!_isSkillsValid) missing.add('At least 1 skill');
    if (!_isResumeValid) missing.add('Valid resume link (or blank)');
    if (!_isLinkedinValid) missing.add('Valid LinkedIn link (or blank)');
    if (!_isGithubValid) missing.add('Valid GitHub link (or blank)');
    return missing.join(', ');
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      );
}
