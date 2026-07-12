import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/student_repository_impl.dart';
import '../../domain/models/student_models.dart';
import '../../domain/repositories/student_repository.dart';

// StudentRepository provider
final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MockStudentRepository(prefs);
});

// Certificates Notifier
class StudentCertificatesNotifier extends AutoDisposeAsyncNotifier<List<CertificateModel>> {
  @override
  FutureOr<List<CertificateModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null) return [];
    return ref.read(studentRepositoryProvider).getCertificates(user.uid);
  }

  Future<void> addCertificate(CertificateModel cert) async {
    final user = ref.read(authControllerProvider).valueOrNull;
    if (user == null) return;
    state = const AsyncValue.loading();
    await ref.read(studentRepositoryProvider).addCertificate(user.uid, cert);
    ref.invalidateSelf();
    ref.invalidate(studentTimelineProvider);
    ref.invalidate(skillDnaProvider);
  }
}

final studentCertificatesProvider =
    AsyncNotifierProvider.autoDispose<StudentCertificatesNotifier, List<CertificateModel>>(() {
  return StudentCertificatesNotifier();
});

// Projects Notifier
class StudentProjectsNotifier extends AutoDisposeAsyncNotifier<List<ProjectModel>> {
  @override
  FutureOr<List<ProjectModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null) return [];
    return ref.read(studentRepositoryProvider).getProjects(user.uid);
  }

  Future<void> addProject(ProjectModel project) async {
    final user = ref.read(authControllerProvider).valueOrNull;
    if (user == null) return;
    state = const AsyncValue.loading();
    await ref.read(studentRepositoryProvider).addProject(user.uid, project);
    ref.invalidateSelf();
    ref.invalidate(studentTimelineProvider);
    ref.invalidate(skillDnaProvider);
  }
}

final studentProjectsProvider =
    AsyncNotifierProvider.autoDispose<StudentProjectsNotifier, List<ProjectModel>>(() {
  return StudentProjectsNotifier();
});

// Internships Notifier
class StudentInternshipsNotifier extends AutoDisposeAsyncNotifier<List<InternshipModel>> {
  @override
  FutureOr<List<InternshipModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null) return [];
    return ref.read(studentRepositoryProvider).getInternships(user.uid);
  }

  Future<void> addInternship(InternshipModel internship) async {
    final user = ref.read(authControllerProvider).valueOrNull;
    if (user == null) return;
    state = const AsyncValue.loading();
    await ref.read(studentRepositoryProvider).addInternship(user.uid, internship);
    ref.invalidateSelf();
    ref.invalidate(studentTimelineProvider);
    ref.invalidate(skillDnaProvider);
  }
}

final studentInternshipsProvider =
    AsyncNotifierProvider.autoDispose<StudentInternshipsNotifier, List<InternshipModel>>(() {
  return StudentInternshipsNotifier();
});

// Hackathons Notifier
class StudentHackathonsNotifier extends AutoDisposeAsyncNotifier<List<HackathonModel>> {
  @override
  FutureOr<List<HackathonModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null) return [];
    return ref.read(studentRepositoryProvider).getHackathons(user.uid);
  }

  Future<void> addHackathon(HackathonModel hackathon) async {
    final user = ref.read(authControllerProvider).valueOrNull;
    if (user == null) return;
    state = const AsyncValue.loading();
    await ref.read(studentRepositoryProvider).addHackathon(user.uid, hackathon);
    ref.invalidateSelf();
    ref.invalidate(studentTimelineProvider);
    ref.invalidate(skillDnaProvider);
  }
}

final studentHackathonsProvider =
    AsyncNotifierProvider.autoDispose<StudentHackathonsNotifier, List<HackathonModel>>(() {
  return StudentHackathonsNotifier();
});

// Timeline Provider
final studentTimelineProvider = FutureProvider.autoDispose<List<TimelineMilestone>>((ref) async {
  final user = ref.watch(authControllerProvider).valueOrNull;
  if (user == null) return [];
  return ref.read(studentRepositoryProvider).getTimeline(user.uid);
});

// Skill DNA Provider (Calculates skill percentages dynamically based on projects & verified certs)
final skillDnaProvider = Provider.autoDispose<Map<String, double>>((ref) {
  final certs = ref.watch(studentCertificatesProvider).valueOrNull ?? [];
  final projects = ref.watch(studentProjectsProvider).valueOrNull ?? [];
  final internships = ref.watch(studentInternshipsProvider).valueOrNull ?? [];
  final hackathons = ref.watch(studentHackathonsProvider).valueOrNull ?? [];

  // Default skills baseline
  final Map<String, double> skills = {
    'Flutter': 60.0,
    'Firebase': 50.0,
    'REST API': 45.0,
    'Problem Solving': 65.0,
    'Blockchain': 30.0,
    'Collaboration': 55.0,
  };

  // Dynamically increase percentages based on achievements
  for (var cert in certs) {
    if (cert.status == CertificateStatus.verified) {
      if (cert.title.contains('Flutter')) {
        skills['Flutter'] = (skills['Flutter'] ?? 60.0) + 15.0;
        skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 5.0;
      }
      if (cert.title.contains('Android') || cert.title.contains('Developer')) {
        skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 10.0;
        skills['REST API'] = (skills['REST API'] ?? 45.0) + 10.0;
      }
    }
  }

  for (var proj in projects) {
    for (var skill in proj.skills) {
      final key = skills.keys.firstWhere(
        (k) => k.toLowerCase() == skill.toLowerCase(),
        orElse: () => '',
      );
      if (key.isNotEmpty) {
        skills[key] = (skills[key] ?? 50.0) + 8.0;
      } else {
        // Add new skill if it's new
        skills[skill] = 60.0;
      }
    }
  }

  for (var intern in internships) {
    if (intern.status == CertificateStatus.verified) {
      skills['Collaboration'] = (skills['Collaboration'] ?? 55.0) + 15.0;
      if (intern.role.contains('Flutter')) {
        skills['Flutter'] = (skills['Flutter'] ?? 60.0) + 10.0;
      }
    }
  }

  for (var hack in hackathons) {
    if (hack.status == CertificateStatus.verified) {
      skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 12.0;
      skills['Collaboration'] = (skills['Collaboration'] ?? 55.0) + 10.0;
      if (hack.projectName.toLowerCase().contains('shield') || hack.description.contains('attestation')) {
        skills['Blockchain'] = (skills['Blockchain'] ?? 30.0) + 20.0;
      }
    }
  }

  // Cap at 100%
  return skills.map((key, value) => MapEntry(key, value > 100.0 ? 100.0 : value));
});

// Candidate-specific providers (parameterized by studentId) for Recruiter Portals
final candidateCertificatesProvider = FutureProvider.family<List<CertificateModel>, String>((ref, studentId) async {
  return ref.watch(studentRepositoryProvider).getCertificates(studentId);
});

final candidateProjectsProvider = FutureProvider.family<List<ProjectModel>, String>((ref, studentId) async {
  return ref.watch(studentRepositoryProvider).getProjects(studentId);
});

final candidateInternshipsProvider = FutureProvider.family<List<InternshipModel>, String>((ref, studentId) async {
  return ref.watch(studentRepositoryProvider).getInternships(studentId);
});

final candidateHackathonsProvider = FutureProvider.family<List<HackathonModel>, String>((ref, studentId) async {
  return ref.watch(studentRepositoryProvider).getHackathons(studentId);
});

final candidateTimelineProvider = FutureProvider.family<List<TimelineMilestone>, String>((ref, studentId) async {
  return ref.watch(studentRepositoryProvider).getTimeline(studentId);
});

final candidateSkillDnaProvider = FutureProvider.family<Map<String, double>, String>((ref, studentId) async {
  final certs = await ref.watch(studentRepositoryProvider).getCertificates(studentId);
  final projects = await ref.watch(studentRepositoryProvider).getProjects(studentId);
  final internships = await ref.watch(studentRepositoryProvider).getInternships(studentId);
  final hackathons = await ref.watch(studentRepositoryProvider).getHackathons(studentId);

  final Map<String, double> skills = {
    'Flutter': 60.0,
    'Firebase': 50.0,
    'REST API': 45.0,
    'Problem Solving': 65.0,
    'Blockchain': 30.0,
    'Collaboration': 55.0,
  };

  for (var cert in certs) {
    if (cert.status == CertificateStatus.verified) {
      if (cert.title.contains('Flutter')) {
        skills['Flutter'] = (skills['Flutter'] ?? 60.0) + 15.0;
        skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 5.0;
      }
      if (cert.title.contains('Android') || cert.title.contains('Developer')) {
        skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 10.0;
        skills['REST API'] = (skills['REST API'] ?? 45.0) + 10.0;
      }
    }
  }

  for (var proj in projects) {
    for (var skill in proj.skills) {
      final key = skills.keys.firstWhere(
        (k) => k.toLowerCase() == skill.toLowerCase(),
        orElse: () => '',
      );
      if (key.isNotEmpty) {
        skills[key] = (skills[key] ?? 50.0) + 8.0;
      } else {
        skills[skill] = 60.0;
      }
    }
  }

  for (var intern in internships) {
    if (intern.status == CertificateStatus.verified) {
      skills['Collaboration'] = (skills['Collaboration'] ?? 55.0) + 15.0;
      if (intern.role.contains('Flutter')) {
        skills['Flutter'] = (skills['Flutter'] ?? 60.0) + 10.0;
      }
    }
  }

  for (var hack in hackathons) {
    if (hack.status == CertificateStatus.verified) {
      skills['Problem Solving'] = (skills['Problem Solving'] ?? 65.0) + 12.0;
      skills['Collaboration'] = (skills['Collaboration'] ?? 55.0) + 10.0;
      if (hack.projectName.toLowerCase().contains('shield') || hack.description.contains('attestation')) {
        skills['Blockchain'] = (skills['Blockchain'] ?? 30.0) + 20.0;
      }
    }
  }

  return skills.map((key, value) => MapEntry(key, value > 100.0 ? 100.0 : value));
});
