import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../student/domain/models/student_models.dart';
import '../../../institution/presentation/providers/institution_provider.dart';
import '../../../institution/presentation/views/certificate_viewer_dialog.dart';

class InstitutionDashboardView extends ConsumerStatefulWidget {
  const InstitutionDashboardView({super.key});

  @override
  ConsumerState<InstitutionDashboardView> createState() => _InstitutionDashboardViewState();
}

class _InstitutionDashboardViewState extends ConsumerState<InstitutionDashboardView> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull;
    final pendingAsync = ref.watch(institutionPendingRequestsProvider);
    final historyAsync = ref.watch(institutionHistoryProvider);

    // Compute metrics
    final pendingCount = pendingAsync.valueOrNull?.length ?? 0;
    final historyCerts = historyAsync.valueOrNull ?? [];
    final verifiedCount = historyCerts.where((c) => c.status == CertificateStatus.verified).length;
    final rejectedCount = historyCerts.where((c) => c.status == CertificateStatus.rejected).length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'UNIVERSITY PORTAL',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: AppColors.secondary,
            ),
          ),
          bottom: TabBar(
            indicatorColor: AppColors.secondary,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Pending Tasks', icon: Icon(Icons.pending_actions_rounded, size: 20)),
              Tab(text: 'Attestation History', icon: Icon(Icons.history_rounded, size: 20)),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Institution Welcome Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.institutionName ?? 'State University',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Blockchain Credential Verification Node',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Metrics Panels
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMiniMetricCard('Pending', '$pendingCount', AppColors.warning),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMiniMetricCard('Attested', '$verifiedCount', AppColors.success),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMiniMetricCard('Rejected', '$rejectedCount', AppColors.error),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // TabBar views
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPendingRequestsTab(pendingAsync),
                    _buildHistoryTab(historyAsync),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== PENDING REQUESTS ====================
  Widget _buildPendingRequestsTab(AsyncValue<List<CertificateModel>> asyncCerts) {
    return asyncCerts.when(
      data: (certs) {
        if (certs.isEmpty) {
          return _buildEmptyState(
            'Clear task queue!',
            'No student certificates are pending blockchain attestation for your university.',
            Icons.task_alt_rounded,
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(institutionPendingRequestsProvider.notifier).refresh(),
          color: AppColors.secondary,
          child: ListView.separated(
            padding: const EdgeInsets.all(24.0),
            itemCount: certs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final cert = certs[index];
              return _buildPendingRequestCard(cert);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.secondary)),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
    );
  }

  Widget _buildPendingRequestCard(CertificateModel cert) {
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
                backgroundColor: AppColors.secondary.withOpacity(0.1),
                radius: 20,
                child: const Icon(Icons.person_rounded, color: AppColors.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cert.studentName,
                      style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Uploaded: ${cert.issueDate}',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            cert.title,
            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            'Credential ID: ${cert.credentialId}',
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => CertificateViewerDialog(certificate: cert),
                    );
                  },
                  icon: const Icon(Icons.rate_review_rounded, size: 16, color: Colors.white),
                  label: const Text('Review Submission'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== ATTACKATION HISTORY ====================
  Widget _buildHistoryTab(AsyncValue<List<CertificateModel>> asyncCerts) {
    return asyncCerts.when(
      data: (certs) {
        if (certs.isEmpty) {
          return _buildEmptyState(
            'No history logs',
            'Approved or rejected attestation records will appear here.',
            Icons.history_toggle_off_rounded,
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(institutionHistoryProvider.notifier).refresh(),
          color: AppColors.secondary,
          child: ListView.separated(
            padding: const EdgeInsets.all(24.0),
            itemCount: certs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final cert = certs[index];
              return _buildHistoryCard(cert);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.secondary)),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
    );
  }

  Widget _buildHistoryCard(CertificateModel cert) {
    final isVerified = cert.status == CertificateStatus.verified;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isVerified ? AppColors.success.withOpacity(0.2) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cert.studentName,
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isVerified ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  cert.status.displayName,
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            cert.title,
            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          if (cert.remarks != null) ...[
            const SizedBox(height: 8),
            Text(
              'Remarks: "${cert.remarks}"',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
          if (isVerified && cert.blockchainTxId != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.link_rounded, color: AppColors.accent, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tx: ${cert.blockchainTxId}',
                      style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMuted),
                      overflow: TextOverflow.ellipsis,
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

  // ==================== HELPERS ====================
  Widget _buildMiniMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(
                value,
                style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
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
