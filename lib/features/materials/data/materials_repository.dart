import 'study_material.dart';

abstract interface class MaterialsRepository {
  Future<List<StudyMaterial>> fetchMaterials();

  /// Returns null when no material has this [id].
  Future<StudyMaterial?> fetchById(String id);
}
