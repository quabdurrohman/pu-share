import 'package:equatable/equatable.dart';

import '../data/study_material.dart';

/// A null field means "do not filter by this field".
class MaterialsFilter extends Equatable {
  const MaterialsFilter({this.academicYear, this.studyYear, this.course});

  final String? academicYear;
  final int? studyYear;
  final String? course;

  bool matches(StudyMaterial material) =>
      (academicYear == null || material.academicYear == academicYear) &&
      (studyYear == null || material.studyYear == studyYear) &&
      (course == null || material.course == course);

  @override
  List<Object?> get props => [academicYear, studyYear, course];
}
