import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/student_models.dart';
import '../../domain/repositories/student_repository.dart';

class MockStudentRepository implements StudentRepository {
  final SharedPreferences _prefs;

  MockStudentRepository(this._prefs);

  static const String _globalCertsKey = 'scx_global_certificates';
  String _projectsKey(String userId) => 'scx_projects_$userId';
  String _internshipsKey(String userId) => 'scx_internships_$userId';
  String _hackathonsKey(String userId) => 'scx_hackathons_$userId';

  // Seed default data if none exists
  void _seedDefaultDataIfNeeded(String userId) {
    // 1. Seed global certificates if key does not exist at all
    if (!_prefs.containsKey(_globalCertsKey)) {
      final defaultCerts = [
        CertificateModel(
          id: 'cert_seed_1',
          studentId: userId,
          studentName: 'Alex Rivera',
          title: 'Google Associate Android Developer',
          institution: 'Google Developers',
          issueDate: '2025-10-15',
          credentialId: 'AAD-8947201',
          status: CertificateStatus.verified,
          blockchainHash: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
          blockchainTxId: '0x8f2d5e7a9b1c3d8f4e6a0b2c4d6e8f0a2b4c6d8e0f2a4b6c8d0e2f4a6b8c0d2e',
          blockchainTimestamp: '2025-10-16T10:30:00Z',
        ),
        CertificateModel(
          id: 'cert_seed_2',
          studentId: userId,
          studentName: 'Alex Rivera',
          title: 'Advanced Flutter Development',
          institution: 'State Tech University',
          issueDate: '2026-03-01',
          credentialId: 'STU-FLUT-9921',
          status: CertificateStatus.pending,
        ),
      ];
      _prefs.setString(_globalCertsKey, jsonEncode(defaultCerts.map((e) => e.toJson()).toList()));
    }

    // 2. Seed project/internships/hackathons if none exist for this specific user
    if (!_prefs.containsKey(_projectsKey(userId)) &&
        !_prefs.containsKey(_internshipsKey(userId)) &&
        !_prefs.containsKey(_hackathonsKey(userId))) {
      
      final defaultProjects = [
        ProjectModel(
          id: 'proj_seed_1',
          title: 'DeFi Portfolio Tracker',
          description: 'A cross-platform app built in Flutter that tracks Web3 assets across multiple networks using third-party APIs. Incorporates interactive visual charts and local encryption for wallet addresses.',
          skills: ['Flutter', 'Dart', 'Web3', 'REST API', 'fl_chart'],
          githubUrl: 'https://github.com/developer/defi-tracker',
          liveUrl: 'https://defi-tracker.web.app',
        ),
      ];

      final defaultInternships = [
        InternshipModel(
          id: 'intern_seed_1',
          companyName: 'Linear Technologies',
          role: 'Flutter Engineer Intern',
          duration: '3 Months (June - Aug 2025)',
          description: 'Refactored linear tracking client widgets to Material 3 standards. Collaborated with core UI developers to design fluid drag-and-drop workflow dashboards.',
          status: CertificateStatus.verified,
          blockchainHash: 'fc54e48b8bb82d5a3ef21dfbf160878ff6f4e649b934ca495991b7852b855aa',
          blockchainTxId: '0x1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b',
        ),
      ];

      final defaultHackathons = [
        HackathonModel(
          id: 'hack_seed_1',
          name: 'Polygon Global Dev Hack',
          projectName: 'IdentityShield',
          description: 'Built a credential attestation system for academic verification using Polygon smart contracts. Won runner-up prize.',
          achievement: 'Runner-up (2nd Place)',
          status: CertificateStatus.verified,
          blockchainHash: 'a5c0b44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b8ff',
          blockchainTxId: '0x5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d',
        ),
      ];

      _prefs.setString(_projectsKey(userId), jsonEncode(defaultProjects.map((e) => e.toJson()).toList()));
      _prefs.setString(_internshipsKey(userId), jsonEncode(defaultInternships.map((e) => e.toJson()).toList()));
      _prefs.setString(_hackathonsKey(userId), jsonEncode(defaultHackathons.map((e) => e.toJson()).toList()));
    }
  }

  @override
  Future<List<CertificateModel>> getCertificates(String userId) async {
    _seedDefaultDataIfNeeded(userId);
    final jsonStr = _prefs.getString(_globalCertsKey);
    if (jsonStr == null) return [];
    
    final decoded = jsonDecode(jsonStr) as List;
    final allCerts = decoded.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>)).toList();
    
    // Filter certificates belonging to this student
    return allCerts.where((cert) => cert.studentId == userId).toList();
  }

  @override
  Future<void> addCertificate(String userId, CertificateModel certificate) async {
    _seedDefaultDataIfNeeded(userId);
    final jsonStr = _prefs.getString(_globalCertsKey);
    List<CertificateModel> allCerts = [];
    if (jsonStr != null) {
      final decoded = jsonDecode(jsonStr) as List;
      allCerts = decoded.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    allCerts.add(certificate);
    await _prefs.setString(_globalCertsKey, jsonEncode(allCerts.map((e) => e.toJson()).toList()));
  }

  @override
  Future<List<ProjectModel>> getProjects(String userId) async {
    _seedDefaultDataIfNeeded(userId);
    final jsonStr = _prefs.getString(_projectsKey(userId));
    if (jsonStr == null) return [];
    final decoded = jsonDecode(jsonStr) as List;
    return decoded.map((e) => ProjectModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> addProject(String userId, ProjectModel project) async {
    final list = await getProjects(userId);
    list.add(project);
    await _prefs.setString(_projectsKey(userId), jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  @override
  Future<List<InternshipModel>> getInternships(String userId) async {
    _seedDefaultDataIfNeeded(userId);
    final jsonStr = _prefs.getString(_internshipsKey(userId));
    if (jsonStr == null) return [];
    final decoded = jsonDecode(jsonStr) as List;
    return decoded.map((e) => InternshipModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> addInternship(String userId, InternshipModel internship) async {
    final list = await getInternships(userId);
    list.add(internship);
    await _prefs.setString(_internshipsKey(userId), jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  @override
  Future<List<HackathonModel>> getHackathons(String userId) async {
    _seedDefaultDataIfNeeded(userId);
    final jsonStr = _prefs.getString(_hackathonsKey(userId));
    if (jsonStr == null) return [];
    final decoded = jsonDecode(jsonStr) as List;
    return decoded.map((e) => HackathonModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> addHackathon(String userId, HackathonModel hackathon) async {
    final list = await getHackathons(userId);
    list.add(hackathon);
    await _prefs.setString(_hackathonsKey(userId), jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  @override
  Future<List<TimelineMilestone>> getTimeline(String userId) async {
    final certs = await getCertificates(userId);
    final projects = await getProjects(userId);
    final internships = await getInternships(userId);
    final hackathons = await getHackathons(userId);

    final List<TimelineMilestone> milestones = [];

    // 1. Projects
    for (var p in projects) {
      milestones.add(TimelineMilestone(
        id: p.id,
        title: p.title,
        description: 'Built project: ${p.description.substring(0, p.description.length > 60 ? 60 : p.description.length)}...',
        date: DateTime.now().subtract(const Duration(days: 90)),
        type: MilestoneType.project,
      ));
    }

    // 2. Hackathons
    for (var h in hackathons) {
      milestones.add(TimelineMilestone(
        id: h.id,
        title: '${h.name} - ${h.achievement}',
        description: 'Completed hackathon project "${h.projectName}": ${h.description.substring(0, h.description.length > 50 ? 50 : h.description.length)}...',
        date: DateTime.now().subtract(const Duration(days: 60)),
        type: MilestoneType.hackathon,
      ));
    }

    // 3. Internships
    for (var i in internships) {
      milestones.add(TimelineMilestone(
        id: i.id,
        title: '${i.role} at ${i.companyName}',
        description: i.description.substring(0, i.description.length > 60 ? 60 : i.description.length),
        date: DateTime.now().subtract(const Duration(days: 45)),
        type: MilestoneType.internship,
      ));
    }

    // 4. Certificates
    for (var c in certs) {
      if (c.status == CertificateStatus.verified) {
        milestones.add(TimelineMilestone(
          id: c.id,
          title: '${c.title} Verified',
          description: 'Issued by ${c.institution}. Authenticated on Polygon Blockchain Network.',
          date: DateTime.parse(c.blockchainTimestamp ?? DateTime.now().toIso8601String()),
          type: MilestoneType.certificate,
        ));
      }
    }

    milestones.sort((a, b) => b.date.compareTo(a.date));
    return milestones;
  }
}
