import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/back_to_top_button.dart';
import 'package:sari_scan/components/brand/empty_state.dart';
import 'package:sari_scan/components/brand/price_tag.dart';
import 'package:sari_scan/components/brand/record_row.dart';
import 'package:sari_scan/components/change_highlight.dart';
import 'package:sari_scan/components/delayed_spinner.dart';
import 'package:sari_scan/components/search_field.dart';
import 'package:sari_scan/components/settings_button.dart';
import 'package:sari_scan/components/sort_button.dart';
import 'package:sari_scan/core/screen_size.dart';
import 'package:sari_scan/core/search.dart';
import 'package:sari_scan/db.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/models.dart';
import 'package:sari_scan/pages/product_management/product_sheet.dart';

enum _ProductSort { name, newest }

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.onScan, this.refreshToken = 0});

  final VoidCallback onScan;

  /// Reloads the list when it changes.
  final int refreshToken;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage>
    with SingleTickerProviderStateMixin, ChangeHighlight {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  List<Product>? _products;
  bool _loadFailed = false;
  _ProductSort _sort = _ProductSort.name;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_showFromTop);
    _load();
  }

  @override
  void didUpdateWidget(ProductsPage oldWidget) {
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
      final before = _products;
      final products = await queryProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _loadFailed = false;
      });
      if (before != null) _highlightChange(before, products);
    } catch (error, stack) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _highlightChange(List<Product> before, List<Product> after) {
    highlightRow(findOnlyChange(
      before: before,
      after: after,
      idOf: (product) => product.id!,
      contentOf: (product) => product,
    ));
  }

  Future<void> _edit(Product product) async {
    final change = await showEditProductSheet(context, product: product);
    if (change == null || !mounted) return;
    _load();
    showProductChange(context, change, onUndone: _load);
  }

  /// For products without a barcode; the others are added by scanning.
  Future<void> _addWithoutBarcode() async {
    final change = await showAddProductSheet(
      context,
      initialName: _searchController.text.trim(),
    );
    if (change == null || !mounted) return;
    _searchController.clear();
    _load();
    showProductChange(context, change, onUndone: _load);
  }

  List<Product> _visible(List<Product> products) {
    final sorted = switch (_sort) {
      _ProductSort.name => products,
      _ProductSort.newest => [...products]
        ..sort((a, b) => b.id!.compareTo(a.id!)),
    };
    return searchItems(
      sorted,
      _searchController.text,
      textOf: (product) => '${product.name} ${product.barcode}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.products),
        actions: [
          IconButton(
            tooltip: l10n.addProduct,
            onPressed: _addWithoutBarcode,
            icon: const Icon(Icons.add),
          ),
          const SettingsButton(),
        ],
        bottom: SearchField(
          controller: _searchController,
          hint: l10n.searchByNameOrBarcode,
        ),
      ),
      body: _buildBody(l10n),
      // Centered, so it never covers a row's amount or button.
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: BackToTopButton(controller: _scrollController),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final products = _products;
    if (_loadFailed) {
      return EmptyState(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        actionLabel: l10n.tryAgain,
        onAction: _load,
      );
    }
    if (products == null) {
      return const DelayedSpinner();
    }
    if (products.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.noProductsYet,
        message: l10n.scanBarcodeToAddFirstProduct,
        actionLabel: l10n.scanFirstProduct,
        onAction: widget.onScan,
      );
    }

    final visible = _visible(products);
    if (visible.isEmpty) {
      final query = _searchController.text.trim();
      return EmptyState(
        icon: Icons.search_off,
        title: l10n.noMatchFor(query),
        actionLabel: l10n.scanInstead,
        onAction: widget.onScan,
        secondaryLabel: l10n.addProduct,
        onSecondary: _addWithoutBarcode,
      );
    }

    return Column(
      children: [
        _buildListHeader(l10n, visible.length),
        const Divider(height: 1),
        Expanded(child: _buildList(l10n, visible)),
      ],
    );
  }

  Widget _buildList(AppLocalizations l10n, List<Product> products) {
    final columnCount = hasRoomForTwoColumns(context) ? 2 : 1;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: (products.length / columnCount).ceil(),
      itemBuilder: (context, index) {
        if (columnCount == 1) return _buildRow(l10n, products[index]);
        return _buildPair(l10n, products.skip(index * 2).take(2).toList());
      },
    );
  }

  Widget _buildPair(AppLocalizations l10n, List<Product> pair) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildRow(l10n, pair.first)),
        Expanded(
          child: pair.length == 1
              ? const SizedBox.shrink()
              : _buildRow(l10n, pair.last),
        ),
      ],
    );
  }

  Widget _buildRow(AppLocalizations l10n, Product product) {
    return highlightable(
      id: product.id!,
      row: RecordRow(
        title: product.name,
        subtitle: product.barcode.isEmpty ? l10n.noBarcode : product.barcode,
        amount: PriceTag(product.price),
        onTap: () => _edit(product),
      ),
    );
  }

  Widget _buildListHeader(AppLocalizations l10n, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(child: Text(l10n.productCount(count))),
          Flexible(
            child: SortButton(
              value: _sort,
              labels: {
                _ProductSort.name: l10n.sortByName,
                _ProductSort.newest: l10n.sortNewest,
              },
              onChanged: (sort) {
                _sort = sort;
                _showFromTop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
