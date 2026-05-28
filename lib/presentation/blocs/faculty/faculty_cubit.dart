import 'package:flutter_bloc/flutter_bloc.dart';

// ESTADOS
abstract class FacultyState {}

class FacultyInitial extends FacultyState {}

class FacultyLoading extends FacultyState {}

class FacultyLoaded extends FacultyState {
  final List<dynamic> faculties; // Aquí llega la lista real del backend
  FacultyLoaded(this.faculties);
}

class FacultyError extends FacultyState {
  final String message;
  FacultyError(this.message);
}

// CUBIT
class FacultyCubit extends Cubit<FacultyState> {
  final dynamic
  repository; // Tu repositorio inyectado (ej: AdminRepository o FacultyRepository)

  FacultyCubit(this.repository) : super(FacultyInitial());

  Future<void> loadFaculties() async {
    emit(FacultyLoading());
    try {
      // Reemplaza por tu llamada real al repositorio que va a Node.js/Prisma
      final data = await repository.getFacultiesWithPrograms();
      emit(FacultyLoaded(data));
    } catch (e) {
      emit(FacultyError('No se pudo cargar la estructura académica'));
    }
  }
}
