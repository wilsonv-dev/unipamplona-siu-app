import '../../../data/models/curriculum_model.dart';

abstract class CurriculumState {}

class CurriculumInitial extends CurriculumState {}

class CurriculumLoading extends CurriculumState {}

class CurriculumLoaded extends CurriculumState {
  final List<SemesterModel> semesters;
  CurriculumLoaded(this.semesters);
}

class CurriculumError extends CurriculumState {
  final String message;
  CurriculumError(this.message);
}
