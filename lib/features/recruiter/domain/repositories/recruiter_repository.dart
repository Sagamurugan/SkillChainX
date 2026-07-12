import '../../../auth/domain/models/user_model.dart';

abstract class RecruiterRepository {
  Future<List<UserModel>> searchCandidates({String? query, List<String>? skills});
  Future<void> shortlistCandidate(String recruiterId, String studentId);
  Future<void> removeShortlistCandidate(String recruiterId, String studentId);
  Future<List<UserModel>> getShortlistedCandidates(String recruiterId);
}
