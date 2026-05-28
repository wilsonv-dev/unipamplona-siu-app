import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../storage/secure_storage.dart';
import '../../data/services/auth_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/student_service.dart';
import '../../data/repositories/student_repository.dart';
import '../../data/services/teacher_service.dart';
import '../../presentation/blocs/curriculum/curriculum_cubit.dart';
import '../../data/repositories/teacher_repository.dart';
import '../../data/services/admin_service.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/services/notification_service.dart';
import '../../data/repositories/notification_repository.dart';
import '../../presentation/blocs/notification/notification_cubit.dart';

final sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton<ApiClient>(() => ApiClient());
  sl.registerLazySingleton<SecureStorage>(() => SecureStorage());

  sl.registerLazySingleton<AuthService>(() => AuthService(sl()));
  sl.registerLazySingleton<StudentService>(() => StudentService(sl()));
  sl.registerLazySingleton<TeacherService>(() => TeacherService(sl()));
  sl.registerLazySingleton<AdminService>(() => AdminService(sl()));
  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(sl()),
  );

  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(sl(), sl()));
  sl.registerLazySingleton<StudentRepository>(() => StudentRepository(sl()));
  sl.registerLazySingleton<TeacherRepository>(() => TeacherRepository(sl()));
  sl.registerLazySingleton<AdminRepository>(() => AdminRepository(sl()));
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepository(sl()),
  );

  sl.registerFactory<CurriculumCubit>(
    () => CurriculumCubit(sl<StudentRepository>()),
  );
  sl.registerFactory<NotificationCubit>(
    () => NotificationCubit(sl<NotificationRepository>()),
  );
}
