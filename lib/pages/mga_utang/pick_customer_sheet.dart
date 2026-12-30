import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/core/search.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';

/// Asks whose utang it is. Resolves to null when dismissed.
Future<Customer?> showPickCustomerSheet(BuildContext context) =>
    showScrollableSheet(context, scrollable: const CustomerPicker());

class CustomerPicker extends StatefulWidget {
  const CustomerPicker({super.key});

  @override
  State<CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<CustomerPicker> {
  final _nameController = TextEditingController();
  List<CustomerWithBalance> _customers = const [];
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final loaded = await trySave(() async {
      _customers = await queryCustomers();
    });
    if (mounted) setState(() => _failed = !loaded);
  }

  Future<void> _addCustomer(String name) async {
    late int id;
    final saved = await trySave(() async {
      id = await insertCustomer(Customer(name: name));
    });
    if (!mounted) return;
    if (saved) return Navigator.of(context).pop(Customer(id: id, name: name));
    setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: _nameController,
      builder: (context, _) {
        final name = _nameController.text.trim();
        final matches = searchItems(
          _customers,
          name,
          textOf: (item) =>
              '${item.customer.name} ${item.customer.phone ?? ''}',
        );
        // Fills the sheet, so the names do not move under a finger as the
        // search narrows them down.
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: sheetPadding,
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(child: _buildSearch(l10n)),
                  SliverList.builder(
                    itemCount: matches.length,
                    itemBuilder: (context, index) => _buildRow(matches[index]),
                  ),
                  if (name.isNotEmpty && matches.isEmpty)
                    SliverToBoxAdapter(
                      child: FilledButton(
                        onPressed: () => _addCustomer(name),
                        child: Text(l10n.addNamed(name)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearch(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(l10n.whoseUtang),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.searchCustomers,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        if (_failed) SaveFailedText(l10n.saveFailed),
      ],
    );
  }

  Widget _buildRow(CustomerWithBalance item) {
    return RecordRow(
      title: item.customer.name,
      subtitle: item.customer.phone,
      amount: BalanceText(item.balance),
      onTap: () => Navigator.of(context).pop(item.customer),
    );
  }
}
