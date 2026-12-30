import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/discard_guard.dart';
import 'package:sari_scan/components/reveal.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';

/// Adds or edits a customer. Pops with the customer's id once saved, or with
/// an existing customer's id if the user chose to open that one.
class EditCustomerPage extends StatefulWidget {
  const EditCustomerPage({super.key, this.customer, this.initialName = ''});

  final Customer? customer;

  /// Prefills the name of a new customer.
  final String initialName;

  @override
  State<EditCustomerPage> createState() => _EditCustomerPageState();
}

class _EditCustomerPageState extends State<EditCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _saving = false;

  /// Other active customers by lowercased name, to warn about duplicates.
  Map<String, int> _idByName = const {};

  int? get _duplicateId => _idByName[_nameController.text.trim().toLowerCase()];

  bool get _isEditing => widget.customer != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
        text: widget.customer?.name ?? widget.initialName);
    _phoneController =
        TextEditingController(text: widget.customer?.phone ?? '');
    _loadExistingNames();
  }

  Future<void> _loadExistingNames() async {
    final customers = await queryCustomers();
    if (!mounted) return;
    setState(() {
      _idByName = {
        for (final CustomerWithBalance(:customer) in customers)
          if (customer.id != widget.customer?.id)
            customer.name.trim().toLowerCase(): customer.id!,
      };
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final phoneValue = phone.isEmpty ? null : phone;

    late int id;
    final saved = await trySave(() async {
      final customer = widget.customer;
      if (customer == null) {
        id = await insertCustomer(Customer(name: name, phone: phoneValue));
        return;
      }
      id = customer.id!;
      await updateCustomer(customer.copyWith(
        name: name,
        phone: phoneValue,
        clearPhone: phoneValue == null,
      ));
    });

    if (!mounted) return;
    if (saved) return Navigator.of(context).pop(id);
    setState(() => _saving = false);
    showMessage(context, AppLocalizations.of(context)!.saveFailed);
  }

  Widget? _buildDuplicateHint() {
    final id = _duplicateId;
    if (id == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _DuplicateNameHint(
        name: _nameController.text.trim(),
        onOpen: _isEditing ? null : () => Navigator.of(context).pop(id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DiscardGuard(
      fields: [_nameController, _phoneController],
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? l10n.editCustomer : l10n.addCustomer),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    autofocus: !_isEditing,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.customerName,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.pleaseEnterCustomerName;
                      }
                      return null;
                    },
                  ),
                  Reveal(child: _buildDuplicateHint()),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      labelText: l10n.phoneOptional,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.saveCustomer),
            ),
          ],
        ),
      ),
    );
  }
}

/// Non-blocking hint shown when the entered name matches an existing customer.
/// Suggests a distinguishing nickname; it never prevents saving.
class _DuplicateNameHint extends StatelessWidget {
  const _DuplicateNameHint({required this.name, this.onOpen});

  final String name;

  /// Goes to the existing customer instead of adding another.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: 20, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.duplicateNameHint(name),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                if (onOpen != null)
                  TextButton(
                    onPressed: onOpen,
                    child: Text(l10n.openNamed(name)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
