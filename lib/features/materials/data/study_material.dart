import 'package:equatable/equatable.dart';

/// Declaration order is the order of the groups on Home.
/// Not called MaterialType: Flutter already has a class with that name.
enum StudyMaterialType {
  pdf('PDF'),
  link('Link'),
  image('Image'),
  text('Text');

  const StudyMaterialType(this.label);

  final String label;
}

enum StudyMaterialStatus { pending, accepted, rejected }

class StudyMaterial extends Equatable {
  const StudyMaterial({
    required this.id,
    required this.title,
    required this.major,
    required this.studyYear,
    required this.academicYear,
    required this.course,
    required this.type,
    required this.content,
    required this.status,
    required this.uploadedByUserEmail,
    required this.uploadedAt,
    this.description,
    this.reviewedAt,
  });

  final String id;
  final String title;
  final String major;
  final int studyYear;

  /// For example "2026/2027 fall".
  final String academicYear;
  final String course;
  final StudyMaterialType type;

  /// Text body, URL or file name, depending on [type].
  final String content;
  final StudyMaterialStatus status;
  final String uploadedByUserEmail;
  final DateTime uploadedAt;
  final String? description;
  final DateTime? reviewedAt;

  @override
  List<Object?> get props => [
    id,
    title,
    major,
    studyYear,
    academicYear,
    course,
    type,
    content,
    status,
    uploadedByUserEmail,
    uploadedAt,
    description,
    reviewedAt,
  ];
}
