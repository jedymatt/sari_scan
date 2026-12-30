import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/back_to_top_button.dart';
import 'package:sari_scan/components/balance_text.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/components/change_highlight.dart';
import 'package:sari_scan/components/changing_figure.dart';
import 'package:sari_scan/components/delayed_spinner.dart';
import 'package:sari_scan/components/search_field.dart';
import 'package:sari_scan/components/settings_button.dart';
import 'package:sari_scan/components/sort_button.dart';
import 'package:sari_scan/core/currency.dart';
import 'package:sari_scan/core/date_format.dart';
import 'package:sari_scan/core/feedback.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/core/screen_size.dart';
import 'package:sari_scan/core/search.dart';
import 'package:sari_scan/core/trash.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/mga_utang/add_entry_sheet.dart';
import 'package:sari_scan/pages/mga_utang/customer_ledger_page.dart';
import 'package:sari_scan/pages/mga_utang/edit_customer_page.dart';
import 'package:sari_scan/pages/mga_utang/trash_page.dart';

enum _CustomerSort { biggest, oldest, name }

class MgaUtangPage extends StatefulWidget {
  const MgaUtangPage({super.key, this.refreshToken = 0});

  /// Reloads the list when it changes.
  final int refreshToken;

  @override
  State<MgaUtangPage> createState() => _MgaUtangPageState();
}

class _MgaUtangPageState extends State<MgaUtangPage>
    with SingleTickerProviderStateMixin, ChangeHighlight {
  static const _listFlex = 2;
  static const _ledgerFlex = 3;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  List<CustomerWithBalance>? _customers;
  bool _loadFailed = false;
  _CustomerSort _sort = _CustomerSort.biggest;

  /// Whose ledger is beside the list, on a screen with room for both.
  int? _selectedId;
  int _ledgerRefreshToken = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_showFromTop);
    _load();
  }

  @override
  void didUpdateWidget(MgaUtangPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Rebuilds after a new search or sort, whose best matches come first.
  void _showFromTop() {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() {});
  }

  Future<void> _load() async {
    try {
      final before = _customers;
      final customers = await queryCustomers();
      if (!mounted) return;
      setState(() {
        _customers = customers;
        _loadFailed = false;
        _ledgerRefreshToken++;
      });
      if (before != null) _highlightChange(before, customers);
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _highlightChange(
      List<CustomerWithBalance> before, List<CustomerWithBalance> after) {
    highlightRow(findOnlyChange(
      before: before,
      after: after,
      idOf: (item) => item.customer.id!,
      contentOf: (item) => (item.customer.name, item.balance),
    ));
  }

  List<CustomerWithBalance> _visible(List<CustomerWithBalance> customers) {
    final sorted = switch (_sort) {
      _CustomerSort.name => customers,
      _CustomerSort.biggest => [...customers]
        ..sort((a, b) => b.balance.compareTo(a.balance)),
      _CustomerSort.oldest => [...customers]..sort(_compareOldestDebt),
    };
    return searchItems(
      sorted,
      _searchController.text,
      textOf: (item) => '${item.customer.name} ${item.customer.phone ?? ''}',
    );
  }

  /// Longest-standing debt first, customers who owe nothing last.
  static int _compareOldestDebt(CustomerWithBalance a, CustomerWithBalance b) {
    final aSince = a.owingSince;
    final bSince = b.owingSince;
    if (aSince == null && bSince == null) return 0;
    if (aSince == null) return 1;
    if (bSince == null) return -1;
    return aSince.compareTo(bSince);
  }

  /// Goes straight to the new customer's ledger, ready for their first utang.
  Future<void> _addCustomer() async {
    final id = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) =>
            EditCustomerPage(initialName: _searchController.text.trim()),
      ),
    );
    if (id == null || !mounted) return;
    _searchController.clear();
    await _openLedger(id);
  }

  void _select(int customerId) {
    if (customerId == _selectedId) return;
    FocusScope.of(context).unfocus();
    // Its undo may belong to the ledger that is about to close.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _selectedId = customerId);
  }

  void _onSelectedTrashed(Customer customer) {
    setState(() => _selectedId = null);
    _onLedgerClosed(customer);
  }

  Future<void> _openLedger(int customerId) async {
    if (hasRoomForTwoColumns(context)) {
      _select(customerId);
      return _load();
    }
    final trashed = await Navigator.of(context).push<Customer>(
      MaterialPageRoute(
        builder: (context) => CustomerLedgerPage(customerId: customerId),
      ),
    );
    await _onLedgerClosed(trashed);
  }

  /// The ledger pops with the customer when it moved them to trash.
  Future<void> _onLedgerClosed(Customer? trashed) async {
    if (!mounted) return;
    await _load();
    if (trashed != null && mounted) _showMovedToTrash(trashed);
  }

  void _showMovedToTrash(Customer customer) {
    final l10n = AppLocalizations.of(context)!;
    showMessage(
      context,
      l10n.customerMovedToTrash(customer.name, trashRetention.inDays),
      onUndo: () => runUndo(
        context,
        () => setCustomerTrashed(customer.id!, false),
        onUndone: _load,
      ),
    );
  }

  Future<void> _openTrash() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TrashPage()),
    );
    if (mounted) await _load();
  }

  void _addUtang(CustomerWithBalance item) {
    recordEntry(
      context,
      customer: item.customer,
      balance: item.balance,
      type: UtangType.debt,
      onChanged: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasCustomers = _customers?.isNotEmpty ?? false;
    if (!hasCustomers || !hasRoomForTwoColumns(context)) {
      return _buildListPage(l10n);
    }

    return Scaffold(
      body: Row(
        children: [
          Expanded(flex: _listFlex, child: _buildListPage(l10n)),
          const VerticalDivider(width: 1),
          Expanded(flex: _ledgerFlex, child: _buildSelectedLedger(l10n)),
        ],
      ),
    );
  }

  Widget _buildSelectedLedger(AppLocalizations l10n) {
    final selectedId = _selectedId;
    if (selectedId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.person_outline,
          title: l10n.pickCustomer,
        ),
      );
    }
    return CustomerLedgerPage.beside(
      key: ValueKey(selectedId),
      customerId: selectedId,
      pane: LedgerPane(
        refreshToken: _ledgerRefreshToken,
        onChanged: _load,
        onTrashed: _onSelectedTrashed,
      ),
    );
  }

  Widget _buildListPage(AppLocalizations l10n) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mgaUtang),
        actions: [
          IconButton(
            tooltip: l10n.trash,
            onPressed: _openTrash,
            icon: const Icon(Icons.delete_outline),
          ),
          const SettingsButton(),
        ],
        bottom: SearchField(
          controller: _searchController,
          hint: l10n.searchCustomers,
        ),
      ),
      body: _buildBody(l10n),
      // Centered, so it never covers a row's amount or button.
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: BackToTopButton(controller: _scrollController),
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
        icon: Icons.people_outline,
        title: l10n.noCustomersYet,
        message: l10n.addFirstCustomer,
        actionLabel: l10n.addCustomer,
        onAction: _addCustomer,
      );
    }

    final visible = _visible(customers);
    if (visible.isEmpty) {
      final query = _searchController.text.trim();
      return EmptyState(
        icon: Icons.search_off,
        title: l10n.noMatchFor(query),
        actionLabel: l10n.addNamed(query),
        onAction: _addCustomer,
      );
    }

    final searching = _searchController.text.trim().isNotEmpty;
    return CustomScrollView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        const SliverPadding(padding: EdgeInsets.only(top: 16)),
        if (!searching)
          SliverToBoxAdapter(child: _buildSummary(l10n, customers)),
        SliverList.builder(
          itemCount: visible.length,
          itemBuilder: (context, index) => _buildCustomer(l10n, visible[index]),
          findChildIndexCallback: (key) => _findRowIndex(visible, key),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }

  Widget _buildSummary(
      AppLocalizations l10n, List<CustomerWithBalance> customers) {
    final theme = Theme.of(context);
    final owing = customers.where((item) => item.balance > 0).length;
    final total = totalOutstanding(customers);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.totalOutstanding, style: theme.textTheme.bodyLarge),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ChangingFigure(
              value: total,
              child: Text(
                phpFormat.format(total),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: total > 0
                      ? theme.colorScheme.error
                      : theme.colorScheme.secondary,
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(l10n.owingCount(owing))),
              Flexible(
                child: SortButton(
                  value: _sort,
                  labels: {
                    _CustomerSort.biggest: l10n.sortBiggest,
                    _CustomerSort.oldest: l10n.sortOldest,
                    _CustomerSort.name: l10n.sortByName,
                  },
                  onChanged: (sort) {
                    _sort = sort;
                    _showFromTop();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addCustomer,
              icon: const Icon(Icons.person_add_outlined),
              label: Text(l10n.addCustomer),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String? _describeActivity(AppLocalizations l10n, CustomerWithBalance item) {
    final dates = entryDateFormat(Localizations.localeOf(context));
    final CustomerWithBalance(:owingSince, :lastEntryAt) = item;
    if (owingSince != null) return l10n.owingSince(dates.format(owingSince));
    if (lastEntryAt != null) return l10n.lastEntry(dates.format(lastEntryAt));
    return item.customer.phone;
  }

  Widget _buildCustomer(AppLocalizations l10n, CustomerWithBalance item) {
    if (!hasRoomForTwoColumns(context)) return _buildExpandingRow(l10n, item);

    final customerId = item.customer.id!;
    return KeyedSubtree(
      key: ValueKey(customerId),
      child: highlightable(
        id: customerId,
        row: _buildRow(l10n, item, onTap: () => _select(customerId)),
      ),
    );
  }

  /// A row that grows into the customer's ledger, and shrinks back into place.
  Widget _buildExpandingRow(AppLocalizations l10n, CustomerWithBalance item) {
    final customerId = item.customer.id!;
    final surface = Theme.of(context).colorScheme.surface;

    return OpenContainer<Customer>(
      key: ValueKey(customerId),
      transitionDuration: Motion.page,
      closedColor: surface,
      openColor: surface,
      closedElevation: 0,
      openElevation: 0,
      closedShape: const RoundedRectangleBorder(),
      clipBehavior: Clip.none,
      // The row handles its own taps, as it also has an add button.
      tappable: false,
      onClosed: _onLedgerClosed,
      openBuilder: (context, _) => PopScope(
        canPop: _hasStartedOpening(context),
        child: CustomerLedgerPage(customerId: customerId),
      ),
      // The closing ledger keeps the builder it was opened with. Looking the
      // customer up again stops it from showing the balance from back then.
      closedBuilder: (context, openLedger) => highlightable(
        id: customerId,
        row: _buildRow(
          l10n,
          _findCustomer(customerId) ?? item,
          // OpenContainer leaves the row blank if it closes without moving.
          onTap: Motion.isOff(context)
              ? () => _openLedger(customerId)
              : openLedger,
        ),
      ),
    );
  }

  /// False only for the first frame. Going back during it would leave the row
  /// blank, as OpenContainer never gets to see its closing animation end.
  static bool _hasStartedOpening(BuildContext context) =>
      ModalRoute.of(context)!.animation!.value > 0;

  /// Lets a row keep its state when the list is sorted again.
  static int? _findRowIndex(List<CustomerWithBalance> visible, Key key) {
    final index =
        visible.indexWhere((item) => ValueKey(item.customer.id!) == key);
    return index == -1 ? null : index;
  }

  CustomerWithBalance? _findCustomer(int id) =>
      _customers?.where((item) => item.customer.id == id).firstOrNull;

  Widget _buildRow(
    AppLocalizations l10n,
    CustomerWithBalance item, {
    required VoidCallback onTap,
  }) {
    return RecordRow(
      title: item.customer.name,
      subtitle: _describeActivity(l10n, item),
      amount: BalanceText(item.balance),
      isSelected:
          item.customer.id == _selectedId && hasRoomForTwoColumns(context),
      action: IconButton.filledTonal(
        tooltip: l10n.utangFor(item.customer.name),
        onPressed: () => _addUtang(item),
        icon: const Icon(Icons.add),
      ),
      onTap: onTap,
    );
  }
}
