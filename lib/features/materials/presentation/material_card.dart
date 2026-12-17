import 'package:flutter/material.dart';

import '../data/study_material.dart';

IconData iconFor(StudyMaterialType type) => switch (type) {
  StudyMaterialType.pdf => Icons.picture_as_pdf,
  StudyMaterialType.link => Icons.link,
  StudyMaterialType.image => Icons.image,
  StudyMaterialType.text => Icons.notes,
};

class MaterialCard extends StatelessWidget {
  const MaterialCard({super.key, required this.material, required this.onTap});

  final StudyMaterial material;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(iconFor(material.type)),
        title: Text(material.title),
        subtitle: Text('${material.course} · ${material.academicYear}'),
        onTap: onTap,
      ),
    );
  }
}
