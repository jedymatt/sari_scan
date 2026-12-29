import 'package:flutter/material.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/thumb_bar.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/crimped_border.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/date_format.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/core/trash.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';
import 'package:sari_scan/pages/mga_utang/edit_customer_page.dart';

const _headerColorDuration = Duration(milliseconds: 450);

enum _MenuAction { edit, trash, deletePermanently }

/// One customer's balance and history. Pops with the customer when it moved
/// them to trash.
class CustomerLedgerPage extends StatefulWidget {
  const CustomerLedgerPage({super.key, required this.customerId});

  final int customerId;

  @override
  State<CustomerLedgerPage> createState() => _CustomerLedgerPageState();
}

class _CustomerLedgerPageState extends State<CustomerLedgerPage> {
  Customer? _customer;
  List<UtangEntry> _entries = const [];
  bool _loadFailed = false;
  bool _showOlder = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final customer = await getCustomer(widget.customerId);
      final entries = await queryEntries(widget.customerId);
      if (!mounted) return;
      setState(() {
        _customer = customer;
        _entries = entries;
        _loadFailed = customer == null;
      });
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  double get _balance => balanceOf(_entries);

  void _addEntry(UtangType type) {
    recordEntry(
      context,
      customer: _customer!,
      balance: _balance,
      type: type,
      onChanged: _load,
    );
  }

  Future<void> _editEntry(UtangEntry entry) async {
    final draft = await showFormSheet<EntryDraft>(
      context,
      form: AddEntryForm(
        type: entry.type,
        entry: entry,
        balance: roundToCentavos(_balance - balanceOf([entry])),
        onSave: (draft) => updateEntry(UtangEntry(
          id: entry.id,
          customerId: entry.customerId,
          type: draft.type,
          amount: draft.amount,
          note: draft.note,
        )),
        onDelete: () => _deleteEntry(entry),
      ),
    );
    if (draft == null || !mounted) return;

    await _load();
    if (!mounted) return;
    showMessage(
      context,
      AppLocalizations.of(context)!.entrySaved,
      onUndo: () => runUndo(context, () => updateEntry(entry), onUndone: _load),
    );
  }

  Future<void> _deleteEntry(UtangEntry entry) async {
    Navigator.of(context).pop();
    final l10n = AppLocalizations.of(context)!;
    final deleted = await trySave(() => deleteEntry(entry.id!));
    if (!mounted) return;
    if (!deleted) return showMessage(context, l10n.saveFailed);

    await _load();
    if (!mounted) return;
    showMessage(
      context,
      l10n.entryDeleted,
      onUndo: () =>
          runUndo(context, () => restoreEntry(entry), onUndone: _load),
    );
  }

  Future<void> _moveToTrash() async {
    final customer = _customer!;
    final moved = await trySave(() => setCustomerTrashed(customer.id!, true));
    if (!mounted) return;
    if (!moved) {
      return showMessage(context, AppLocalizations.of(context)!.saveFailed);
    }
    // The list page owns the undo message so it can reload after a restore.
    Navigator.of(context).pop(customer);
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context)!;
    final restored =
        await trySave(() => setCustomerTrashed(widget.customerId, false));
    if (!mounted) return;
    if (!restored) return showMessage(context, l10n.saveFailed);
    Navigator.of(context).pop();
    showMessage(context, l10n.restored);
  }

  Future<void> _editCustomer() async {
    final id = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => EditCustomerPage(customer: _customer),
      ),
    );
    if (id != null && mounted) await _load();
  }

  Future<void> _deletePermanently() async {
    final l10n = AppLocalizations.of(context)!;
    final customer = _customer!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deletePermanently),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.confirmDeleteCustomer(customer.name)),
            if (_balance > 0) ...[
              const SizedBox(height: 8),
              Text(l10n.outstandingBalanceWarning(phpFormat.format(_balance))),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: BrandTheme.chiliButton(Theme.of(context).colorScheme),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await trySave(() => deleteCustomer(customer.id!));
    if (!mounted) return;
    if (!deleted) return showMessage(context, l10n.saveFailed);
    Navigator.of(context).pop();
    showMessage(context, l10n.customerDeleted(customer.name));
  }

  void _onMenuAction(_MenuAction action) {
    switch (action) {
      case _MenuAction.edit:
        _editCustomer();
      case _MenuAction.trash:
        _moveToTrash();
      case _MenuAction.deletePermanently:
        _deletePermanently();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final customer = _customer;
    final balanceColor = _balance > 0
        ? BrandTheme.debtHeader(theme.colorScheme)
        : theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary;

    return TweenAnimationBuilder<Color?>(
      // A new key once loaded, so opening the page does not animate.
      key: ValueKey(customer == null),
      tween: ColorTween(end: balanceColor),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _headerColorDuration,
      builder: (context, headerColor, _) =>
          _buildPage(l10n, customer, headerColor!),
    );
  }

  Widget _buildPage(
      AppLocalizations l10n, Customer? customer, Color headerColor) {
    return PopScope(
      // An undo for this page's entries would leave the list page stale.
      onPopInvokedWithResult: (_, __) =>
          ScaffoldMessenger.of(context).hideCurrentSnackBar(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: headerColor,
          foregroundColor: Colors.white,
          // The color carries on into _BalanceHeader, which has the crimp.
          shape: const Border(),
          title: Text(customer?.name ?? ''),
          actions: [
            if (customer != null)
              PopupMenuButton<_MenuAction>(
                onSelected: _onMenuAction,
                itemBuilder: (context) => [
                  if (customer.isTrashed)
                    PopupMenuItem(
                      value: _MenuAction.deletePermanently,
                      child: Text(l10n.deletePermanently),
                    )
                  else ...[
                    PopupMenuItem(
                      value: _MenuAction.edit,
                      child: Text(l10n.editCustomer),
                    ),
                    PopupMenuItem(
                      value: _MenuAction.trash,
                      child: Text(l10n.moveToTrash),
                    ),
                  ],
                ],
              ),
          ],
        ),
        body: _buildBody(l10n, headerColor),
        bottomNavigationBar:
            customer == null ? null : _buildActions(l10n, customer),
      ),
    );
  }

  Widget _buildActions(AppLocalizations l10n, Customer customer) {
    final colorScheme = Theme.of(context).colorScheme;

    return ThumbBar(
      color: colorScheme.surfaceContainerHighest,
      child: customer.isTrashed
          ? SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _restore,
                icon: const Icon(Icons.restore),
                label: Text(l10n.restore),
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _addEntry(UtangType.debt),
                    style: BrandTheme.chiliButton(colorScheme),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.utang),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _addEntry(UtangType.payment),
                    style: BrandTheme.tealButton(colorScheme),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(l10n.bayad),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, Color headerColor) {
    if (_loadFailed) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        actionLabel: l10n.tryAgain,
        onAction: _load,
      );
    }
    final customer = _customer;
    if (customer == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _BalanceHeader(
          color: headerColor,
          balance: _balance,
          phone: customer.phone,
        ),
        const SizedBox(height: 24),
        if (customer.isTrashed)
          _TrashNotice(
            text: l10n.deletesInDays(
                daysUntilPurge(customer.deletedAt!, DateTime.now())),
          ),
        if (_entries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(l10n.noEntriesYet, textAlign: TextAlign.center),
          ),
        ..._buildHistory(l10n, canEdit: !customer.isTrashed),
      ],
    );
  }

  List<Widget> _buildHistory(AppLocalizations l10n, {required bool canEdit}) {
    final dates = entryDateFormat(Localizations.localeOf(context));
    final today = dates.format(DateTime.now());
    final balances = runningBalances(_entries);

    final shownCount =
        _showOlder ? _entries.length : currentEntryCount(_entries);

    final rows = <Widget>[];
    String? currentDay;
    for (final (index, entry) in _entries.take(shownCount).indexed) {
      final day = dates.format(entry.createdAt!);
      if (day != currentDay) {
        rows.add(_DayHeading(day == today ? l10n.today : day));
        currentDay = day;
      }
      rows.add(_EntryRow(
        entry: entry,
        balanceAfter: balances[index],
        onTap: canEdit ? () => _editEntry(entry) : null,
      ));
    }
    final olderCount = _entries.length - shownCount;
    if (olderCount > 0) {
      rows.add(TextButton(
        onPressed: () => setState(() => _showOlder = true),
        child: Text(l10n.showOlderEntries(olderCount)),
      ));
    }
    return rows;
  }
}

class _BalanceHeader extends StatelessWidget {
  const _BalanceHeader({
    required this.color,
    required this.balance,
    required this.phone,
  });

  final Color color;
  final double balance;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    const foreground = Colors.white;
    final textStyle = theme.textTheme.bodyLarge?.copyWith(color: foreground);

    return Material(
      color: color,
      shape: const CrimpedBorder.bottomOverhang(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (balance > 0) Text(l10n.owes, style: textStyle),
            if (balance < 0) Text(l10n.storeOwes, style: textStyle),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                balance == 0 ? l10n.settled : phpFormat.format(balance.abs()),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (phone != null) Text(phone!, style: textStyle),
          ],
        ),
      ),
    );
  }
}

class _TrashNotice extends StatelessWidget {
  const _TrashNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BrandTheme.controlRadius,
      ),
      child: Row(
        children: [
          Icon(Icons.delete_outline, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: colorScheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeading extends StatelessWidget {
  const _DayHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.balanceAfter,
    required this.onTap,
  });

  static const _barWidth = 4.0;

  final UtangEntry entry;
  final double balanceAfter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final isDebt = entry.type == UtangType.debt;
    final color = isDebt ? colorScheme.error : colorScheme.primary;
    final time = entryTimeFormat(Localizations.localeOf(context))
        .format(entry.createdAt!);
    final sign = isDebt ? '+' : '-';
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: colorScheme.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: _barWidth)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isDebt ? l10n.utang : l10n.bayad,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$sign${phpFormat.format(entry.amount)}',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontSize: 20, color: color),
                    ),
                  ),
                ),
              ],
            ),
            if (entry.note != null)
              Text(entry.note!, style: theme.textTheme.bodyLarge),
            Text(
              '$time · '
              '${l10n.entryBalance(describeBalance(l10n, balanceAfter))}',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
