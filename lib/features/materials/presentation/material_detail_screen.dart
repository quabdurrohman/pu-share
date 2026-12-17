import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../bloc/material_detail_bloc.dart';
import '../data/study_material.dart';
import 'error_retry_view.dart';
import 'material_card.dart';

class MaterialDetailScreen extends StatelessWidget {
  const MaterialDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material')),
      body: BlocBuilder<MaterialDetailBloc, MaterialDetailState>(
        builder: (context, state) => switch (state) {
          MaterialDetailInitial() || MaterialDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          MaterialDetailNotFound() => const Center(
            child: Text('This material does not exist.'),
          ),
          MaterialDetailFailure() => ErrorRetryView(
            message: 'Could not load this material.',
            onRetry: () => context.read<MaterialDetailBloc>().add(
              MaterialDetailRequested(id),
            ),
          ),
          MaterialDetailLoaded(:final material) => _Details(material),
        },
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.material);

  final StudyMaterial material;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(material.title, style: text.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            Chip(label: Text(material.course)),
            Chip(label: Text(material.academicYear)),
            Chip(label: Text('Year ${material.studyYear}')),
            Chip(
              avatar: Icon(iconFor(material.type)),
              label: Text(material.type.label),
            ),
          ],
        ),
        if (material.description case final description?) ...[
          const SizedBox(height: 16),
          Text(description),
        ],
        const SizedBox(height: 16),
        _content(),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () =>
              context.push(AppRoutes.aiSummaryPath(material.id)),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('AI summary'),
        ),
      ],
    );
  }

  Widget _content() => switch (material.type) {
    StudyMaterialType.image => Image.network(
      material.content,
      errorBuilder: (context, error, stackTrace) =>
          const Text('Could not load the image.'),
    ),
    StudyMaterialType.link => SelectableText(material.content),
    StudyMaterialType.text => Text(material.content),
    StudyMaterialType.pdf => ListTile(
      leading: Icon(iconFor(material.type)),
      title: Text(material.content),
    ),
  };
}
