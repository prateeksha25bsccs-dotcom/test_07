import 'package:material_ui/material_ui.dart';

import '../data/strengths_catalog.dart';
import '../models/strength.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import 'strength_detail_screen.dart';

/// Features 5, 13, 14 & 23: 24-strength library with search, category filter
/// and tappable strength detail cards.
class StrengthsScreen extends StatefulWidget {
  const StrengthsScreen({super.key});

  @override
  State<StrengthsScreen> createState() => _StrengthsScreenState();
}

class _StrengthsScreenState extends State<StrengthsScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _search = TextEditingController();
  String _query = '';

  List<Strength> get _visible =>
      searchStrengths(_query, category: _selectedCategory);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const GradientHeader(
              title: 'Strength Library',
              subtitle: '24 character strengths across 6 virtue categories',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      controller: _search,
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'Search strengths, descriptions or tips…',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: <Widget>[
                          for (final String category
                              in <String>['All', ...kVirtueCategories])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: _selectedCategory == category,
                                selectedColor: AppPalette.purple,
                                labelStyle: TextStyle(
                                  color: _selectedCategory == category
                                      ? AppPalette.white
                                      : null,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) => setState(
                                    () => _selectedCategory = category),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${_visible.length} strength${_visible.length == 1 ? '' : 's'}  •  Tap any card for meaning, benefits and real-life applications',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (_visible.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text('No strengths match your search.'),
                        ),
                      ),
                    for (final Strength strength in _visible) ...<Widget>[
                      _StrengthCategoryCard(strength: strength),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StrengthCategoryCard extends StatelessWidget {
  final Strength strength;

  const _StrengthCategoryCard({required this.strength});

  @override
  Widget build(BuildContext context) {
    final Color color =
        AppPalette.strengthColors[strength.colorIndex % AppPalette.strengthColors.length];
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => StrengthDetailScreen(strength: strength),
          ),
        ),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          strength.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          strength.category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 12),
              Text(strength.description, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Study: ${strength.studyTip}',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text('Work: ${strength.workTip}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
