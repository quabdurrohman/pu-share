sealed class MaterialsEvent {
  const MaterialsEvent();
}

final class MaterialsRequested extends MaterialsEvent {
  const MaterialsRequested();
}

final class MaterialsAcademicYearSelected extends MaterialsEvent {
  const MaterialsAcademicYearSelected(this.academicYear);
  final String? academicYear;
}

final class MaterialsStudyYearSelected extends MaterialsEvent {
  const MaterialsStudyYearSelected(this.studyYear);
  final int? studyYear;
}

final class MaterialsCourseSelected extends MaterialsEvent {
  const MaterialsCourseSelected(this.course);
  final String? course;
}
