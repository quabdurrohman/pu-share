import 'materials_repository.dart';
import 'study_material.dart';

/// Serves a fixed in-memory catalogue.
class SampleMaterialsRepository implements MaterialsRepository {
  const SampleMaterialsRepository();

  static final _materials = [
    StudyMaterial(
      id: '1',
      title: 'Process scheduling notes',
      major: 'Software Engineering',
      studyYear: 2,
      academicYear: '2025/2026 spring',
      course: 'Operating Systems',
      type: StudyMaterialType.pdf,
      content: 'scheduling.pdf',
      status: StudyMaterialStatus.accepted,
      uploadedByUserEmail: 'student1@newuu.uz',
      uploadedAt: DateTime(2026, 3, 10),
      description: 'FCFS, round robin and priority scheduling.',
    ),
    StudyMaterial(
      id: '2',
      title: 'Widget and state cheat sheet',
      major: 'Software Engineering',
      studyYear: 3,
      academicYear: '2026/2027 fall',
      course: 'Mobile Programming',
      type: StudyMaterialType.text,
      content: 'A StatefulWidget keeps mutable data in a State object.',
      status: StudyMaterialStatus.accepted,
      uploadedByUserEmail: 'student2@newuu.uz',
      uploadedAt: DateTime(2026, 9, 21),
    ),
    StudyMaterial(
      id: '3',
      title: 'Gradient descent overview',
      major: 'Computer Science',
      studyYear: 3,
      academicYear: '2026/2027 fall',
      course: 'Machine Learning',
      type: StudyMaterialType.link,
      content: 'https://en.wikipedia.org/wiki/Gradient_descent',
      status: StudyMaterialStatus.accepted,
      uploadedByUserEmail: 'student3@newuu.uz',
      uploadedAt: DateTime(2026, 10, 2),
    ),
    StudyMaterial(
      id: '4',
      title: 'Network image example',
      major: 'Software Engineering',
      studyYear: 3,
      academicYear: '2026/2027 fall',
      course: 'Mobile Programming',
      type: StudyMaterialType.image,
      content:
          'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl.jpg',
      status: StudyMaterialStatus.accepted,
      uploadedByUserEmail: 'student2@newuu.uz',
      uploadedAt: DateTime(2026, 10, 5),
    ),
    StudyMaterial(
      id: '5',
      title: 'Unreviewed exam answers',
      major: 'Software Engineering',
      studyYear: 2,
      academicYear: '2025/2026 spring',
      course: 'Operating Systems',
      type: StudyMaterialType.pdf,
      content: 'answers.pdf',
      status: StudyMaterialStatus.pending,
      uploadedByUserEmail: 'student1@newuu.uz',
      uploadedAt: DateTime(2026, 12, 1),
    ),
  ];

  @override
  Future<List<StudyMaterial>> fetchMaterials() async => _materials;

  @override
  Future<StudyMaterial?> fetchById(String id) async {
    for (final material in _materials) {
      if (material.id == id) return material;
    }
    return null;
  }
}
