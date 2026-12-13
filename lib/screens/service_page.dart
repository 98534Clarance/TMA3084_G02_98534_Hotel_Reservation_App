import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';
import 'package:hotel_reservation_app/services/realtime_database_service.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';

enum ServiceBackend { realtimeDatabase, cloudFirestore }

class ServicePage extends StatefulWidget {
  const ServicePage({super.key, required this.userId, this.repository});

  final String userId;
  final ServiceRepository? repository;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  static const Map<String, IconData> _iconOptions = {
    'Room': Icons.meeting_room,
    'Laundry': Icons.local_laundry_service,
    'Printing': Icons.print,
    'Study': Icons.menu_book,
    'Hotel': Icons.hotel,
    'Other': Icons.room_service,
  };

  late ServiceBackend _selectedBackend;
  late ServiceRepository _database;
  late Stream<List<ServiceItem>> _services;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedBackend = ServiceBackend.realtimeDatabase;
    _setRepository();
  }

  void _setRepository() {
    _database =
        widget.repository ??
        switch (_selectedBackend) {
          ServiceBackend.realtimeDatabase => RealtimeDatabaseService(),
          ServiceBackend.cloudFirestore => FirestoreService(),
        };
    _services = _database.watchServices(widget.userId);
  }

  void _selectBackend(ServiceBackend backend) {
    if (widget.repository != null || backend == _selectedBackend) return;
    setState(() {
      _selectedBackend = backend;
      _setRepository();
    });
  }

  Future<void> _showServiceForm({ServiceItem? service}) async {
    final draft = await showDialog<_ServiceDraft>(
      context: context,
      builder: (_) =>
          _ServiceFormDialog(service: service, iconOptions: _iconOptions),
    );
    if (!mounted || draft == null) return;
    await _saveService(draft, service);
  }

  Future<void> _saveService(_ServiceDraft draft, ServiceItem? existing) async {
    setState(() => _isSaving = true);
    try {
      final service = ServiceItem(
        id: existing?.id ?? '',
        title: draft.title,
        description: draft.description,
        iconName: draft.iconName,
      );
      if (existing == null) {
        await _database.createService(widget.userId, service);
      } else {
        await _database.updateService(widget.userId, service);
      }
      _showMessage(existing == null ? 'Service added.' : 'Service updated.');
    } on FirebaseException catch (error) {
      _showMessage('Could not save service: ${error.message ?? error.code}');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteService(ServiceItem service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service?'),
        content: Text('Delete "${service.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      await _database.deleteService(widget.userId, service.id);
      _showMessage('Service deleted.');
    } on FirebaseException catch (error) {
      _showMessage('Could not delete service: ${error.message ?? error.code}');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        actions: widget.repository == null
            ? [
                PopupMenuButton<ServiceBackend>(
                  tooltip: 'Choose database',
                  onSelected: _selectBackend,
                  itemBuilder: (context) => [
                    _databaseMenuItem(
                      ServiceBackend.realtimeDatabase,
                      'Realtime Database',
                    ),
                    _databaseMenuItem(
                      ServiceBackend.cloudFirestore,
                      'Cloud Firestore',
                    ),
                  ],
                  icon: const Icon(Icons.storage),
                ),
              ]
            : null,
      ),
      body: StreamBuilder<List<ServiceItem>>(
        stream: _services,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load services: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final services = snapshot.data!;
          if (services.isEmpty) {
            return const Center(
              child: Text('No services yet. Tap + to add one.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    _iconOptions[service.iconName] ?? Icons.room_service,
                  ),
                  title: Text(service.title),
                  subtitle: Text(service.description),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Edit service',
                        onPressed: _isSaving
                            ? null
                            : () => _showServiceForm(service: service),
                        icon: const Icon(Icons.edit),
                      ),
                      IconButton(
                        tooltip: 'Delete service',
                        onPressed: _isSaving
                            ? null
                            : () => _deleteService(service),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : () => _showServiceForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add service'),
      ),
    );
  }

  PopupMenuItem<ServiceBackend> _databaseMenuItem(
    ServiceBackend backend,
    String label,
  ) {
    return PopupMenuItem<ServiceBackend>(
      value: backend,
      child: Row(
        children: [
          Icon(
            backend == _selectedBackend ? Icons.check : Icons.storage,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _ServiceDraft {
  const _ServiceDraft({
    required this.title,
    required this.description,
    required this.iconName,
  });

  final String title;
  final String description;
  final String iconName;
}

class _ServiceFormDialog extends StatefulWidget {
  const _ServiceFormDialog({required this.iconOptions, this.service});

  final ServiceItem? service;
  final Map<String, IconData> iconOptions;

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _selectedIconName;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.service?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.service?.description ?? '',
    );
    _selectedIconName = widget.iconOptions.containsKey(widget.service?.iconName)
        ? widget.service!.iconName
        : widget.iconOptions.keys.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.service == null ? 'Add service' : 'Edit service'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a title.'
                    : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a description.'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(widget.iconOptions[_selectedIconName]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedIconName,
                      items: widget.iconOptions.entries
                          .map(
                            (entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Row(
                                children: [
                                  Icon(entry.value),
                                  const SizedBox(width: 8),
                                  Text(entry.key),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (iconName) {
                        if (iconName != null) {
                          setState(() => _selectedIconName = iconName);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _ServiceDraft(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                iconName: _selectedIconName,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
