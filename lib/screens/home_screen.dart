import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../models/idea.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/idea_card.dart';
import 'dictate_screen.dart';

enum IdeaFilter { all, pending, done }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  final _uuid = const Uuid();
  List<Idea> _ideas = [];
  IdeaFilter _filter = IdeaFilter.all;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadIdeas();
  }

  Future<void> _loadIdeas() async {
    final ideas = await _storage.loadIdeas();
    setState(() {
      _ideas = ideas;
      _loading = false;
    });
  }

  Future<void> _saveIdeas() async {
    await _storage.saveIdeas(_ideas);
  }

  Future<void> _openDictate() async {
    final result = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const DictateScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
      ),
    );

    if (result != null && result.isNotEmpty) {
      final newIdea = Idea(
        id: _uuid.v4(),
        text: result,
        createdAt: DateTime.now(),
      );
      setState(() => _ideas.insert(0, newIdea));
      await _saveIdeas();
    }
  }

  Future<void> _toggleIdea(String id) async {
    setState(() {
      final idx = _ideas.indexWhere((e) => e.id == id);
      if (idx != -1) {
        _ideas[idx] = _ideas[idx].copyWith(
          isCompleted: !_ideas[idx].isCompleted,
        );
      }
    });
    await _saveIdeas();
  }

  Future<void> _deleteIdea(String id) async {
    setState(() => _ideas.removeWhere((e) => e.id == id));
    await _saveIdeas();
  }

  List<Idea> get _filteredIdeas {
    switch (_filter) {
      case IdeaFilter.pending:
        return _ideas.where((e) => !e.isCompleted).toList();
      case IdeaFilter.done:
        return _ideas.where((e) => e.isCompleted).toList();
      case IdeaFilter.all:
        return _ideas;
    }
  }

  int get _pendingCount => _ideas.where((e) => !e.isCompleted).length;
  int get _doneCount => _ideas.where((e) => e.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredIdeas;

    return Scaffold(
      backgroundColor: AppTheme.background(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.terracotta.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.lightbulb_rounded,
                          color: AppColors.terracotta,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'IdeaVault',
                        style: AppTheme.headline(context).copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          AppTheme.isDark(context) ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: AppTheme.textSecondary(context),
                        ),
                        onPressed: AppTheme.toggleTheme,
                      ),
                      const SizedBox(width: 8),
                      if (_ideas.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surface(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.border(context)),
                          ),
                          child: Text(
                            '${_ideas.length} idea${_ideas.length == 1 ? '' : 's'}',
                            style: AppTheme.sans(context).copyWith(
                              color: AppTheme.textSecondary(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your voice, your ideas.',
                    style: AppTheme.body(context).copyWith(
                      color: AppTheme.textSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            // Filter tabs
            if (_ideas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      count: _ideas.length,
                      selected: _filter == IdeaFilter.all,
                      onTap: () => setState(() => _filter = IdeaFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Pending',
                      count: _pendingCount,
                      selected: _filter == IdeaFilter.pending,
                      onTap: () =>
                          setState(() => _filter = IdeaFilter.pending),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Done',
                      count: _doneCount,
                      selected: _filter == IdeaFilter.done,
                      onTap: () => setState(() => _filter = IdeaFilter.done),
                      isGreen: true,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

            if (_ideas.isNotEmpty) const SizedBox(height: 16),

            // Content
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2ECC71),
                        strokeWidth: 2,
                      ),
                    )
                  : filtered.isEmpty
                      ? _EmptyState(
                          filter: _filter,
                          onDictate: _openDictate,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => IdeaCard(
                            key: ValueKey(filtered[i].id),
                            idea: filtered[i],
                            index: i,
                            onToggle: () => _toggleIdea(filtered[i].id),
                            onDelete: () => _deleteIdea(filtered[i].id),
                          ),
                        ),
            ),

            // Dictate button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _openDictate,
                  icon: const Icon(Icons.mic_rounded,
                      color: AppColors.ivory, size: 20),
                  label: Text(
                    'Dictate Idea',
                    style: AppTheme.sans(context).copyWith(
                      color: AppColors.ivory,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                    shadowColor: Colors.transparent,
                  ).copyWith(
                    overlayColor: WidgetStateProperty.all(Colors.black12),
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final bool isGreen;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.isGreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final accentColor = isDark ? AppColors.coralAccent : AppColors.terracotta;
    final secondaryBg = isDark ? AppColors.darkSurface : AppColors.warmSand;
    final secondaryBorder = isDark ? AppColors.darkWarm : AppColors.borderWarm;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? (isGreen
                  ? accentColor.withValues(alpha: 0.15)
                  : secondaryBg)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? (isGreen
                    ? accentColor.withValues(alpha: 0.4)
                    : secondaryBorder)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTheme.sans(context).copyWith(
                color: selected
                    ? (isGreen
                        ? accentColor
                        : AppTheme.textPrimary(context))
                    : AppTheme.textSecondary(context),
                fontSize: 13,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? (isGreen
                        ? accentColor.withValues(alpha: 0.2)
                        : (isDark ? AppColors.anthropicNearBlack : AppColors.pureWhite))
                    : AppTheme.surface(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: AppTheme.sans(context).copyWith(
                  color: selected
                      ? (isGreen
                          ? accentColor
                          : AppTheme.textPrimary(context))
                      : AppTheme.textTertiary(context),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IdeaFilter filter;
  final VoidCallback onDictate;

  const _EmptyState({required this.filter, required this.onDictate});

  @override
  Widget build(BuildContext context) {
    final isFiltered = filter != IdeaFilter.all;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surface(context),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border(context)),
            ),
            child: Icon(
              isFiltered
                  ? Icons.filter_list_rounded
                  : Icons.lightbulb_outline_rounded,
              color: AppTheme.textTertiary(context),
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isFiltered ? 'Nothing here yet' : 'No ideas yet',
            style: AppTheme.headline(context).copyWith(
              color: AppTheme.textPrimary(context),
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFiltered
                ? 'Ideas in this category will appear here'
                : 'Tap Dictate to capture your first idea',
            style: AppTheme.body(context).copyWith(
              color: AppTheme.textSecondary(context),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
