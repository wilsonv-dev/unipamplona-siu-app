import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection.dart';
import '../../presentation/blocs/auth/auth_cubit.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/student/student_dashboard_page.dart';
import '../../presentation/pages/student/grades_pages.dart';
import '../../presentation/pages/student/schedule_page.dart';
import '../../presentation/pages/teacher/teacher_dashboard_page.dart';
import '../../presentation/pages/teacher/groups_page.dart';
import '../../presentation/pages/splash_page.dart';
import '../../presentation/pages/student/attendance_page.dart';
import '../../presentation/pages/teacher/group_students_page.dart';
import '../../presentation/pages/teacher/attendance_page.dart';
import '../../presentation/pages/teacher/schedule_page.dart';
import '../../presentation/pages/teacher/announcements_page.dart';
import '../../presentation/pages/student/announcements_page.dart';
import '../../presentation/pages/teacher/profile_page.dart';
import '../../presentation/blocs/teacher/teacher_cubit.dart';
import '../../data/repositories/teacher_repository.dart';
import '../../data/services/teacher_service.dart';
import '../../core/network/api_client.dart';
import '../../presentation/pages/student/profile_page.dart';
import '../../presentation/pages/student/enrollments_page.dart';
import '../../presentation/blocs/students/student_cubit.dart';
import '../../presentation/pages/student/curriculum_page.dart';
import '../../data/repositories/student_repository.dart';
import '../../presentation/blocs/curriculum/curriculum_cubit.dart';
import '../../presentation/pages/admin/admin_dashboard_page.dart';
import '../../presentation/pages/admin/admin_users_page.dart';
import '../../presentation/pages/admin/admin_announcements_page.dart';
import '../../presentation/pages/notifications/notifications_page.dart';
import '../../presentation/pages/admin/admin_profile_page.dart';
import '../../presentation/pages/admin/admin_faculties.dart';
import '../../presentation/blocs/notification/notification_cubit.dart';

class AppRouter {
  GoRouter router(AuthState state) {
    String initialRoute = '/splash';
    if (state is AuthAuthenticated) {
      final role = state.user.role;
      if (role == 'STUDENT') {
        initialRoute = '/student/dashboard';
      } else if (role == 'TEACHER') {
        initialRoute = '/teacher/dashboard';
      } else if (role == 'ADMIN' || role == 'SUPERUSER') {
        initialRoute = '/admin/dashboard';
      } else {
        initialRoute = '/login';
      }
    } else if (state is AuthUnauthenticated || state is AuthError) {
      initialRoute = '/login';
    }

    return GoRouter(
      initialLocation: initialRoute,
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),

        // ── STUDENT ──────────────────────────────────────────
        GoRoute(
          path: '/student/dashboard',
          builder: (_, _) => BlocProvider(
            create: (_) => sl<NotificationCubit>()..load(),
            child: const StudentDashboardPage(),
          ),
        ),
        GoRoute(path: '/student/grades', builder: (_, _) => const GradesPage()),
        GoRoute(
          path: '/student/schedule',
          builder: (_, _) => const SchedulePage(),
        ),
        GoRoute(
          path: '/student/attendance',
          builder: (_, _) => const AttendancePage(),
        ),
        GoRoute(
          path: '/student/profile',
          builder: (_, _) => StudentProfilePage(),
        ),
        GoRoute(
          path: '/student/groups',
          builder: (_, _) => BlocProvider(
            create: (_) =>
                StudentCubit(sl<StudentRepository>())..loadEnrollments(),
            child: const EnrollmentsPage(),
          ),
        ),
        GoRoute(
          path: '/student/curriculum',
          builder: (_, _) => BlocProvider(
            create: (_) => sl<CurriculumCubit>(),
            child: const CurriculumPage(),
          ),
        ),
        GoRoute(
          path: '/student/announcements',
          builder: (_, _) => const AnnouncementsPage(),
        ),

        // ── TEACHER ──────────────────────────────────────────
        GoRoute(
          path: '/teacher/dashboard',
          builder: (_, _) => BlocProvider(
            create: (_) => sl<NotificationCubit>()..load(),
            child: const TeacherDashboardPage(),
          ),
        ),
        GoRoute(path: '/teacher/groups', builder: (_, _) => const GroupsPage()),

        GoRoute(
          path: '/teacher/schedule',
          builder: (context, state) => BlocProvider(
            create: (_) =>
                TeacherCubit(sl<TeacherRepository>())..loadSchedule(),
            child: const TeacherSchedulePage(),
          ),
        ),
        GoRoute(
          path: '/teacher/announcements',
          builder: (_, _) => const TeacherAnnouncementsPage(),
        ),
        GoRoute(
          path: '/teacher/profile',
          builder: (_, _) => const TeacherProfilePage(),
        ),
        GoRoute(
          path: '/teacher/group-students',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            final groupId = extra['groupId'] as int;
            final groupName = extra['groupName'] as String;
            return BlocProvider<TeacherCubit>(
              create: (_) =>
                  TeacherCubit(TeacherRepository(TeacherService(ApiClient())))
                    ..loadGroupStudents(groupId),
              child: GroupStudentsPage(groupId: groupId, groupName: groupName),
            );
          },
        ),
        GoRoute(
          path: '/teacher/attendance',
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>;
            return TeacherAttendancePage(
              groupId: extra['groupId'] as int,
              groupName: extra['groupName'] as String,
            );
          },
        ),

        // ── ADMIN ──────────────────────────────────────────
        GoRoute(
          path: '/admin/dashboard',
          builder: (_, _) => BlocProvider(
            create: (_) => sl<NotificationCubit>()..load(),
            child: const AdminDashboardPage(),
          ),
        ),
        GoRoute(
          path: '/admin/students',
          builder: (_, _) => const AdminUsersPage(),
        ),
        GoRoute(
          path: '/admin/teachers',
          builder: (_, _) => const AdminUsersPage(),
        ),
        GoRoute(
          path: '/admin/announcements',
          builder: (_, _) => const AdminAnnouncementsPage(),
        ),
        GoRoute(
          path: '/admin/profile',
          builder: (_, _) => const AdminProfilePage(),
        ),
        GoRoute(
          path: '/admin/faculties',
          builder: (_, _) => const AdminFacultiesPage(),
        ),

        // ── NOTIFICACIONES ──────────────────────────────────
        GoRoute(
          path: '/notifications',
          builder: (_, _) => BlocProvider(
            create: (_) => sl<NotificationCubit>()..load(),
            child: const NotificationsPage(),
          ),
        ),
      ],
    );
  }
}
