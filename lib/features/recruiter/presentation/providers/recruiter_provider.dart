import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/recruiter_repository_impl.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../domain/repositories/recruiter_repository.dart';

// RecruiterRepository provider
final recruiterRepositoryProvider = Provider<RecruiterRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MockRecruiterRepository(prefs);
});

// Search query provider
final recruiterSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

// Filter skill chips provider
final recruiterSearchSkillsProvider = StateProvider.autoDispose<List<String>>((ref) => []);

// Dynamic candidates search feed provider
final recruiterSearchResultsProvider = FutureProvider.autoDispose<List<UserModel>>((ref) async {
  final query = ref.watch(recruiterSearchQueryProvider);
  final skills = ref.watch(recruiterSearchSkillsProvider);
  
  final repo = ref.read(recruiterRepositoryProvider);
  return repo.searchCandidates(query: query, skills: skills);
});

// Shortlist notifier controller
class RecruiterShortlistNotifier extends AutoDisposeAsyncNotifier<List<UserModel>> {
  @override
  FutureOr<List<UserModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null) return [];
    
    final repo = ref.read(recruiterRepositoryProvider);
    return repo.getShortlistedCandidates(user.uid);
  }

  Future<void> toggleShortlist(String studentId) async {
    final user = ref.read(authControllerProvider).valueOrNull;
    if (user == null) return;

    state = const AsyncValue.loading();
    final repo = ref.read(recruiterRepositoryProvider);
    final list = await repo.getShortlistedCandidates(user.uid);
    final isShortlisted = list.any((u) => u.uid == studentId);

    if (isShortlisted) {
      await repo.removeShortlistCandidate(user.uid, studentId);
    } else {
      await repo.shortlistCandidate(user.uid, studentId);
    }

    ref.invalidateSelf();
    ref.invalidate(recruiterSearchResultsProvider);
  }
}

final recruiterShortlistProvider =
    AsyncNotifierProvider.autoDispose<RecruiterShortlistNotifier, List<UserModel>>(() {
  return RecruiterShortlistNotifier();
});
