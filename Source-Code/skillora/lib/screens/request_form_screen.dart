import 'package:flutter/material.dart';
import '../models/community_request.dart';
import '../models/skill_record.dart';
import '../state/skillora_controller.dart';
import '../utilities/app_dialogs.dart';
import '../utilities/validators.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/responsive_container.dart';

/// Form screen to create or edit a community request.
class RequestFormScreen extends StatefulWidget {
  final SkilloraController controller;
  final CommunityRequest? existingRequest;

  const RequestFormScreen({
    super.key,
    required this.controller,
    this.existingRequest,
  });

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _requestedByController;
  late final TextEditingController _neighbourhoodController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;
  late String _category;
  late RequestStatus _status;

  bool get _isEditing => widget.existingRequest != null;

  @override
  void initState() {
    super.initState();
    final req = widget.existingRequest;
    _titleController = TextEditingController(text: req?.title ?? '');
    _requestedByController = TextEditingController(text: req?.requestedBy ?? '');
    _neighbourhoodController = TextEditingController(text: req?.neighbourhood ?? '');
    _descriptionController = TextEditingController(text: req?.description ?? '');
    _notesController = TextEditingController(text: req?.notes ?? '');
    _category = req?.category ?? SkillCategories.all.first;
    _status = req?.status ?? RequestStatus.open;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _requestedByController.dispose();
    _neighbourhoodController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final request = CommunityRequest(
      id: widget.existingRequest?.id ?? 'rq-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      requestedBy: _requestedByController.text.trim(),
      neighbourhood: _neighbourhoodController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _status,
      notes: _notesController.text.trim(),
      createdAt: widget.existingRequest?.createdAt ?? DateTime.now(),
    );

    if (_isEditing) {
      await widget.controller.updateRequest(request);
    } else {
      await widget.controller.addRequest(request);
    }

    if (!mounted) return;
    AppDialogs.showSnackBar(
      context,
      _isEditing ? 'Request updated!' : 'Community request created!',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Request' : 'New Request'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            bottomPadding: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Request Title *',
                          hintText: 'e.g., Help repairing study chair',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 4,
                          errorMessage: 'Enter a request title',
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: SkillCategories.all
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _requestedByController,
                        decoration: const InputDecoration(
                          labelText: 'Requested By *',
                          hintText: 'Your name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter requester name',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _neighbourhoodController,
                        decoration: const InputDecoration(
                          labelText: 'Neighbourhood *',
                          hintText: 'e.g., Cedar Lane',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 2,
                          errorMessage: 'Enter neighbourhood',
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<RequestStatus>(
                        initialValue: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(Icons.flag_outlined),
                        ),
                        items: RequestStatus.values
                            .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _status = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Explain what help is needed and preferred time...',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) => Validators.minLength(
                          v,
                          minLength: 6,
                          errorMessage: 'Describe the request',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Follow-up Notes (optional)',
                          hintText: 'Who is helping or next steps...',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_isEditing ? 'Save Changes' : 'Create Request'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
