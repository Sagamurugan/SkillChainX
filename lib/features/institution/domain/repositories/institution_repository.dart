import '../../../student/domain/models/student_models.dart';

abstract class InstitutionRepository {
  Future<List<CertificateModel>> getPendingRequests(String institutionName);
  Future<List<CertificateModel>> getVerificationHistory(String institutionName);
  Future<void> processVerification(
    String certificateId,
    CertificateStatus status, {
    String? remarks,
  });
}
