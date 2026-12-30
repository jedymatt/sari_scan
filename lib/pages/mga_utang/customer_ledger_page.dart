import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/thumb_bar.dart';
import 'package:sari_scan/components/change_highlight.dart';
import 'package:sari_scan/components/changing_figure.dart';
import 'package:sari_scan/components/delayed_spinner.dart';
import 'package:sari_scan/components/form_sheet.dart';
import 'package:sari_scan/core/brand_theme.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/date_format.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/core/trash.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';
import 'package:sari_scan/pages/mga_utang/edit_customer_page.dart';

/// How a ledger shown beside the customer list keeps in step with it.
class LedgerPane {
  const LedgerPane({
    required this.refreshToken,
    required this.onChanged,
    required this.onTrashed,
  });

  /// Reloads the ledger when it changes.
  final int refreshToken;
  final VoidCallback onChanged;
  final ValueChanged<Customer> onTrashed;
}

enum _MenuAction { edit, trash, deletePermanently }

/// One customer's balance and history, as a page of its own or beside the list.
class CustomerLedgerPage extends StatefulWidget {
  /// Pops with the customer when it moved them to trash.
  const CustomerLedgerPage({super.key, required this.customerId}) : pane = null;

  const CustomerLedgerPage.beside({
    super.key,
    required this.customerId,
    required LedgerPane this.pane,
  });

  final int customerId;
  final LedgerPane? pane;

  @override
  State<CustomerLedgerPage> createState() => _CustomerLedgerPageState();
}

class _CustomerLedgerPageState extends State<CustomerLedgerPage>
    with SingleTickerProviderStateMixin, ChangeHighlight {
  Customer? _customer;
  List<UtangEntry> _entries = const [];
  bool _loadFailed = false;
  bool _showOlder = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(CustomerLedgerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pane?.refreshToken != widget.pane?.refreshToken) _load();
  }

  /// Reloads after a change made here, which the list must also show.
  Future<void> _reloadAfterChange() async {
    widget.pane?.onChanged();
    await _load();
  }

  Future<void> _load() async {
    try {
      final customer = await getCustomer(widget.customerId);
      final entries = await queryEntries(widget.customerId);
      if (!mounted) return;
      final isFirstLoad = _customer == null;
      final before = _entries;
      setState(() {
        _customer = customer;
        _entries = entries;
        _loadFailed = customer == null;
      });
      if (!isFirstLoad) _highlightChange(before, entries);
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _highlightChange(List<UtangEntry> before, List<UtangEntry> after) {
    highlightRow(findOnlyChange(
      before: before,
      after: after,
      idOf: (entry) => entry.id!,
      contentOf: (entry) => (entry.type, entry.amount, entry.note),
    ));
  }

  double get _balance => balanceOf(_entries);

  void _addEntry(UtangType type) {
    recordEntry(
      context,
      customer: _customer!,
      balance: _balance,
      type: type,
      onChanged: _reloadAfterChange,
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

    await _reloadAfterChange();
    if (!mounted) return;
    showMessage(
      context,
      AppLocalizations.of(context)!.entrySaved,
      onUndo: () => runUndo(context, () => updateEntry(entry),
          onUndone: _reloadAfterChange),
    );
  }

  Future<void> _deleteEntry(UtangEntry entry) async {
    Navigator.of(context).pop();
    final l10n = AppLocalizations.of(context)!;
    final deleted = await trySave(() => deleteEntry(entry.id!));
    if (!mounted) return;
    if (!deleted) return showMessage(context, l10n.saveFailed);

    await _reloadAfterChange();
    if (!mounted) return;
    showMessage(
      context,
      l10n.entryDeleted,
      onUndo: () => runUndo(context, () => restoreEntry(entry),
          onUndone: _reloadAfterChange),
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
    final pane = widget.pane;
    if (pane != null) return pane.onTrashed(customer);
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
    if (id != null && mounted) await _reloadAfterChange();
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
            style: BrandTheme.utangButton(Theme.of(context).colorScheme),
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
    final l10n = AppLocalizations.of(context)!;
    final customer = _customer;

    return PopScope(
      // An undo for this page's entries would leave the list page stale.
      onPopInvokedWithResult: (_, __) =>
          ScaffoldMessenger.of(context).hideCurrentSnackBar(),
      child: Scaffold(
        appBar: AppBar(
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
        body: _buildBody(l10n),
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
                    style: BrandTheme.utangButton(colorScheme),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.utang),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _addEntry(UtangType.payment),
                    style: BrandTheme.bayadButton(colorScheme),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(l10n.bayad),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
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
      return const DelayedSpinner();
    }

    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _BalanceCard(
              balance: _balance,
              phone: customer.phone,
              hasEntries: _entries.isNotEmpty,
            ),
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
          ],
        ),
        ..._buildHistory(l10n, canEdit: !customer.isTrashed),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }

  /// The entries as slivers, so a long ledger only builds what is on screen.
  List<Widget> _buildHistory(AppLocalizations l10n, {required bool canEdit}) {
    final balances = runningBalances(_entries);
    final shownCount =
        _showOlder ? _entries.length : currentEntryCount(_entries);
    final olderCount = _entries.length - shownCount;

    return [
      SliverList.builder(
        itemCount: shownCount,
        itemBuilder: (context, index) {
          final entry = _entries[index];
          final dayHeading = _dayHeadingAt(l10n, index);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (dayHeading != null) _DayHeading(dayHeading),
              highlightable(
                id: entry.id!,
                row: _EntryRow(
                  entry: entry,
                  balanceAfter: balances[index],
                  onTap: canEdit ? () => _editEntry(entry) : null,
                ),
              ),
            ],
          );
        },
      ),
      if (olderCount > 0)
        SliverToBoxAdapter(
          child: TextButton(
            onPressed: () => setState(() => _showOlder = true),
            child: Text(l10n.showOlderEntries(olderCount)),
          ),
        ),
    ];
  }

  /// The day to show above the entry at [index], or null when the entry above
  /// it is from the same day.
  String? _dayHeadingAt(AppLocalizations l10n, int index) {
    final dates = entryDateFormat(Localizations.localeOf(context));
    final day = dates.format(_entries[index].createdAt!);
    if (index > 0 && dates.format(_entries[index - 1].createdAt!) == day) {
      return null;
    }
    return day == dates.format(DateTime.now()) ? l10n.today : day;
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.phone,
    required this.hasEntries,
  });

  final double balance;
  final String? phone;
  final bool hasEntries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final isOwing = balance > 0;

    return AnimatedContainer(
      duration: Motion.of(context, Motion.standard),
      curve: Motion.curve,
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOwing
            ? colorScheme.errorContainer
            : colorScheme.surfaceContainerHigh,
        borderRadius: BrandTheme.cardRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isOwing) Text(l10n.owes, style: theme.textTheme.bodyLarge),
          if (balance < 0)
            Text(l10n.storeOwes, style: theme.textTheme.bodyLarge),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChangingFigure(
                  value: balance,
                  child: Text(
                    balance == 0
                        ? l10n.settled
                        : phpFormat.format(balance.abs()),
                    style: theme.textTheme.displayMedium?.copyWith(
                      color:
                          isOwing ? colorScheme.error : colorScheme.secondary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                _SettledCheck(isShown: balance == 0 && hasEntries),
              ],
            ),
          ),
          if (phone != null) Text(phone!, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Pops in when a customer finishes paying.
class _SettledCheck extends StatelessWidget {
  const _SettledCheck({required this.isShown});

  // Starts late, once the payment sheet is out of the way.
  static const _duration = Duration(milliseconds: 400);
  static const _popIn = Interval(0.4, 1, curve: Curves.easeOutBack);

  final bool isShown;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.of(context, _duration),
      reverseDuration: Duration.zero,
      switchInCurve: _popIn,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: isShown
          ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Icon(
                Icons.check_circle,
                size: 40,
                color: Theme.of(context).colorScheme.secondary,
              ),
            )
          : const SizedBox.shrink(),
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
    final color = isDebt ? colorScheme.error : colorScheme.secondary;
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
