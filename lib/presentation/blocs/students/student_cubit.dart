import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/grade_model.dart';
import '../../../data/models/schedule_model.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../data/models/attendance_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/enrollment_model.dart';

// ── ESTADOS ──────────────────────────────────────────────────
abstract class StudentState extends Equatable {
  const StudentState();
  @override
  List<Object?> get props => [];
}

class StudentInitial extends StudentState {}

class StudentLoading extends StudentState {}

class StudentDashboardLoaded extends StudentState {
  final Map<String, dynamic> data;
  const StudentDashboardLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class StudentGradesLoaded extends StudentState {
  final List<GradeModel> grades;
  final double average;
  const StudentGradesLoaded(this.grades, this.average);
  @override
  List<Object?> get props => [grades, average];
}

class StudentScheduleLoaded extends StudentState {
  final List<ScheduleModel> schedule;
  const StudentScheduleLoaded(this.schedule);
  @override
  List<Object?> get props => [schedule];
}

class StudentAttendanceLoaded extends StudentState {
  final List<AttendanceModel> attendance;
  const StudentAttendanceLoaded(this.attendance);
  @override
  List<Object?> get props => [attendance];
}

// NUEVO: Estado para cuando el perfil se cargue con éxito
class StudentProfileLoaded extends StudentState {
  final UserModel user;
  const StudentProfileLoaded(this.user);
  @override
  List<Object?> get props => [user];
}

class StudentError extends StudentState {
  final String message;
  const StudentError(this.message);
  @override
  List<Object?> get props => [message];
}

class StudentEnrollmentsLoaded extends StudentState {
  final List<EnrollmentModel> enrollments;
  const StudentEnrollmentsLoaded(this.enrollments);
  @override
  List<Object?> get props => [enrollments];
}

// ── CUBIT ─────────────────────────────────────────────────────
class StudentCubit extends Cubit<StudentState> {
  final StudentRepository _repository;

  StudentCubit(this._repository) : super(StudentInitial());

  Future<void> loadDashboard() async {
    emit(StudentLoading());
    try {
      final data = await _repository.getDashboard();
      emit(StudentDashboardLoaded(data));
    } catch (e) {
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadGrades() async {
    emit(StudentLoading());
    try {
      final grades = await _repository.getGrades();

      double average = 0;
      final graded = grades.where((g) => g.score != null).toList();
      if (graded.isNotEmpty) {
        average = graded.fold(0.0, (sum, g) => sum + g.score!) / graded.length;
      }

      emit(StudentGradesLoaded(grades, average));
    } catch (e) {
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadSchedule() async {
    emit(StudentLoading());
    try {
      final schedule = await _repository.getSchedule();
      emit(StudentScheduleLoaded(schedule));
    } catch (e) {
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadAttendance() async {
    emit(StudentLoading());
    try {
      final attendance = await _repository.getAttendance();
      emit(StudentAttendanceLoaded(attendance));
    } catch (e) {
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // NUEVO: Método encargado de resolver la carga infinita de la vista de perfil
  Future<void> loadProfile() async {
    emit(StudentLoading());
    try {
      final Map<String, dynamic> userMap = await _repository.getProfile();
      final user = UserModel.fromJson(userMap);
      emit(StudentProfileLoaded(user));
    } catch (e) {
      // ASEGÚRATE DE QUE SÍ LE ESTÁS PASANDO EL MENSAJE 'e.toString()' AQUÍ ADENTRO:
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // Dentro del cubit:
  Future<void> loadEnrollments() async {
    emit(StudentLoading());
    try {
      final enrollments = await _repository.getEnrollments();
      emit(StudentEnrollmentsLoaded(enrollments));
    } catch (e) {
      emit(StudentError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
