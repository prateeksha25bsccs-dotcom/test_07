import 'package:material_ui/material_ui.dart';

import '../data/activities_catalog.dart';
import '../data/strengths_catalog.dart';
import '../models/strength_log.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/strength_chip.dart';

/// Features 7, 8, 17 & 23: study, work and workplace development activities
/// with search and strength filtering.
class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String _strengthFilter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final int completed = controller.completedActivityIds.length;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: <Widget>[
            GradientHeader(
              title: 'Strength Activities',
              subtitle: 'Turn your character strengths into everyday action',
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.check_circle_outline_rounded,
                          color: AppPalette.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$completed of ${kAllActivities.length} activities completed',
                        style: const TextStyle(
                          color: AppPalette.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                TextField(
                  controller: _search,
                  onChanged: (String value) =>
                      setState(() => _query = value),
                  style: const TextStyle(color: AppPalette.deepPurple),
                  decoration: InputDecoration(
                    hintText: 'Search activities…',
                    hintStyle: TextStyle(
                        color: AppPalette.deepPurple.withValues(alpha: 0.65)),
                    prefixIcon:
                        const Icon(Icons.search_rounded, color: AppPalette.purple),
                    filled: true,
                    fillColor: AppPalette.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.filter_list_rounded,
                      size: 18, color: AppPalette.purple),
                  const SizedBox(width: 6),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _strengthFilter,
                      underline: const SizedBox.shrink(),
                      items: <String>[
                        'All',
                        ...kStrengths.map((s) => s.name),
                      ].map((String name) {
                        return DropdownMenuItem<String>(
                          value: name,
                          child: Text(
                            name == 'All' ? 'All strengths' : name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (String? value) => setState(
                          () => _strengthFilter = value ?? 'All'),
                    ),
                  ),
                ],
              ),
            ),
            const TabBar(
              tabs: <Widget>[
                Tab(text: 'Study', icon: Icon(Icons.school_outlined)),
                Tab(text: 'Work', icon: Icon(Icons.work_outline_rounded)),
                Tab(text: 'Workplace', icon: Icon(Icons.groups_outlined)),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  _ActivityList(
                    source: kActivities,
                    contextFilter: LogContext.study,
                    query: _query,
                    strengthFilter: _strengthFilter,
                  ),
                  _ActivityList(
                    source: kActivities,
                    contextFilter: LogContext.work,
                    query: _query,
                    strengthFilter: _strengthFilter,
                  ),
                  _ActivityList(
                    source: kWorkplaceActivities,
                    contextFilter: LogContext.work,
                    query: _query,
                    strengthFilter: _strengthFilter,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  final List<StrengthActivity> source;
  final LogContext contextFilter;
  final String query;
  final String strengthFilter;

  const _ActivityList({
    required this.source,
    required this.contextFilter,
    required this.query,
    required this.strengthFilter,
  });

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final List<String> top = controller.topStrengthIds;
    final String needle = query.trim().toLowerCase();
    final List<StrengthActivity> activities = source.where((StrengthActivity a) {
      if (a.context != contextFilter) return false;
      if (strengthFilter != 'All' && strengthName(a.strengthId) != strengthFilter) {
        return false;
      }
      if (needle.isEmpty) return true;
      return '${a.title} ${a.description} ${strengthName(a.strengthId)}'
          .toLowerCase()
          .contains(needle);
    }).toList()
      ..sort((StrengthActivity a, StrengthActivity b) {
        final int rankA = top.indexOf(a.strengthId);
        final int rankB = top.indexOf(b.strengthId);
        final int aKey = rankA == -1 ? 99 : rankA;
        final int bKey = rankB == -1 ? 99 : rankB;
        return aKey.compareTo(bKey);
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              top.isEmpty
                  ? 'Take the quiz to prioritise your top strengths here.'
                  : 'Shown first: activities matched to your Top 5 strengths.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 12),
            if (activities.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No activities match your filters.')),
              ),
            for (final StrengthActivity activity in activities) ...<Widget>[
              _ActivityCard(activity: activity),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final StrengthActivity activity;

  const _ActivityCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final bool done = controller.isActivityCompleted(activity.id);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        activity.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              decoration: done ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          StrengthChip(
                              strengthId: activity.strengthId, compact: true),
                          if (kWorkplaceFocusAreas.containsKey(activity.id))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppPalette.blue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                kWorkplaceFocusAreas[activity.id]!,
                                style: const TextStyle(
                                  color: AppPalette.blue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () async {
                    await controller.toggleActivity(activity);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            done
                                ? 'Removed from your activity log.'
                                : 'Well done! Saved to your progress.',
                          ),
                        ),
                      );
                    }
                  },
                  tooltip: done ? 'Mark as not done' : 'Mark done',
                  icon: Icon(
                    done ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: done ? Colors.green : scheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(activity.description,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(Icons.schedule_rounded, size: 15, color: scheme.primary),
                const SizedBox(width: 5),
                Text('${activity.minutes} min',
                    style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                Text(
                  done ? 'Completed' : 'Tap check to log',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: done
                            ? Colors.green
                            : scheme.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
