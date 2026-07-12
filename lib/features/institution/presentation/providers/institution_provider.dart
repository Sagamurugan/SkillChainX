import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/institution_repository_impl.dart';
import '../../../student/domain/models/student_models.dart';
import '../../domain/repositories/institution_repository.dart';

// InstitutionRepository provider
final institutionRepositoryProvider = Provider<InstitutionRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MockInstitutionRepository(prefs);
});

// Pending requests list provider
final institutionPendingRequestsProvider =
    AsyncNotifierProvider.autoDispose<InstitutionPendingNotifier, List<CertificateModel>>(() {
  return InstitutionPendingNotifier();
});

class InstitutionPendingNotifier extends AutoDisposeAsyncNotifier<List<CertificateModel>> {
  @override
  FutureOr<List<CertificateModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null || user.institutionName == null) return [];
    
    final repo = ref.read(institutionRepositoryProvider);
    return repo.getPendingRequests(user.institutionName!);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

// History requests list provider
final institutionHistoryProvider =
    AsyncNotifierProvider.autoDispose<InstitutionHistoryNotifier, List<CertificateModel>>(() {
  return InstitutionHistoryNotifier();
});

class InstitutionHistoryNotifier extends AutoDisposeAsyncNotifier<List<CertificateModel>> {
  @override
  FutureOr<List<CertificateModel>> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null || user.institutionName == null) return [];
    
    final repo = ref.read(institutionRepositoryProvider);
    return repo.getVerificationHistory(user.institutionName!);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

// Institution actions controller
class InstitutionActionController extends AutoDisposeAsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> verifyRequest({
    required String certificateId,
    required CertificateStatus status,
    String? remarks,
  }) async {
    state = const AsyncValue.loading();
    final repo = ref.read(institutionRepositoryProvider);
    
    final result = await AsyncValue.guard(() => repo.processVerification(
      certificateId,
      status,
      remarks: remarks,
    ));
    
    if (result.hasError) {
      state = AsyncValue.error(result.error!, result.stackTrace!);
      return false;
    } else {
      state = const AsyncValue.data(null);
      // Invalidate the lists to trigger UI reload
      ref.invalidate(institutionPendingRequestsProvider);
      ref.invalidate(institutionHistoryProvider);
      return true;
    }
  }
}

final institutionActionControllerProvider =
    AsyncNotifierProvider.autoDispose<InstitutionActionController, void>(() {
  return InstitutionActionController();
});
