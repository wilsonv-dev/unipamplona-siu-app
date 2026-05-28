import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/announcement_model.dart';
import '../../../data/repositories/admin_repository.dart';

abstract class AdminState extends Equatable {
  const AdminState();
  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminDashboardLoaded extends AdminState {
  final Map<String, dynamic> data;
  const AdminDashboardLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class AdminStudentsLoaded extends AdminState {
  final List<UserModel> students;
  const AdminStudentsLoaded(this.students);
  @override
  List<Object?> get props => [students];
}

class AdminTeachersLoaded extends AdminState {
  final List<UserModel> teachers;
  const AdminTeachersLoaded(this.teachers);
  @override
  List<Object?> get props => [teachers];
}

class AdminAnnouncementsLoaded extends AdminState {
  final List<AnnouncementModel> announcements;
  const AdminAnnouncementsLoaded(this.announcements);
  @override
  List<Object?> get props => [announcements];
}

class AdminSuccess extends AdminState {
  final String message;
  const AdminSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminError extends AdminState {
  final String message;
  const AdminError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminAcademicStatsLoaded extends AdminState {
  final Map<String, dynamic> data;
  const AdminAcademicStatsLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class AdminCubit extends Cubit<AdminState> {
  final AdminRepository _repository;
  AdminCubit(this._repository) : super(AdminInitial());

  Future<void> loadDashboard() async {
    emit(AdminLoading());
    try {
      final data = await _repository.getDashboard();
      emit(AdminDashboardLoaded(data));
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadStudents({String? search}) async {
    emit(AdminLoading());
    try {
      final students = await _repository.getStudents(search: search);
      emit(AdminStudentsLoaded(students));
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadTeachers({String? search}) async {
    emit(AdminLoading());
    try {
      final teachers = await _repository.getTeachers(search: search);
      emit(AdminTeachersLoaded(teachers));
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadAnnouncements() async {
    emit(AdminLoading());
    try {
      final list = await _repository.getAnnouncements();
      emit(AdminAnnouncementsLoaded(list));
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> createAnnouncement(
    String title,
    String body,
    String priority,
  ) async {
    try {
      await _repository.createAnnouncement(title, body, priority);
      emit(const AdminSuccess('Anuncio creado correctamente'));
      await loadAnnouncements();
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> toggleAnnouncement(int id) async {
    try {
      await _repository.toggleAnnouncement(id);
      await loadAnnouncements();
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> toggleUserStatus(int id, String currentList) async {
    try {
      await _repository.toggleUserStatus(id);
      if (currentList == 'students') {
        await loadStudents();
      } else {
        await loadTeachers();
      }
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> loadAcademicStats() async {
    emit(AdminLoading());
    try {
      final data = await _repository.getAcademicStats();
      emit(AdminAcademicStatsLoaded(data));
    } catch (e) {
      emit(AdminError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
