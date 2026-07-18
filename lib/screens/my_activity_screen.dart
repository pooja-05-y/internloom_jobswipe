import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jobs_data.dart';
import '../models/applied_job.dart';
import '../providers/app_state.dart';
import '../widgets/status_chip.dart';

/// Screen 4 — My Activity. Two tabs: Applied and Saved.
///
/// Reads everything from [AppState] via `Consumer` / `context.watch` — the
/// same instance the Job Stack screen mutates — so a job applied to on
/// Screen 2 shows up here immediately, and a withdrawal here immediately
/// frees the job up again on Screen 2. See Tricky Part 3 in
/// `providers/app_state.dart`.
class MyActivityScreen extends StatefulWidget {
  final int initialTabIndex;

  const MyActivityScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Activity'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Applied'),
            Tab(text: 'Saved'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _AppliedTab(),
          _SavedTab(),
        ],
      ),
    );
  }
}

class _AppliedTab extends StatelessWidget {
  const _AppliedTab();

  void _confirmWithdraw(BuildContext context, AppState appState, AppliedJob applied) {
    final job = jobById(applied.jobId);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Withdraw application?'),
        content: Text('This removes "${job.title}" from Applied and returns it to the '
            'end of your Job Stack.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              appState.withdrawApplication(applied.jobId);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Withdraw', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final applied = appState.appliedJobs;
        if (applied.isEmpty) {
          return const _EmptyActivityState(
            message: "You haven't applied to anything yet. Go back and start swiping!",
          );
        }
        final dateFormat = DateFormat('MMM d, yyyy');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: applied.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final entry = applied[index];
            final job = jobById(entry.jobId);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(job.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text('${job.company} · ${job.stipend}',
                              style: const TextStyle(color: Colors.black54, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Applied ${dateFormat.format(entry.dateApplied)}',
                              style: const TextStyle(color: Colors.black38, fontSize: 11)),
                          const SizedBox(height: 8),
                          StatusChip(status: entry.status),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black45),
                      tooltip: 'Withdraw application',
                      onPressed: () => _confirmWithdraw(context, appState, entry),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SavedTab extends StatelessWidget {
  const _SavedTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final saved = appState.savedJobs;
        if (saved.isEmpty) {
          return const _EmptyActivityState(
            message: 'No saved jobs yet. Tap the bookmark icon on a job card to save it '
                'for later without applying or skipping.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: saved.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final job = saved[index];
            return Card(
              child: ListTile(
                title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${job.company} · ${job.locationLabel} · ${job.stipend}'),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark, color: Colors.deepPurple),
                  tooltip: 'Remove from saved',
                  onPressed: () => appState.toggleSaved(job.id),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyActivityState extends StatelessWidget {
  final String message;

  const _EmptyActivityState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 56, color: Colors.black26),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
