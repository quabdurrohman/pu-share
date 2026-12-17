import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/materials_bloc.dart';
import '../bloc/materials_event.dart';
import '../bloc/materials_state.dart';

class MaterialsFilterBar extends StatelessWidget {
  const MaterialsFilterBar({super.key, required this.state});

  final MaterialsLoaded state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MaterialsBloc>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _dropdown<String>(
              allLabel: 'Any term',
              value: state.filter.academicYear,
              options: state.academicYears,
              label: (academicYear) => academicYear,
              onChanged: (value) =>
                  bloc.add(MaterialsAcademicYearSelected(value)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _dropdown<int>(
              allLabel: 'Any year',
              value: state.filter.studyYear,
              options: state.studyYears,
              label: (studyYear) => 'Year $studyYear',
              onChanged: (value) => bloc.add(MaterialsStudyYearSelected(value)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _dropdown<String>(
              allLabel: 'Any course',
              value: state.filter.course,
              options: state.courses,
              label: (course) => course,
              onChanged: (value) => bloc.add(MaterialsCourseSelected(value)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String allLabel,
    required T? value,
    required List<T> options,
    required String Function(T option) label,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButton<T?>(
      isExpanded: true,
      value: value,
      onChanged: onChanged,
      items: [
        DropdownMenuItem<T?>(value: null, child: _itemText(allLabel)),
        for (final option in options)
          DropdownMenuItem<T?>(
            value: option,
            child: _itemText(label(option)),
          ),
      ],
    );
  }

  Widget _itemText(String text) => Text(text, overflow: TextOverflow.ellipsis);
}
