import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jobs_data.dart';
import '../models/job.dart';
import '../providers/app_state.dart';
import '../widgets/job_card_visual.dart';
import '../widgets/smart_filter_sheet.dart';
import '../widgets/swipeable_card.dart';
import 'job_detail_screen.dart';
import 'live_scrape_screen.dart';
import 'match_screen.dart';
import 'profile_setup_screen.dart';

/// Screen 2 — Job Stack. The core screen of the app.
///
/// TRICKY PART 2 — CARD STACK RENDERING PERFORMANCE:
/// We never build widgets for all 20 (or however many remain) jobs. Every
/// build only ever slices `appState.stackJobs.take(_visibleCount)` — at
/// most 3 `Job` values, not 20 — off the front of the remaining-jobs list
/// held in [AppState], and only those become widgets. As a card is swiped
/// away it is removed from that list by [AppState.applyJob] /
/// [AppState.skipJob], `notifyListeners()` fires, this screen rebuilds, and
/// the *next* job naturally slides into the `take(3)` window and becomes
/// the new top card. The two cards behind the top one are rendered with
/// `IgnorePointer` (they're not interactive) and cheap `Transform.scale` /
/// `Transform.translate` for the depth effect — no extra state, no extra
/// gesture detectors.
class JobStackScreen extends StatefulWidget {
  const JobStackScreen({super.key});

  @override
  State<JobStackScreen> createState() => _JobStackScreenState();
}

class _JobStackScreenState extends State<JobStackScreen> {
  static const int _visibleCount = 3;
  static const double _cardWidthFraction = 0.9;
  static const double _cardHeight = 500;

  GlobalKey<SwipeableCardState> _topCardKey = GlobalKey<SwipeableCardState>();
  String? _topCardId;

  void _syncTopCardKey(String topId) {
    if (_topCardId != topId) {
      _topCardId = topId;
      _topCardKey = GlobalKey<SwipeableCardState>();
    }
  }

  void _handleSwipedRight(String jobId) {
    final appState = context.read<AppState>();
    final job = jobById(jobId);
    final isMatch = appState.applyJob(jobId);
    if (isMatch) {
      // Runs strictly after the fly-off animation's AnimationStatus.completed
      // callback (see SwipeableCard) — the card is already fully off-screen
      // by the time we get here, so the Match overlay never overlaps it.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MatchScreen(job: job)),
      );
    }
  }

  void _handleSwipedLeft(String jobId) {
    context.read<AppState>().skipJob(jobId);
  }

  void _openDetail(Job job) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)),
    );
  }

  void _showSkippedReview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => const _SkippedReviewSheet(),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => const SmartFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JobSwipe'),
        actions: [
          Consumer<AppState>(
            builder: (context, appState, _) => IconButton(
              tooltip: 'Smart Filter',
              icon: Badge(
                isLabelVisible: appState.hasActiveFilters,
                smallSize: 8,
                child: const Icon(Icons.tune),
              ),
              onPressed: _showFilterSheet,
            ),
          ),
          Consumer<AppState>(
            builder: (context, appState, _) => IconButton(
              tooltip: 'Undo last swipe',
              icon: const Icon(Icons.undo),
              onPressed: appState.canUndo ? appState.undoLastSwipe : null,
            ),
          ),
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileSetupScreen(isEditing: true)),
            ),
          ),
          IconButton(
            tooltip: 'Live Job Feed (experimental — makes real network calls)',
            icon: const Icon(Icons.wifi_tethering, color: Colors.deepOrange),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LiveScrapeScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final stack = appState.stackJobs;
          if (stack.isEmpty) {
            return _EmptyStackView(
              onReviewSkipped: _showSkippedReview,
            );
          }

          final visible = stack.take(_visibleCount).toList();
          _syncTopCardKey(visible.first.id);
          final cardWidth = MediaQuery.of(context).size.width * _cardWidthFraction;

          return Column(
            children: [
              const SizedBox(height: 12),
              Text(
                '${stack.length} job${stack.length == 1 ? '' : 's'} left',
                style: const TextStyle(color: Colors.black45, fontSize: 13),
              ),
              if (appState.hasActiveFilters) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: appState.clearFilters,
                  child: Chip(
                    avatar: const Icon(Icons.tune, size: 16, color: Colors.deepPurple),
                    label: const Text('Filters active · tap to clear'),
                    labelStyle: const TextStyle(fontSize: 11, color: Colors.deepPurple),
                    backgroundColor: Colors.deepPurple.withOpacity(0.08),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: cardWidth,
                    height: _cardHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (int i = visible.length - 1; i >= 0; i--)
                          _buildLayer(i, visible[i]),
                        // Bonus A — on-card "save for later" bookmark. This is
                        // a sibling of SwipeableCard within this Stack, added
                        // *after* (so it paints on top of) the top card —
                        // deliberately NOT nested inside SwipeableCard's own
                        // GestureDetector subtree. A tap landing on this small
                        // icon is captured by IconButton's own opaque hit
                        // test and never reaches the pan GestureDetector
                        // beneath it, so it can't reopen the Tricky Part 1
                        // gesture-arena conflict. See DESIGN_DECISIONS.md.
                        Positioned(
                          top: 16,
                          right: 16,
                          child: _CardBookmarkButton(jobId: visible.first.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildActionBar(),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLayer(int index, Job job) {
    if (index == 0) {
      return SwipeableCard(
        key: _topCardKey,
        job: job,
        onTap: () => _openDetail(job),
        onSwipedRight: _handleSwipedRight,
        onSwipedLeft: _handleSwipedLeft,
      );
    }
    // Cards 2 and 3: dimmed, scaled down, offset up — depth effect only,
    // no gestures, no extra widgets beyond the shared visual.
    //
    // IMPORTANT: the top card (index 0) is unscaled and exactly fills the
    // SizedBox, so it fully covers that whole rectangle. For cards 1/2 to
    // actually be visible poking out from behind it, their upward
    // Transform.translate has to outrun the inward shrink that
    // Transform.scale causes (scale shrinks symmetrically toward the
    // center, including the top edge moving *down*). If the translate is
    // smaller than half the shrunk height, the "peeking" card never
    // escapes the top card's footprint and you just see one card — which
    // is what a too-small offset (relative to the scale step) caused here
    // before. Keeping the scale step modest (0.04) and the translate step
    // comfortably larger (18px) guarantees a visible sliver above the top
    // card for both background cards; `clipBehavior: Clip.none` on the
    // parent Stack (see build()) lets that sliver paint above the
    // SizedBox's own bounds instead of being clipped away.
    final scale = 1 - (index * 0.04);
    final yOffset = -18.0 * index;
    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(0, yOffset),
        child: Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: 1 - (index * 0.25),
            child: JobCardVisual(job: job),
          ),
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.close,
            color: Colors.red,
            onPressed: () => _topCardKey.currentState?.triggerProgrammaticSwipe(false),
          ),
          _ActionButton(
            icon: Icons.check,
            color: Colors.green,
            onPressed: () => _topCardKey.currentState?.triggerProgrammaticSwipe(true),
          ),
        ],
      ),
    );
  }
}

/// Bonus A — bookmark toggle rendered directly on the interactive top card.
/// Deliberately built as its own small `Material` + `IconButton`, positioned
/// as a Stack sibling in `_JobStackScreenState.build()` rather than plumbed
/// through `JobCardVisual`'s `showSaveButton` — that keeps it structurally
/// outside `SwipeableCard`'s pan `GestureDetector` entirely. See the comment
/// at its call site.
class _CardBookmarkButton extends StatelessWidget {
  final String jobId;

  const _CardBookmarkButton({required this.jobId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final saved = appState.isSaved(jobId);
        return Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 2,
          child: IconButton(
            tooltip: saved ? 'Saved' : 'Save for later',
            icon: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              color: saved ? Colors.deepPurple : Colors.black45,
            ),
            onPressed: () => appState.toggleSaved(jobId),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Icon(icon, color: color, size: 32),
        ),
      ),
    );
  }
}

class _EmptyStackView extends StatelessWidget {
  final VoidCallback onReviewSkipped;

  const _EmptyStackView({required this.onReviewSkipped});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.celebration_outlined, size: 72, color: Colors.deepPurple),
            const SizedBox(height: 16),
            const Text(
              "You're all caught up!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              "You've been through every job in the stack. Check My Activity "
              "for what you applied to, or take another look at what you skipped.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onReviewSkipped,
              icon: const Icon(Icons.history),
              label: const Text('Review skipped jobs'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkippedReviewSheet extends StatelessWidget {
  const _SkippedReviewSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<AppState>(
        builder: (context, state, _) {
          final skipped = state.skippedJobs;
          return DraggableScrollableSheet(
            initialChildSize: 0.6,
            maxChildSize: 0.9,
            minChildSize: 0.3,
            expand: false,
            builder: (context, scrollController) {
              if (skipped.isEmpty) {
                return const Center(
                  child: Text('No skipped jobs to review.'),
                );
              }
              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: skipped.length,
                itemBuilder: (context, index) {
                  final job = skipped[index];
                  return Card(
                    child: ListTile(
                      title: Text(job.title),
                      subtitle: Text('${job.company} · ${job.stipend}'),
                      trailing: TextButton(
                        onPressed: () => state.restoreSkippedJob(job.id),
                        child: const Text('Put back'),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
