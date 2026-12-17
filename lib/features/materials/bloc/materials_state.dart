import 'package:equatable/equatable.dart';

import '../data/study_material.dart';
import 'materials_filter.dart';

sealed class MaterialsState {
  const MaterialsState();
}

final class MaterialsInitial extends MaterialsState {
  const MaterialsInitial();
}

final class MaterialsLoading extends MaterialsState {
  const MaterialsLoading();
}

final class MaterialsFailure extends MaterialsState {
  const MaterialsFailure();
}

final class MaterialsLoaded extends MaterialsState with Equatable {
  const MaterialsLoaded(this.all, [this.filter = const MaterialsFilter()]);

  final List<StudyMaterial> all;
  final MaterialsFilter filter;

  List<StudyMaterial> get visible => all.where(filter.matches).toList();

  /// [visible] split by type; types with no materials are left out.
  Map<StudyMaterialType, List<StudyMaterial>> get groups {
    final shown = visible;
    return {
      for (final type in StudyMaterialType.values)
        if (shown.any((m) => m.type == type))
          type: shown.where((m) => m.type == type).toList(),
    };
  }

  List<String> get academicYears => _sorted(all.map((m) => m.academicYear));

  List<int> get studyYears => _sorted(all.map((m) => m.studyYear));

  /// Only the courses that exist for the selected years.
  List<String> get courses {
    final scope = MaterialsFilter(
      academicYear: filter.academicYear,
      studyYear: filter.studyYear,
    );
    return _sorted(all.where(scope.matches).map((m) => m.course));
  }

  static List<T> _sorted<T extends Comparable<Object>>(Iterable<T> values) =>
      values.toSet().toList()..sort();

  @override
  List<Object?> get props => [all, filter];
}
