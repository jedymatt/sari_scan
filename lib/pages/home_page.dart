import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/components/brand/thumb_bar.dart';
import 'package:sari_scan/core/motion.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/pages/camera_page.dart';
import 'package:sari_scan/pages/mga_utang/mga_utang_page.dart';
import 'package:sari_scan/pages/product_management/products_page.dart';

enum _HomeTab { products, utang }

/// The app's two sections, with scanning one tap away from both.
///
/// Opens on Products rather than Mga Utang so customers' names and debts are
/// not on show at the counter.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  _HomeTab _tab = _HomeTab.products;

  /// Both tabs stay alive, so each must be told to reload when it is shown.
  final _refreshTokens = {for (final tab in _HomeTab.values) tab: 0};

  void _refreshShownTab() =>
      _refreshTokens.update(_tab, (refreshToken) => refreshToken + 1);

  void _selectTab(_HomeTab tab) {
    FocusScope.of(context).unfocus();
    setState(() {
      _tab = tab;
      _refreshShownTab();
    });
  }

  Future<void> _scan() async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CameraPage()),
    );
    if (mounted) setState(_refreshShownTab);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == _HomeTab.products,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(_HomeTab.products);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            ProductsPage(
              onScan: _scan,
              refreshToken: _refreshTokens[_HomeTab.products]!,
            ),
            MgaUtangPage(refreshToken: _refreshTokens[_HomeTab.utang]!),
          ],
        ),
        bottomNavigationBar: _HomeBar(
          tab: _tab,
          onSelectTab: _selectTab,
          onScan: _scan,
        ),
      ),
    );
  }
}

class _HomeBar extends StatelessWidget {
  const _HomeBar({
    required this.tab,
    required this.onSelectTab,
    required this.onScan,
  });

  final _HomeTab tab;
  final ValueChanged<_HomeTab> onSelectTab;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ThumbBar(
      color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary,
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              icon: Icons.inventory_2_outlined,
              label: l10n.products,
              selected: tab == _HomeTab.products,
              onTap: () => onSelectTab(_HomeTab.products),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onScan,
            style: FilledButton.styleFrom(
              minimumSize: const Size(104, 64),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(CupertinoIcons.barcode_viewfinder, size: 28),
                Text(l10n.scan),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TabButton(
              icon: Icons.receipt_long_outlined,
              label: l10n.mgaUtang,
              selected: tab == _HomeTab.utang,
              onTap: () => onSelectTab(_HomeTab.utang),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _underlineWidth = 32.0;

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const color = Colors.white;

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: _underlineWidth,
                height: 3,
                child: Center(
                  child: AnimatedContainer(
                    duration: Motion.of(context, Motion.quick),
                    curve: Motion.curve,
                    width: selected ? _underlineWidth : 0,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
