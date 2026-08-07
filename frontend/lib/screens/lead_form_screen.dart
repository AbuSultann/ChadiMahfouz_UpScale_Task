import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/lead.dart';
import '../models/lead_status.dart';
import '../providers/leads_provider.dart';
import '../services/api_exception.dart';

Future<bool?> showLeadForm(BuildContext context, {Lead? lead}) {
  final size = MediaQuery.sizeOf(context);
  if (size.width >= 700) {
    final height = size.height > 820 ? 760.0 : size.height * 0.9;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 660,
          height: height,
          child: _LeadFormContent(lead: lead, showHeading: true),
        ),
      ),
    );
  }

  return Navigator.of(
    context,
  ).push<bool>(MaterialPageRoute(builder: (_) => LeadFormScreen(lead: lead)));
}

class LeadFormScreen extends StatelessWidget {
  const LeadFormScreen({this.lead, super.key});

  final Lead? lead;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lead == null ? 'Add lead' : 'Edit lead')),
      body: SafeArea(child: _LeadFormContent(lead: lead, showHeading: false)),
    );
  }
}

class _LeadFormContent extends ConsumerStatefulWidget {
  const _LeadFormContent({required this.lead, required this.showHeading});

  final Lead? lead;
  final bool showHeading;

  @override
  ConsumerState<_LeadFormContent> createState() => _LeadFormContentState();
}

class _LeadFormContentState extends ConsumerState<_LeadFormContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late LeadStatus _status;
  late DateTime _lastContactDate;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.lead != null;

  @override
  void initState() {
    super.initState();
    final lead = widget.lead;
    _nameController = TextEditingController(text: lead?.name ?? '');
    _companyController = TextEditingController(text: lead?.company ?? '');
    _emailController = TextEditingController(text: lead?.email ?? '');
    _phoneController = TextEditingController(text: lead?.phone ?? '');
    _status = lead?.status ?? LeadStatus.newLead;
    _lastContactDate = lead?.lastContactDate.toLocal() ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.showHeading)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit lead' : 'Add a new lead',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF17365D),
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isEditing
                            ? 'Update the contact and pipeline information.'
                            : 'Capture the key details for this opportunity.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF667085),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        if (widget.showHeading) const Divider(height: 1),
        Expanded(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage case final message?) ...[
                    _ErrorPanel(message: message),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _nameController,
                    enabled: !_isSaving,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Name *',
                      hintText: 'e.g. Maya Haddad',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) => _required(value, 'Name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _companyController,
                    enabled: !_isSaving,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Company *',
                      hintText: 'e.g. Cedar & Co.',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    validator: (value) => _required(value, 'Company'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'name@company.com',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      hintText: '+961 70 555 014',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<LeadStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status *',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: LeadStatus.values
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.displayName),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _isSaving
                        ? null
                        : (value) => setState(() => _status = value!),
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Last contact date',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    child: InkWell(
                      onTap: _isSaving ? null : _selectDate,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat(
                                  'MMMM d, yyyy',
                                ).format(_lastContactDate),
                              ),
                            ),
                            const Icon(Icons.calendar_month_outlined, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _isSaving
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Save changes' : 'Add lead'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _required(String? value, String field) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$field is required.';
    if (trimmed.length < 2) return '$field must contain at least 2 characters.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return isValid ? null : 'Enter a valid email address.';
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    final isValid = RegExp(r'^[0-9+()\-.\s]{7,30}$').hasMatch(phone);
    return isValid ? null : 'Enter a valid phone number.';
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _lastContactDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (selected != null && mounted) {
      setState(() => _lastContactDate = selected);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    String? optional(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    final draft = LeadDraft(
      name: _nameController.text.trim(),
      company: _companyController.text.trim(),
      email: optional(_emailController),
      phone: optional(_phoneController),
      status: _status,
      lastContactDate: _lastContactDate,
    );

    try {
      final controller = ref.read(leadsControllerProvider.notifier);
      if (_isEditing) {
        await controller.update(widget.lead!.id, draft);
      } else {
        await controller.create(draft);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
