import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/materials_repository.dart';
import '../data/study_material.dart';

final class MaterialDetailRequested {
  const MaterialDetailRequested(this.id);
  final String id;
}

sealed class MaterialDetailState {
  const MaterialDetailState();
}

final class MaterialDetailInitial extends MaterialDetailState {
  const MaterialDetailInitial();
}

final class MaterialDetailLoading extends MaterialDetailState {
  const MaterialDetailLoading();
}

final class MaterialDetailLoaded extends MaterialDetailState {
  const MaterialDetailLoaded(this.material);
  final StudyMaterial material;
}

final class MaterialDetailNotFound extends MaterialDetailState {
  const MaterialDetailNotFound();
}

final class MaterialDetailFailure extends MaterialDetailState {
  const MaterialDetailFailure();
}

class MaterialDetailBloc
    extends Bloc<MaterialDetailRequested, MaterialDetailState> {
  MaterialDetailBloc(this._repository) : super(const MaterialDetailInitial()) {
    on<MaterialDetailRequested>(_onRequested);
  }

  final MaterialsRepository _repository;

  Future<void> _onRequested(
    MaterialDetailRequested event,
    Emitter<MaterialDetailState> emit,
  ) async {
    emit(const MaterialDetailLoading());
    try {
      final material = await _repository.fetchById(event.id);
      emit(
        material == null
            ? const MaterialDetailNotFound()
            : MaterialDetailLoaded(material),
      );
    } on Exception {
      emit(const MaterialDetailFailure());
    }
  }
}
