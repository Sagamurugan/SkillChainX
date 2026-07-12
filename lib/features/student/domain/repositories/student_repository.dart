import '../models/student_models.dart';

abstract class StudentRepository {
  Future<List<CertificateModel>> getCertificates(String userId);
  Future<void> addCertificate(String userId, CertificateModel certificate);
  
  Future<List<ProjectModel>> getProjects(String userId);
  Future<void> addProject(String userId, ProjectModel project);
  
  Future<List<InternshipModel>> getInternships(String userId);
  Future<void> addInternship(String userId, InternshipModel internship);
  
  Future<List<HackathonModel>> getHackathons(String userId);
  Future<void> addHackathon(String userId, HackathonModel hackathon);
  
  Future<List<TimelineMilestone>> getTimeline(String userId);
}
