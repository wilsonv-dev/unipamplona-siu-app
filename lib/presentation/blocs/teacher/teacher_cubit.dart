import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/teacher_repository.dart';
import '../../../data/models/group_student_model.dart';

// ==========================================
// ESTADOS DEL CUBIT
// ==========================================
abstract class TeacherState extends Equatable {
  const TeacherState();
  @override
  List<Object?> get props => [];
}

class TeacherInitial extends TeacherState {}

class TeacherLoading extends TeacherState {}

class TeacherDashboardLoaded extends TeacherState {
  final Map<String, dynamic> data;
  const TeacherDashboardLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class TeacherGroupsLoaded extends TeacherState {
  final List<dynamic> groups;
  const TeacherGroupsLoaded(this.groups);
  @override
  List<Object?> get props => [groups];
}

class TeacherStudentsLoaded extends TeacherState {
  final List<GroupStudentModel> students;
  final int groupId;
  const TeacherStudentsLoaded(this.students, this.groupId);
  @override
  List<Object?> get props => [students, groupId];
}

class TeacherGradeUpdated extends TeacherState {}

class TeacherError extends TeacherState {
  final String message;
  const TeacherError(this.message);
  @override
  List<Object?> get props => [message];
}

class TeacherAttendanceLoaded extends TeacherState {
  final List<dynamic> students;
  final int groupId;
  final String date;
  const TeacherAttendanceLoaded(this.students, this.groupId, this.date);
  @override
  List<Object?> get props => [students, groupId, date];
}

class TeacherScheduleLoaded extends TeacherState {
  final List<dynamic> schedule;
  const TeacherScheduleLoaded(this.schedule);
  @override
  List<Object?> get props => [schedule];
}

class TeacherAttendanceSaved extends TeacherState {}

// ==========================================
// LÓGICA DEL CUBIT (BUSINESS LOGIC)
// ==========================================
class TeacherCubit extends Cubit<TeacherState> {
  final TeacherRepository _repository;

  TeacherCubit(this._repository) : super(TeacherInitial());

  /// Carga las métricas del dashboard principal del docente
  Future<void> loadDashboard() async {
    emit(TeacherLoading());
    try {
      final data = await _repository.getDashboard();
      emit(TeacherDashboardLoaded(data));
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Carga la lista de materias/grupos asignados al docente
  Future<void> loadGroups() async {
    emit(TeacherLoading());
    try {
      final groups = await _repository.getGroups();
      emit(TeacherGroupsLoaded(groups));
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Obtiene los estudiantes matriculados en un grupo específico (Mapeado al modelo tipado)
  Future<void> loadGroupStudents(int groupId) async {
    emit(TeacherLoading());
    try {
      final students = await _repository.getGroupStudents(groupId);
      emit(TeacherStudentsLoaded(students, groupId));
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Carga el reporte de asistencia de un grupo para una fecha específica
  Future<void> loadAttendance(int groupId, String date) async {
    emit(TeacherLoading());
    try {
      final students = await _repository.getAttendance(groupId, date);
      emit(TeacherAttendanceLoaded(students, groupId, date));
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Guarda o actualiza el listado de asistencia (Faltas/Asistencias)
  Future<void> saveAttendance(
    int groupId,
    String date,
    List<Map<String, dynamic>> records,
  ) async {
    try {
      await _repository.saveAttendance(groupId, date, records);
      emit(TeacherAttendanceSaved());
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> submitGrade({
    required int enrollmentId,
    required int groupId,
    required Map<String, dynamic> gradeData,
  }) async {
    try {
      await _repository.upsertGrade(enrollmentId, gradeData);
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // Método:
  Future<void> loadSchedule() async {
    emit(TeacherLoading());
    try {
      final schedule = await _repository.getSchedule();
      emit(TeacherScheduleLoaded(schedule));
    } catch (e) {
      emit(TeacherError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
