import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/app_state.dart';
import '../widgets/job_card_visual.dart';
import 'match_screen.dart';

/// Screen 3 — Job Detail. Opened by tapping the top card in the stack.
/// Shows the full listing and lets the student apply or skip directly,
/// without returning to the stack first.
class JobDetailScreen extends StatefulWidget {
  final Job job;

  const JobDetailScreen({super.key, required this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _busy = false;

  Future<void> _handleApply() async {
    if (_busy) return;
    setState(() => _busy = true);
    final appState = context.read<AppState>();
    final isMatch = appState.applyJob(widget.job.id);

    // "Brief confirmation animation" before navigating back, per spec.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Application sent ✓'),
        duration: Duration(milliseconds: 500),
      ),
    );
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.of(context).pop();
    if (isMatch) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MatchScreen(job: widget.job)),
      );
    }
  }

  void _handleSkip() {
    context.read<AppState>().skipJob(widget.job.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        // Default back button — returns to Job Stack without applying or
        // skipping; the card simply remains in the stack since neither
        // AppState.applyJob nor AppState.skipJob was ever called.
        actions: [
          Consumer<AppState>(
            builder: (context, appState, _) => IconButton(
              icon: Icon(
                appState.isSaved(job.id) ? Icons.bookmark : Icons.bookmark_border,
              ),
              tooltip: 'Save for later',
              onPressed: () => appState.toggleSaved(job.id),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                child: JobCardVisual(job: job),
              ),
              const SizedBox(height: 24),
              _row('Company', job.company),
              _row('Location', job.locationLabel),
              _row('Stipend', job.stipend),
              _row('Duration', job.duration),
              const SizedBox(height: 16),
              const Text('About this role',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(job.description, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 20),
              const Text('Required skills',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _skillWrap(job.requiredSkills, filled: true),
              if (job.preferredSkills.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Preferred skills',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _skillWrap(job.preferredSkills, filled: false),
              ],
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _handleSkip,
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Skip'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _handleApply,
                      icon: const Icon(Icons.check),
                      label: const Text('Apply'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: const TextStyle(color: Colors.black54)),
            ),
            Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );

  Widget _skillWrap(List<String> skills, {required bool filled}) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: skills
            .map(
              (s) => Chip(
                label: Text(s),
                backgroundColor: filled ? Colors.deepPurple.shade50 : Colors.grey.shade100,
              ),
            )
            .toList(),
      );
}
