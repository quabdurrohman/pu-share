import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/materials_repository.dart';
import '../data/study_material.dart';
import 'materials_event.dart';
import 'materials_filter.dart';
import 'materials_state.dart';

class MaterialsBloc extends Bloc<MaterialsEvent, MaterialsState> {
  /// [major] limits the list to one major; null shows every major.
  MaterialsBloc(this._repository, {this.major})
    : super(const MaterialsInitial()) {
    on<MaterialsRequested>(_onRequested);
    on<MaterialsAcademicYearSelected>(
      (event, emit) => _applyFilter(
        emit,
        (old) => MaterialsFilter(
          academicYear: event.academicYear,
          studyYear: old.studyYear,
        ),
      ),
    );
    on<MaterialsStudyYearSelected>(
      (event, emit) => _applyFilter(
        emit,
        (old) => MaterialsFilter(
          academicYear: old.academicYear,
          studyYear: event.studyYear,
        ),
      ),
    );
    on<MaterialsCourseSelected>(
      (event, emit) => _applyFilter(
        emit,
        (old) => MaterialsFilter(
          academicYear: old.academicYear,
          studyYear: old.studyYear,
          course: event.course,
        ),
      ),
    );
  }

  final MaterialsRepository _repository;
  final String? major;

  Future<void> _onRequested(
    MaterialsRequested event,
    Emitter<MaterialsState> emit,
  ) async {
    emit(const MaterialsLoading());
    try {
      final materials = await _repository.fetchMaterials();
      emit(MaterialsLoaded(materials.where(_isListed).toList()));
    } on Exception {
      emit(const MaterialsFailure());
    }
  }

  bool _isListed(StudyMaterial material) =>
      material.status == StudyMaterialStatus.accepted &&
      (major == null || material.major == major);

  /// Filters only make sense once data is loaded; otherwise ignore them.
  void _applyFilter(
    Emitter<MaterialsState> emit,
    MaterialsFilter Function(MaterialsFilter old) change,
  ) {
    final current = state;
    if (current is MaterialsLoaded) {
      emit(MaterialsLoaded(current.all, change(current.filter)));
    }
  }
}
