import 'package:flutter/material.dart';
import 'package:sari_scan/components/brand/price_tag.dart';
import 'package:sari_scan/components/quantity_stepper.dart';
import 'package:sari_scan/components/scan_result_card.dart';
import 'package:sari_scan/l10n/app_localizations.dart';

class ProductDetailOverlayContent extends StatelessWidget {
  const ProductDetailOverlayContent({
    super.key,
    required this.productName,
    required this.price,
    required this.count,
    required this.onAdd,
    required this.onRemove,
    required this.onTypeCount,
    required this.onEdit,
    required this.onClose,
  });

  /// Keeps the card on a small screen when the text is large.
  static const _maxNameLines = 3;

  final String productName;
  final num price;

  /// How many are in the running total.
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onTypeCount;
  final VoidCallback onEdit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ScanResultCard(
      onClose: onClose,
      children: [
        Padding(
          // Keeps the edit button clear of the close button.
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  productName,
                  maxLines: _maxNameLines,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l10n.editProduct,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
        // The edit button's tap area adds the rest of the gap.
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: PriceTag(price, large: true),
        ),
        const SizedBox(height: 16),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: QuantityStepper(
            productName: productName,
            count: count,
            onAdd: onAdd,
            onRemove: onRemove,
            onTypeCount: onTypeCount,
          ),
        ),
      ],
    );
  }
}
