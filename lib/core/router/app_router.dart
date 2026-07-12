import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/models/user_model.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/views/login_view.dart';
import '../../features/auth/presentation/views/register_view.dart';
import '../../features/auth/presentation/views/pending_approval_view.dart';
import '../../features/dashboard/presentation/views/student_dashboard_view.dart';
import '../../features/dashboard/presentation/views/institution_dashboard_view.dart';
import '../../features/dashboard/presentation/views/recruiter_dashboard_view.dart';
import '../../features/dashboard/presentation/views/admin_dashboard_view.dart';
import '../../features/student/presentation/views/add_certificate_view.dart';
import '../../features/student/presentation/views/add_project_view.dart';
import '../../features/student/presentation/views/add_internship_view.dart';
import '../../features/student/presentation/views/add_hackathon_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Listen to the auth state changes stream
  final authStateAsync = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _GoRouterRefreshStream(
      ref.read(authRepositoryProvider).authStateChanges,
    ),
    redirect: (context, state) {
      final user = authStateAsync.valueOrNull;
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';

      // 1. If not authenticated, only allow login or register
      if (user == null) {
        if (isLoggingIn || isRegistering) {
          return null;
        }
        return '/login';
      }

      // 2. If authenticated but pending approval, force pending page
      if (!user.isApproved) {
        if (state.uri.toString() == '/pending-approval') {
          return null;
        }
        return '/pending-approval';
      }

      // 3. If authenticated and on auth pages, redirect to appropriate home
      if (isLoggingIn || isRegistering || state.uri.toString() == '/pending-approval') {
        return _getRoleDashboardPath(user.role);
      }

      // 4. Role-based routing safety guard
      final path = state.uri.toString();
      if (path.startsWith('/student') && user.role != UserRole.student) {
        return _getRoleDashboardPath(user.role);
      }
      if (path.startsWith('/institution') && user.role != UserRole.institutionAdmin) {
        return _getRoleDashboardPath(user.role);
      }
      if (path.startsWith('/recruiter') && user.role != UserRole.recruiter) {
        return _getRoleDashboardPath(user.role);
      }
      if (path.startsWith('/admin') && user.role != UserRole.superAdmin) {
        return _getRoleDashboardPath(user.role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: '/pending-approval',
        builder: (context, state) => const PendingApprovalView(),
      ),
      GoRoute(
        path: '/student/dashboard',
        builder: (context, state) => const StudentDashboardView(),
      ),
      GoRoute(
        path: '/student/add-certificate',
        builder: (context, state) => const AddCertificateView(),
      ),
      GoRoute(
        path: '/student/add-project',
        builder: (context, state) => const AddProjectView(),
      ),
      GoRoute(
        path: '/student/add-internship',
        builder: (context, state) => const AddInternshipView(),
      ),
      GoRoute(
        path: '/student/add-hackathon',
        builder: (context, state) => const AddHackathonView(),
      ),
      GoRoute(
        path: '/institution/dashboard',
        builder: (context, state) => const InstitutionDashboardView(),
      ),
      GoRoute(
        path: '/recruiter/dashboard',
        builder: (context, state) => const RecruiterDashboardView(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const AdminDashboardView(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'Page not found: ${state.error}',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    ),
  );
});

String _getRoleDashboardPath(UserRole role) {
  switch (role) {
    case UserRole.student:
      return '/student/dashboard';
    case UserRole.institutionAdmin:
      return '/institution/dashboard';
    case UserRole.recruiter:
      return '/recruiter/dashboard';
    case UserRole.superAdmin:
      return '/admin/dashboard';
  }
}

// Convert a Stream into a Listenable for GoRouter
class _GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
