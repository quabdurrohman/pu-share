import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_drawer.dart';
import '../bloc/materials_bloc.dart';
import '../bloc/materials_event.dart';
import '../bloc/materials_state.dart';
import '../data/study_material.dart';
import 'error_retry_view.dart';
import 'material_card.dart';
import 'materials_filter_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materials')),
      drawer: const AppDrawer(),
      body: BlocBuilder<MaterialsBloc, MaterialsState>(
        builder: (context, state) => switch (state) {
          MaterialsInitial() || MaterialsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          MaterialsFailure() => ErrorRetryView(
            message: 'Could not load materials.',
            onRetry: () =>
                context.read<MaterialsBloc>().add(const MaterialsRequested()),
          ),
          MaterialsLoaded() => _MaterialsList(state),
        },
      ),
    );
  }
}

class _MaterialsList extends StatelessWidget {
  const _MaterialsList(this.state);

  final MaterialsLoaded state;

  @override
  Widget build(BuildContext context) {
    // Headers (type) and cards (material) share one scrolling list.
    final rows = <Object>[
      for (final group in state.groups.entries) ...[group.key, ...group.value],
    ];
    return Column(
      children: [
        MaterialsFilterBar(state: state),
        Expanded(
          child: rows.isEmpty
              ? const Center(child: Text('No materials found.'))
              : ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) => switch (rows[index]) {
                    final StudyMaterialType type => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        type.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    final StudyMaterial material => MaterialCard(
                      material: material,
                      onTap: () => context.push(
                        AppRoutes.materialDetailPath(material.id),
                      ),
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
        ),
      ],
    );
  }
}
