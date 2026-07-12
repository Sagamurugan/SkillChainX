import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../student/domain/models/student_models.dart';
import '../../../student/presentation/providers/student_provider.dart';
import '../providers/recruiter_provider.dart';

class CandidateProfileViewerView extends ConsumerWidget {
  final UserModel candidate;

  const CandidateProfileViewerView({super.key, required this.candidate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortlist = ref.watch(recruiterShortlistProvider).valueOrNull ?? [];
    final isShortlisted = shortlist.any((u) => u.uid == candidate.uid);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'CANDIDATE PASSPORT',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.accent,
            ),
          ),
          actions: [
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
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.accent,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Overview', icon: Icon(Icons.analytics_rounded, size: 20)),
              Tab(text: 'Credentials', icon: Icon(Icons.workspace_premium_rounded, size: 20)),
              Tab(text: 'Timeline', icon: Icon(Icons.polyline_rounded, size: 20)),
              Tab(text: 'Experience', icon: Icon(Icons.code_rounded, size: 20)),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildOverviewTab(context, ref),
              _buildCredentialsTab(ref),
              _buildTimelineTab(ref),
              _buildExperienceTab(ref),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== OVERVIEW TAB ====================
  Widget _buildOverviewTab(BuildContext context, WidgetRef ref) {
    final skillDnaAsync = ref.watch(candidateSkillDnaProvider(candidate.uid));
    final certsAsync = ref.watch(candidateCertificatesProvider(candidate.uid));
    final projectsAsync = ref.watch(candidateProjectsProvider(candidate.uid));

    final verifiedCount = certsAsync.valueOrNull?.where((c) => c.status == CertificateStatus.verified).length ?? 0;
    final projectCount = projectsAsync.valueOrNull?.length ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Passport Info Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.accent.withOpacity(0.1),
                  child: const Icon(Icons.person_rounded, color: AppColors.accent, size: 36),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            candidate.name,
                            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.verified_rounded, color: AppColors.success, size: 10),
                                SizedBox(width: 4),
                                Text(
                                  'POLYGON',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.success),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        candidate.email,
                        style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quick metrics
          Row(
            children: [
              Expanded(
                child: _buildMetricCard('Verified Credentials', '$verifiedCount', Icons.shield_rounded, AppColors.success),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard('Project Repos', '$projectCount', Icons.code_rounded, AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Skill DNA section
          Text(
            'AI Skill DNA Map',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),

          skillDnaAsync.when(
            data: (skillDna) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 100,
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  final keys = skillDna.keys.toList();
                                  if (value.toInt() < keys.length) {
                                    final label = keys[value.toInt()];
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        label.substring(0, label.length > 5 ? 5 : label.length),
                                        style: GoogleFonts.inter(fontSize: 9, color: AppColors.textSecondary),
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          barGroups: skillDna.entries.map((entry) {
                            final index = skillDna.keys.toList().indexOf(entry.key);
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value,
                                  gradient: const LinearGradient(
                                    colors: [AppColors.accent, AppColors.secondary],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  width: 12,
                                  borderRadius: BorderRadius.circular(4),
                                  backDrawRodData: BackgroundBarChartRodData(
                                    show: true,
                                    toY: 100,
                                    color: AppColors.border.withOpacity(0.2),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: skillDna.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = skillDna.entries.toList()[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${entry.value.toInt()}%',
                                  style: GoogleFonts.outfit(fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: entry.value / 100.0,
                                minHeight: 4,
                                backgroundColor: AppColors.border.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error loading DNA: $err'),
          ),
        ],
      ),
    );
  }

  // ==================== CREDENTIALS TAB ====================
  Widget _buildCredentialsTab(WidgetRef ref) {
    final certsAsync = ref.watch(candidateCertificatesProvider(candidate.uid));

    return certsAsync.when(
      data: (certs) {
        if (certs.isEmpty) {
          return const Center(child: Text('No academic credentials uploaded.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(24.0),
          itemCount: certs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final cert = certs[index];
            return _buildCertificateCard(context, cert);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildCertificateCard(BuildContext context, CertificateModel cert) {
    final isVerified = cert.status == CertificateStatus.verified;
    final isPending = cert.status == CertificateStatus.pending;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isVerified ? AppColors.success.withOpacity(0.3) : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isVerified ? Icons.verified_user_rounded : (isPending ? Icons.pending_rounded : Icons.gpp_bad_rounded),
                color: isVerified ? AppColors.success : (isPending ? AppColors.warning : AppColors.error),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cert.title,
                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      cert.institution,
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Issued: ${cert.issueDate}', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.success.withOpacity(0.1) : AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  cert.status.displayName,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? AppColors.success : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),

          if (isVerified && cert.blockchainTxId != null) ...[
            const SizedBox(height: 12),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  'Verify Blockchain Smart Contract Address',
                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.bold),
                ),
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                iconColor: AppColors.accent,
                collapsedIconColor: AppColors.accent,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CERTIFICATE HASH:',
                          style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                        ),
                        Text(cert.blockchainHash ?? '', style: GoogleFonts.inter(fontSize: 9, color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text(
                          'POLYGON TRANSACTION ID:',
                          style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                        ),
                        Text(cert.blockchainTxId ?? '', style: GoogleFonts.inter(fontSize: 9, color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== TIMELINE TAB ====================
  Widget _buildTimelineTab(WidgetRef ref) {
    final timelineAsync = ref.watch(candidateTimelineProvider(candidate.uid));

    return timelineAsync.when(
      data: (milestones) {
        if (milestones.isEmpty) {
          return const Center(child: Text('No timeline logs found.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(24.0),
          itemCount: milestones.length,
          itemBuilder: (context, index) {
            final milestone = milestones[index];
            final isLast = index == milestones.length - 1;
            return _buildTimelineItem(milestone, isLast);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildTimelineItem(TimelineMilestone milestone, bool isLast) {
    IconData icon;
    Color color;
    switch (milestone.type) {
      case MilestoneType.certificate:
        icon = Icons.workspace_premium_rounded;
        color = AppColors.success;
        break;
      case MilestoneType.project:
        icon = Icons.code_rounded;
        color = AppColors.accent;
        break;
      case MilestoneType.internship:
        icon = Icons.business_rounded;
        color = AppColors.secondary;
        break;
      case MilestoneType.hackathon:
        icon = Icons.emoji_events_rounded;
        color = AppColors.warning;
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 1.5, color: AppColors.border),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(milestone.type.displayName, style: GoogleFonts.outfit(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                      Text('${milestone.date.day}/${milestone.date.month}/${milestone.date.year}', style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(milestone.title, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(milestone.description, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== EXPERIENCE TAB ====================
  Widget _buildExperienceTab(WidgetRef ref) {
    final projectsAsync = ref.watch(candidateProjectsProvider(candidate.uid));
    final internshipsAsync = ref.watch(candidateInternshipsProvider(candidate.uid));
    final hackathonsAsync = ref.watch(candidateHackathonsProvider(candidate.uid));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Projects', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          projectsAsync.when(
            data: (projects) {
              if (projects.isEmpty) return const Text('No projects registered.');
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: projects.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final project = projects[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 6),
                        Text(project.description, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: project.skills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                              child: Text(skill, style: GoogleFonts.inter(fontSize: 10, color: AppColors.accent, fontWeight: FontWeight.bold)),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error: $err'),
          ),
          const SizedBox(height: 24),

          Text('Internships', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          internshipsAsync.when(
            data: (internships) {
              if (internships.isEmpty) return const Text('No internship experience listed.');
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: internships.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final intern = internships[index];
                  final isVerified = intern.status == CertificateStatus.verified;
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: isVerified ? AppColors.success.withOpacity(0.2) : AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(intern.role, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text(intern.status.displayName, style: GoogleFonts.inter(fontSize: 10, color: isVerified ? AppColors.success : AppColors.warning)),
                          ],
                        ),
                        Text(intern.companyName, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(intern.description, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error: $err'),
          ),
          const SizedBox(height: 24),

          Text('Hackathons', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          hackathonsAsync.when(
            data: (hackathons) {
              if (hackathons.isEmpty) return const Text('No hackathons registered.');
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: hackathons.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final hack = hackathons[index];
                  final isVerified = hack.status == CertificateStatus.verified;
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: isVerified ? AppColors.success.withOpacity(0.2) : AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(hack.name, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text(hack.status.displayName, style: GoogleFonts.inter(fontSize: 10, color: isVerified ? AppColors.success : AppColors.warning)),
                          ],
                        ),
                        Text('Project: ${hack.projectName} (${hack.achievement})', style: GoogleFonts.inter(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(hack.description, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error: $err'),
          ),
        ],
      ),
    );
  }

  // Helpers
  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppColors.textSecondary)),
              Icon(icon, color: color, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}
