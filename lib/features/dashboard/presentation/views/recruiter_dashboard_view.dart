import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../recruiter/presentation/providers/recruiter_provider.dart';
import '../../../recruiter/presentation/views/candidate_profile_viewer_view.dart';

class RecruiterDashboardView extends ConsumerStatefulWidget {
  const RecruiterDashboardView({super.key});

  @override
  ConsumerState<RecruiterDashboardView> createState() => _RecruiterDashboardViewState();
}

class _RecruiterDashboardViewState extends ConsumerState<RecruiterDashboardView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Predefined skills recruiter can filter by
  final List<String> _availableFilterSkills = [
    'Flutter',
    'Firebase',
    'REST API',
    'Blockchain',
    'Solidity',
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull;
    final searchResultsAsync = ref.watch(recruiterSearchResultsProvider);
    final shortlistAsync = ref.watch(recruiterShortlistProvider);
    final selectedSkills = ref.watch(recruiterSearchSkillsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'RECRUITER SUITE',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.accent,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.accent,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Talent Search', icon: Icon(Icons.search_rounded, size: 20)),
              Tab(text: 'Shortlisted', icon: Icon(Icons.star_rounded, size: 20)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
              onPressed: () {
                ref.read(authControllerProvider.notifier).logout();
              },
            ),
          ],
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              // TALENT SEARCH TAB
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recruiter Welcome Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${user?.name ?? 'Recruiter'}',
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.companyName != null ? 'Hiring Partner at ${user!.companyName}' : 'Verified Hiring Partner',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search candidate name or email...',
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(recruiterSearchQueryProvider.notifier).state = '';
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        ref.read(recruiterSearchQueryProvider.notifier).state = val;
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Skill filters chips row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filter by Verified Skills:',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _availableFilterSkills.map((skill) {
                              final isSelected = selectedSkills.contains(skill);
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: FilterChip(
                                  selected: isSelected,
                                  backgroundColor: AppColors.surface,
                                  selectedColor: AppColors.accent.withOpacity(0.15),
                                  checkmarkColor: AppColors.accent,
                                  side: BorderSide(
                                    color: isSelected ? AppColors.accent : AppColors.border,
                                  ),
                                  label: Text(
                                    skill,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                                  onSelected: (selected) {
                                    final list = List<String>.from(selectedSkills);
                                    if (selected) {
                                      list.add(skill);
                                    } else {
                                      list.remove(skill);
                                    }
                                    ref.read(recruiterSearchSkillsProvider.notifier).state = list;
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search Results Feed
                  Expanded(
                    child: searchResultsAsync.when(
                      data: (candidates) {
                        if (candidates.isEmpty) {
                          return _buildEmptyState(
                            'No candidates match your query',
                            'Try altering filters or search criteria. Only Student accounts will appear.',
                            Icons.people_outline_rounded,
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                          itemCount: candidates.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final candidate = candidates[index];
                            return _buildCandidateCard(candidate);
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
                      error: (err, stack) => Center(child: Text('Error: $err')),
                    ),
                  ),
                ],
              ),

              // SHORTLISTED TAB
              shortlistAsync.when(
                data: (shortlisted) {
                  if (shortlisted.isEmpty) {
                    return _buildEmptyState(
                      'No saved candidates',
                      'Open candidate profiles and click the Star icon to shortlist them for hiring pipelines.',
                      Icons.star_outline_rounded,
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(24.0),
                    itemCount: shortlisted.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final candidate = shortlisted[index];
                      return _buildCandidateCard(candidate);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
                error: (err, stack) => Center(child: Text('Error: $err')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCandidateCard(UserModel candidate) {
    final shortlist = ref.watch(recruiterShortlistProvider).valueOrNull ?? [];
    final isShortlisted = shortlist.any((u) => u.uid == candidate.uid);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.accent.withOpacity(0.1),
                radius: 22,
                child: const Icon(Icons.person_rounded, color: AppColors.accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          candidate.name,
                          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_rounded, color: AppColors.success, size: 14),
                      ],
                    ),
                    Text(
                      candidate.email,
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isShortlisted ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isShortlisted ? AppColors.warning : AppColors.textSecondary,
                ),
                onPressed: () {
                  ref.read(recruiterShortlistProvider.notifier).toggleShortlist(candidate.uid);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CandidateProfileViewerView(candidate: candidate),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.accent),
                    minimumSize: const Size(double.infinity, 42),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('View Skill Passport'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.outfit(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
