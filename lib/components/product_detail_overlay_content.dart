import 'package:flutter/material.dart';
import 'package:sari_scan/components/brand/price_tag.dart';
import 'package:sari_scan/components/scan_result_card.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

class ProductDetailOverlayContent extends StatelessWidget {
  const ProductDetailOverlayContent({
    super.key,
    required this.productName,
    required this.price,
    this.onAdd,
    this.onEdit,
    this.onClose,
  });

  final String productName;
  final num price;

  /// Adds one to the running total.
  final VoidCallback? onAdd;
  final VoidCallback? onEdit;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ScanResultCard(
      onClose: onClose,
      children: [
        Padding(
          // Keeps a long name clear of the close button.
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            productName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: PriceTag(price, large: true),
        ),
        if (onAdd != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(l10n.addToTotal),
          ),
        ],
        if (onEdit != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.editProduct),
          ),
        ],
      ],
    );
  }
}
