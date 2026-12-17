import 'package:flutter_test/flutter_test.dart';
import 'package:pushare/features/materials/bloc/material_detail_bloc.dart';
import 'package:pushare/features/materials/bloc/materials_bloc.dart';
import 'package:pushare/features/materials/bloc/materials_event.dart';
import 'package:pushare/features/materials/bloc/materials_state.dart';
import 'package:pushare/features/materials/data/materials_repository.dart';
import 'package:pushare/features/materials/data/sample_materials_repository.dart';
import 'package:pushare/features/materials/data/study_material.dart';

/// Fails on the first fetch and succeeds afterwards.
class _FlakyRepository implements MaterialsRepository {
  var _calls = 0;

  @override
  Future<List<StudyMaterial>> fetchMaterials() async {
    if (_calls++ == 0) throw Exception('offline');
    return const SampleMaterialsRepository().fetchMaterials();
  }

  @override
  Future<StudyMaterial?> fetchById(String id) async => null;
}

void main() {
  test('a failed load can be retried', () async {
    final bloc = MaterialsBloc(_FlakyRepository());
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<MaterialsLoading>(),
        isA<MaterialsFailure>(),
        isA<MaterialsLoading>(),
        isA<MaterialsLoaded>(),
      ]),
    );

    bloc.add(const MaterialsRequested());
    await bloc.stream.firstWhere((s) => s is MaterialsFailure);
    bloc.add(const MaterialsRequested());

    await states;
    await bloc.close();
  });

  Future<MaterialsBloc> loaded({String? major}) async {
    final bloc = MaterialsBloc(const SampleMaterialsRepository(), major: major);
    bloc.add(const MaterialsRequested());
    await bloc.stream.firstWhere((s) => s is MaterialsLoaded);
    return bloc;
  }

  test('lists only accepted materials of the given major', () async {
    final bloc = await loaded(major: 'Software Engineering');
    final state = bloc.state as MaterialsLoaded;

    expect(state.all.map((m) => m.id), ['1', '2', '4']);

    await bloc.close();
  });

  test('changing the study year clears the selected course', () async {
    final bloc = await loaded();

    bloc.add(const MaterialsCourseSelected('Operating Systems'));
    await bloc.stream.first;
    expect((bloc.state as MaterialsLoaded).visible.single.id, '1');

    bloc.add(const MaterialsStudyYearSelected(3));
    await bloc.stream.first;
    final state = bloc.state as MaterialsLoaded;
    expect(state.filter.course, isNull);
    expect(state.visible.map((m) => m.id), ['2', '3', '4']);

    await bloc.close();
  });

  test('groups follow the order of the type enum', () async {
    final bloc = await loaded();
    final state = bloc.state as MaterialsLoaded;

    expect(state.groups.keys, StudyMaterialType.values);

    await bloc.close();
  });

  test('an unknown id gives the not-found state', () async {
    final bloc = MaterialDetailBloc(const SampleMaterialsRepository());
    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<MaterialDetailLoading>(),
        isA<MaterialDetailNotFound>(),
      ]),
    );

    bloc.add(const MaterialDetailRequested('missing'));

    await states;
    await bloc.close();
  });
}
