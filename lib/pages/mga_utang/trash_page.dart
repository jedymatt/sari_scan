import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/components/delayed_spinner.dart';
import 'package:sari_scan/core/trash.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';

/// Customers waiting to be deleted. Open one to restore it.
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  List<CustomerWithBalance>? _customers;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await purgeExpiredTrash();
      final customers = await queryCustomers(trashed: true);
      if (!mounted) return;
      setState(() {
        _customers = customers;
        _loadFailed = false;
      });
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _openLedger(int customerId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CustomerLedgerPage(customerId: customerId),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trash)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final customers = _customers;
    if (_loadFailed) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        actionLabel: l10n.tryAgain,
        onAction: _load,
      );
    }
    if (customers == null) {
      return const DelayedSpinner();
    }
    if (customers.isEmpty) {
      return EmptyState(
        icon: Icons.delete_outline,
        title: l10n.noTrashedCustomers,
      );
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ListView.builder(
      padding: EdgeInsets.only(top: 16, bottom: 24 + bottomInset),
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final item = customers[index];
        return RecordRow(
          title: item.customer.name,
          subtitle: l10n.deletesInDays(
              daysUntilPurge(item.customer.deletedAt!, DateTime.now())),
          amount: BalanceText(item.balance),
          onTap: () => _openLedger(item.customer.id!),
        );
      },
    );
  }
}
