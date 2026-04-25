import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/idea.dart';
import '../services/storage_service.dart';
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
      backgroundColor: const Color(0xFF0D1117),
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
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2ECC71).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.lightbulb_rounded,
                          color: Color(0xFF2ECC71),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'IdeaVault',
                        style: GoogleFonts.dmSans(
                          color: const Color(0xFFE6EDF3),
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (_ideas.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF30363D)),
                          ),
                          child: Text(
                            '${_ideas.length} idea${_ideas.length == 1 ? '' : 's'}',
                            style: GoogleFonts.dmMono(
                              color: const Color(0xFF8B949E),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your voice, your ideas.',
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF484F58),
                      fontSize: 14,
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
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _openDictate,
                  icon: const Icon(Icons.mic_rounded,
                      color: Color(0xFF0D1117), size: 22),
                  label: Text(
                    'Dictate Idea',
                    style: GoogleFonts.dmSans(
                      color: const Color(0xFF0D1117),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? (isGreen
                  ? const Color(0xFF2ECC71).withOpacity(0.15)
                  : const Color(0xFF21262D))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? (isGreen
                    ? const Color(0xFF2ECC71).withOpacity(0.4)
                    : const Color(0xFF30363D))
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.dmSans(
                color: selected
                    ? (isGreen
                        ? const Color(0xFF6EE4A0)
                        : const Color(0xFFE6EDF3))
                    : const Color(0xFF484F58),
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? (isGreen
                        ? const Color(0xFF2ECC71).withOpacity(0.2)
                        : const Color(0xFF30363D))
                    : const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.dmMono(
                  color: selected
                      ? (isGreen
                          ? const Color(0xFF6EE4A0)
                          : const Color(0xFFE6EDF3))
                      : const Color(0xFF484F58),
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
              color: const Color(0xFF161B22),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF21262D)),
            ),
            child: Icon(
              isFiltered
                  ? Icons.filter_list_rounded
                  : Icons.lightbulb_outline_rounded,
              color: const Color(0xFF30363D),
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isFiltered ? 'Nothing here yet' : 'No ideas yet',
            style: GoogleFonts.dmSans(
              color: const Color(0xFF8B949E),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFiltered
                ? 'Ideas in this category will appear here'
                : 'Tap Dictate to capture your first idea',
            style: GoogleFonts.dmSans(
              color: const Color(0xFF484F58),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
