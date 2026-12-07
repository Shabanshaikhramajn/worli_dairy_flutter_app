import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../shared/widgets/fx.dart';
import '../../../../shared/widgets/product_art.dart';
import '../../domain/entities/catalog.dart';

/// A grid of product pictures. The chosen one gets a coloured border and a check mark.
class ProductPicker extends StatelessWidget {
  const ProductPicker({super.key, required this.products, required this.selected, required this.onChanged});
  final List<Product> products;
  final Product? selected;
  final ValueChanged<Product> onChanged;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - 32 - 10) / 2;
    final primary = context.scheme.primary;
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final p in products)
        Pressable(
          onTap: () => onChanged(p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: width,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: selected?.id == p.id ? primary.withAlpha(22) : context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected?.id == p.id ? primary : context.colors.border, width: selected?.id == p.id ? 2 : 1),
            ),
            child: Row(children: [
              ProductArt(name: p.name, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  Text('${p.unit} · ${rupees(p.pricePaise)}', style: TextStyle(color: context.colors.muted, fontSize: 11)),
                ]),
              ),
              AnimatedOpacity(opacity: selected?.id == p.id ? 1 : 0, duration: const Duration(milliseconds: 200), child: Icon(Icons.check_circle_rounded, color: primary, size: 18)),
            ]),
          ),
        ),
    ]);
  }
}
