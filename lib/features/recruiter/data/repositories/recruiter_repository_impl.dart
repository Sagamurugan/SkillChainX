import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../domain/repositories/recruiter_repository.dart';
import '../../../student/domain/models/student_models.dart';

class MockRecruiterRepository implements RecruiterRepository {
  final SharedPreferences _prefs;

  MockRecruiterRepository(this._prefs);

  static const String _usersKey = 'scx_registered_users';
  static const String _globalCertsKey = 'scx_global_certificates';
  String _projectsKey(String userId) => 'scx_projects_$userId';
  String _shortlistKey(String recruiterId) => 'scx_shortlist_$recruiterId';

  List<UserModel> _loadAllUsers() {
    final usersJson = _prefs.getString(_usersKey);
    if (usersJson == null) return [];
    try {
      final decoded = jsonDecode(usersJson) as Map<String, dynamic>;
      return decoded.values
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Helper to retrieve skills possessed by a candidate from their projects & verified certificates
  List<String> _getCandidateSkills(String studentId) {
    final List<String> skills = [];
    
    // 1. Projects
    final projectsJson = _prefs.getString(_projectsKey(studentId));
    if (projectsJson != null) {
      try {
        final decoded = jsonDecode(projectsJson) as List;
        for (var p in decoded) {
          final proj = ProjectModel.fromJson(p as Map<String, dynamic>);
          skills.addAll(proj.skills);
        }
      } catch (_) {}
    }

    // 2. Verified Certificates
    final certsJson = _prefs.getString(_globalCertsKey);
    if (certsJson != null) {
      try {
        final decoded = jsonDecode(certsJson) as List;
        final allCerts = decoded.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>)).toList();
        final studentCerts = allCerts.where((c) => c.studentId == studentId && c.status == CertificateStatus.verified);
        for (var c in studentCerts) {
          if (c.title.toLowerCase().contains('flutter')) skills.add('Flutter');
          if (c.title.toLowerCase().contains('android')) skills.add('Android');
          if (c.title.toLowerCase().contains('blockchain')) skills.add('Blockchain');
          if (c.title.toLowerCase().contains('solidity')) skills.add('Solidity');
        }
      } catch (_) {}
    }

    return skills.map((s) => s.toLowerCase().trim()).toSet().toList();
  }

  @override
  Future<List<UserModel>> searchCandidates({String? query, List<String>? skills}) async {
    final allUsers = _loadAllUsers();
    final students = allUsers.where((u) => u.role == UserRole.student).toList();

    List<UserModel> results = [];

    for (var student in students) {
      bool matchesQuery = true;
      bool matchesSkills = true;

      // Filter by name/email keyword
      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase().trim();
        matchesQuery = student.name.toLowerCase().contains(q) ||
            student.email.toLowerCase().contains(q);
      }

      // Filter by dynamic skills check
      if (skills != null && skills.isNotEmpty) {
        final studentSkills = _getCandidateSkills(student.uid);
        matchesSkills = skills.every((skill) => studentSkills.contains(skill.toLowerCase().trim()));
      }

      if (matchesQuery && matchesSkills) {
        results.add(student);
      }
    }

    return results;
  }

  @override
  Future<void> shortlistCandidate(String recruiterId, String studentId) async {
    final key = _shortlistKey(recruiterId);
    final shortlist = _prefs.getStringList(key) ?? [];
    if (!shortlist.contains(studentId)) {
      shortlist.add(studentId);
      await _prefs.setStringList(key, shortlist);
    }
  }

  @override
  Future<void> removeShortlistCandidate(String recruiterId, String studentId) async {
    final key = _shortlistKey(recruiterId);
    final shortlist = _prefs.getStringList(key) ?? [];
    if (shortlist.contains(studentId)) {
      shortlist.remove(studentId);
      await _prefs.setStringList(key, shortlist);
    }
  }

  @override
  Future<List<UserModel>> getShortlistedCandidates(String recruiterId) async {
    final key = _shortlistKey(recruiterId);
    final shortlist = _prefs.getStringList(key) ?? [];
    
    if (shortlist.isEmpty) return [];

    final allUsers = _loadAllUsers();
    return allUsers.where((u) => shortlist.contains(u.uid)).toList();
  }
}
