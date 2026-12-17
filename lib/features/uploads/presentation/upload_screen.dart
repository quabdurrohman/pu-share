import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_drawer.dart';
import '../bloc/upload_form_bloc.dart';
import '../bloc/upload_validators.dart';
import '../data/upload_file_picker.dart';
import '../data/upload_item.dart';
import '../data/upload_repository.dart';

/// Upload form screen where students attach and submit course materials.
class UploadScreen extends StatelessWidget {
  const UploadScreen({
    super.key,
    this.uploaderId = 'demo-student',
    this.uploadRepository,
    this.filePicker,
  });

  final String uploaderId;
  final UploadRepository? uploadRepository;
  final UploadFilePicker? filePicker;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UploadFormBloc(
        uploadRepository: uploadRepository ?? InMemoryUploadRepository(),
        filePicker: filePicker ?? const DeviceUploadFilePicker(),
      ),
      child: UploadView(uploaderId: uploaderId),
    );
  }
}

/// Inner view separated from [BlocProvider] so widget tests can inject a mock Bloc.
class UploadView extends StatefulWidget {
  const UploadView({super.key, required this.uploaderId});

  final String uploaderId;

  @override
  State<UploadView> createState() => _UploadViewState();
}

class _UploadViewState extends State<UploadView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _courseController = TextEditingController();
  String? _selectedMajor;
  String? _selectedYear;
  bool _showFileError = false;

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  void _submit(UploadFormState state) {
    final formValid = _formKey.currentState!.validate();
    final fileError = UploadValidators.file(state.selectedFile);
    setState(() => _showFileError = fileError != null);

    if (!formValid || fileError != null) return;

    context.read<UploadFormBloc>().add(UploadSubmitted(
          uploaderId: widget.uploaderId,
          title: _titleController.text,
          major: _selectedMajor ?? '',
          academicYear: _selectedYear ?? '',
          course: _courseController.text,
        ));
  }

  void _resetFormFields() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _courseController.clear();
    setState(() {
      _selectedMajor = null;
      _selectedYear = null;
      _showFileError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UploadFormBloc, UploadFormState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == UploadFormStatus.success) {
          _resetFormFields();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text('Material uploaded and sent for review.'),
                action: SnackBarAction(
                  label: 'My uploads',
                  onPressed: () => context.go(AppRoutes.myUploads),
                ),
              ),
            );
          context.read<UploadFormBloc>().add(const UploadFormReset());
        } else if (state.status == UploadFormStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          context.read<UploadFormBloc>().add(const UploadFormErrorDismissed());
        }
      },
      builder: (context, state) {
        final fileError =
            _showFileError ? UploadValidators.file(state.selectedFile) : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Upload material'),
            actions: [
              TextButton.icon(
                onPressed: state.isSubmitting
                    ? null
                    : () => context.go(AppRoutes.myUploads),
                icon: const Icon(Icons.folder_outlined),
                label: const Text('My uploads'),
              ),
            ],
          ),
          drawer: const AppDrawer(),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('upload_title_field'),
                      controller: _titleController,
                      enabled: !state.isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Material title',
                        hintText: 'e.g. SE202 Midterm Study Guide',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: UploadValidators.title,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: const Key('upload_major_dropdown'),
                      initialValue: _selectedMajor,
                      decoration: const InputDecoration(
                        labelText: 'Major',
                        border: OutlineInputBorder(),
                      ),
                      items: UploadCatalog.majors
                          .map(
                            (major) => DropdownMenuItem(
                              value: major,
                              child: Text(major),
                            ),
                          )
                          .toList(),
                      onChanged: state.isSubmitting
                          ? null
                          : (value) => setState(() => _selectedMajor = value),
                      validator: UploadValidators.major,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: const Key('upload_year_dropdown'),
                      initialValue: _selectedYear,
                      decoration: const InputDecoration(
                        labelText: 'Academic year',
                        border: OutlineInputBorder(),
                      ),
                      items: UploadCatalog.academicYears
                          .map(
                            (year) => DropdownMenuItem(
                              value: year,
                              child: Text(year),
                            ),
                          )
                          .toList(),
                      onChanged: state.isSubmitting
                          ? null
                          : (value) => setState(() => _selectedYear = value),
                      validator: UploadValidators.academicYear,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('upload_course_field'),
                      controller: _courseController,
                      enabled: !state.isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Course',
                        hintText: 'e.g. Mobile Programming',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                      validator: UploadValidators.course,
                    ),
                    const SizedBox(height: 20),
                    _FilePickerCard(
                      selectedFile: state.selectedFile,
                      isPicking: state.isPickingFile,
                      isDisabled: state.isSubmitting,
                      errorText: fileError,
                      onPick: () => context
                          .read<UploadFormBloc>()
                          .add(const UploadFilePickRequested()),
                      onClear: () => context
                          .read<UploadFormBloc>()
                          .add(const UploadFileCleared()),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const Key('upload_submit_button'),
                      onPressed:
                          state.isSubmitting ? null : () => _submit(state),
                      icon: state.isSubmitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        state.isSubmitting ? 'Uploading...' : 'Submit upload',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FilePickerCard extends StatelessWidget {
  const _FilePickerCard({
    required this.selectedFile,
    required this.isPicking,
    required this.isDisabled,
    required this.errorText,
    required this.onPick,
    required this.onClear,
  });

  final PickedUploadFile? selectedFile;
  final bool isPicking;
  final bool isDisabled;
  final String? errorText;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final borderColor = errorText != null ? scheme.error : scheme.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: selectedFile == null
              ? Row(
                  children: [
                    Icon(Icons.attach_file, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Course material file',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            'PDF, DOC, DOCX, PPT, PPTX, TXT (max 25 MB)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('pick_file_button'),
                      onPressed: isDisabled || isPicking ? null : onPick,
                      child: isPicking
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Choose file'),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Icon(Icons.description_outlined, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedFile!.name,
                            style: theme.textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            selectedFile!.formattedSize,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('clear_file_button'),
                      tooltip: 'Remove file',
                      onPressed: isDisabled ? null : onClear,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
