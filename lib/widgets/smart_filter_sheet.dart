import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/jobs_data.dart';
import '../data/skills_data.dart';
import '../models/job.dart';
import '../providers/app_state.dart';

/// Bonus B — Smart Filter bottom sheet.
///
/// Lets the student narrow by Work Mode, stipend range and skills. Filters
/// never remove a job from the stack — [AppState.applyFilters] only
/// re-sorts `stackJobs` so matching jobs surface first (see the scoring
/// writeup in `app_state.dart` / DESIGN_DECISIONS.md). Edits here are
/// staged locally and only committed to [AppState] (and therefore persisted
/// until explicitly cleared) when "Apply Filters" is pressed.
class SmartFilterSheet extends StatefulWidget {
  const SmartFilterSheet({super.key});

  @override
  State<SmartFilterSheet> createState() => _SmartFilterSheetState();
}

class _SmartFilterSheetState extends State<SmartFilterSheet> {
  late Set<WorkMode> _workModes;
  late Set<String> _skills;
  late RangeValues _stipendRange;
  late int _minStipend;
  late int _maxStipend;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _workModes = Set.of(appState.filterWorkModes);
    _skills = Set.of(appState.filterSkills);

    final bounds = computeStipendBounds();
    _minStipend = bounds.min;
    _maxStipend = bounds.max <= bounds.min ? bounds.min + 1 : bounds.max;

    final current = appState.filterStipendRange;
    _stipendRange = current != null
        ? RangeValues(current.min.toDouble(), current.max.toDouble())
        : RangeValues(_minStipend.toDouble(), _maxStipend.toDouble());
  }

  bool get _stipendRangeChanged =>
      _stipendRange.start > _minStipend.toDouble() || _stipendRange.end < _maxStipend.toDouble();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Smart Filter',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Matching jobs move to the top of your stack — nothing gets '
                'removed, and filters stay on until you clear them.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 20),
              const Text('Work Mode', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: WorkMode.values.map((mode) {
                  final selected = _workModes.contains(mode);
                  return FilterChip(
                    label: Text(mode.label),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _workModes.add(mode);
                      } else {
                        _workModes.remove(mode);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Stipend range: ₹${_stipendRange.start.round()} – '
                '₹${_stipendRange.end.round()}/mo',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              RangeSlider(
                values: _stipendRange,
                min: _minStipend.toDouble(),
                max: _maxStipend.toDouble(),
                divisions: (((_maxStipend - _minStipend) / 500).round()).clamp(1, 100).toInt(),
                labels: RangeLabels(
                  '₹${_stipendRange.start.round()}',
                  '₹${_stipendRange.end.round()}',
                ),
                onChanged: (v) => setState(() => _stipendRange = v),
              ),
              const Text(
                'Only applies to the original stipend-based internships — '
                'real-sourced listings with undisclosed salary aren\'t '
                'affected either way.',
                style: TextStyle(color: Colors.black45, fontSize: 11),
              ),
              const SizedBox(height: 16),
              const Text('Skills', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kAllSkills.map((skill) {
                  final selected = _skills.contains(skill);
                  return FilterChip(
                    label: Text(skill),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _skills.add(skill);
                      } else {
                        _skills.remove(skill);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<AppState>().clearFilters();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Clear Filters'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AppState>().applyFilters(
                              workModes: _workModes,
                              skills: _skills,
                              stipendRange: _stipendRangeChanged
                                  ? StipendRange(
                                      _stipendRange.start.round(),
                                      _stipendRange.end.round(),
                                    )
                                  : null,
                            );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Apply Filters'),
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
}
