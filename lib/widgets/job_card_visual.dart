import 'package:flutter/material.dart';

import '../models/job.dart';

Color workModeColor(WorkMode mode) {
  switch (mode) {
    case WorkMode.remote:
      return Colors.teal;
    case WorkMode.hybrid:
      return Colors.deepPurple;
    case WorkMode.onsite:
      return Colors.orange.shade800;
  }
}

/// The visual body of a job card — shared between the interactive top card
/// in [SwipeableCard] and the dimmed cards 2/3 behind it in the stack, so
/// the whole stack looks visually consistent.
class JobCardVisual extends StatelessWidget {
  final Job job;
  final bool showSaveButton;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  const JobCardVisual({
    super.key,
    required this.job,
    this.showSaveButton = false,
    this.isSaved = false,
    this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    final modeColor = workModeColor(job.workMode);
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Company logo placeholder — colored circle with initial.
              CircleAvatar(
                radius: 26,
                backgroundColor: modeColor.withOpacity(0.15),
                child: Text(
                  job.company.isNotEmpty ? job.company[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: modeColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.company,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      job.stipend,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
              if (showSaveButton)
                IconButton(
                  onPressed: onToggleSave,
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? Colors.deepPurple : Colors.black45,
                  ),
                  tooltip: isSaved ? 'Saved' : 'Save for later',
                ),
            ],
          ),
          const SizedBox(height: 18),
          // Role title dominates the card — clear info hierarchy.
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: modeColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on, size: 14, color: modeColor),
                const SizedBox(width: 4),
                Text(
                  job.locationLabel,
                  style: TextStyle(
                    color: modeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Text(
            'Top skills',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: job.topSkills
                .map(
                  (skill) => Chip(
                    label: Text(skill),
                    backgroundColor: Colors.grey.shade100,
                    labelStyle: const TextStyle(fontSize: 12),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Tap card for full details',
              style: TextStyle(fontSize: 11, color: Colors.black38, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}
