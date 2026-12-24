import 'package:material_ui/material_ui.dart';

import '../models/cart_line.dart';
import '../models/food_item.dart';
import 'food_style.dart';

class ItemDetailsScreen extends StatefulWidget {
  const ItemDetailsScreen(
      {super.key,
      required this.item,
      this.initiallyFavorite = false,
      this.onFavoriteChanged});
  final FoodItem item;
  final bool initiallyFavorite;
  final ValueChanged<bool>? onFavoriteChanged;

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  int _quantity = 1;
  final _selected = <FoodAddOn>{};
  late bool _favorite = widget.initiallyFavorite;

  void _toggleFavorite() {
    setState(() => _favorite = !_favorite);
    widget.onFavoriteChanged?.call(_favorite);
  }

  void _setExtra(FoodAddOn extra, bool selected) {
    setState(() {
      if (selected) {
        _selected.add(extra);
      } else {
        _selected.remove(extra);
      }
    });
  }

  Widget _chip(IconData icon, String label, Color color) => DecoratedBox(
        decoration: BoxDecoration(
            color: const Color(0xFFECE7E0),
            borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Flexible(
                child: Text(label,
                    style: const TextStyle(fontSize: 13, color: foodInk))),
          ]),
        ),
      );

  Widget _extraRow(FoodAddOn extra) {
    final selected = _selected.contains(extra);
    return InkWell(
      onTap: () => _setExtra(extra, !selected),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(
              width: 20,
              height: 24,
              child: Checkbox(
                value: selected,
                onChanged: (checked) => _setExtra(extra, checked == true),
                semanticLabel: extra.label,
                activeColor: foodOrange,
                checkColor: Colors.white,
                side: const BorderSide(color: foodBorder),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
                fillColor:
                    selected ? null : const WidgetStatePropertyAll(foodPaper),
              )),
          const SizedBox(width: 8),
          Expanded(
              flex: 5,
              child: Text(extra.label,
                  style: const TextStyle(fontSize: 14, color: foodInk))),
          const SizedBox(width: 8),
          Expanded(
              flex: 2,
              child: Text('+${money(extra.priceInCents)}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: foodInk))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final burger = item.id == 'burger';
    final description = burger
        ? 'Double smashed beef patties, melted cheddar, sautéed wild truffles, and house truffle aioli on a toasted brioche bun.'
        : item.description;
    final options = addOnsFor(item);
    // Build the result from the latest state; the same result drives the button total.
    final choice = CartLine(item: item, quantity: _quantity, addOns: _selected);

    return phoneFrame(Scaffold(
      backgroundColor: foodBackground,
      appBar: foodHeader(context, 'Item Details',
          action: IconButton(
            tooltip: _favorite ? 'Remove favorite' : 'Add favorite',
            onPressed: _toggleFavorite,
            icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border,
                color: _favorite ? foodOrange : foodInk),
          )),
      body: ListView(padding: EdgeInsets.zero, children: [
        AspectRatio(aspectRatio: 5 / 3, child: foodPhoto(item.id, radius: 0)),
        Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dishTitle(item),
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: foodInk)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  _chip(
                      Icons.star,
                      '${item.rating.toStringAsFixed(1)}${burger ? ' (120)' : ''}',
                      foodStar),
                  if (burger) _chip(Icons.timer_outlined, '15-20 min', foodInk),
                ]),
                const SizedBox(height: 10),
                Text(money((item.price * 100).round()),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: foodInk)),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(description,
                      style: const TextStyle(
                          fontSize: 14, color: foodMuted, height: 1.48)),
                ],
                const SizedBox(height: 16),
                FoodCounter(
                    quantity: _quantity,
                    onPlus: () => setState(() => _quantity++),
                    onMinus: _quantity == 1
                        ? null
                        : () => setState(() => _quantity--)),
                if (options.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text('Add-ons',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: foodInk)),
                  const SizedBox(height: 8),
                  for (final extra in options) _extraRow(extra),
                ],
              ],
            )),
      ]),
      bottomNavigationBar: foodFooter(
          'Add to Cart • ${money(choice.totalInCents)}',
          () => Navigator.pop(context, choice)),
    ));
  }
}

