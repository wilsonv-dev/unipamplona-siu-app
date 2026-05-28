import 'package:flutter_bloc/flutter_bloc.dart';
import 'curriculum_state.dart';
import '../../../data/repositories/student_repository.dart';

class CurriculumCubit extends Cubit<CurriculumState> {
  final StudentRepository _repository;

  CurriculumCubit(this._repository) : super(CurriculumInitial());

  Future<void> loadCurriculum() async {
    emit(CurriculumLoading());
    try {
      final semesters = await _repository.getCurriculum();
      emit(CurriculumLoaded(semesters));
    } catch (e) {
      ('ERROR CURRICULUM: $e');
      emit(CurriculumError('No se pudo cargar el plan de estudios.'));
    }
  }
}
