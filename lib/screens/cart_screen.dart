import 'package:material_ui/material_ui.dart';

import '../models/cart_line.dart';
import 'food_style.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.lines, required this.onChanged});
  final List<CartLine> lines;
  final ValueChanged<List<CartLine>> onChanged;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const _demoDeliveryFeeInCents = 250;
  late final List<CartLine> _lines = List<CartLine>.of(widget.lines);

  void _update(CartLine line, int newQuantity) {
    final index = _lines.indexWhere(line.sameChoice);
    if (index < 0) return;
    setState(() {
      if (newQuantity == 0) {
        _lines.removeAt(index);
      } else {
        _lines[index] = line.withQuantity(newQuantity);
      }
    });
    // Send a fresh list back, so the Home cart badge updates too.
    widget.onChanged(List<CartLine>.unmodifiable(_lines));
  }

  Map<String, List<CartLine>> _byDish() {
    final groups = <String, List<CartLine>>{};
    for (final line in _lines) {
      groups.putIfAbsent(line.item.id, () => []).add(line);
    }
    return groups;
  }

  Widget _quantityRow(CartLine line) => Row(children: [
        Expanded(
            child: Align(
                alignment: Alignment.centerLeft,
                child: FoodCounter(
                  quantity: line.quantity,
                  compact: true,
                  onPlus: () => _update(line, line.quantity + 1),
                  onMinus: line.quantity == 1
                      ? null
                      : () => _update(line, line.quantity - 1),
                ))),
        IconButton(
          tooltip: 'Remove item',
          onPressed: () => _update(line, 0),
          color: foodMuted,
          iconSize: 18,
          padding: EdgeInsets.zero,
          style: foodIconSize(28, 32),
          icon: const Icon(Icons.delete_outline),
        ),
      ]);

  Widget _choice(CartLine line, {required bool showBaseLabel}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (line.addOns.isNotEmpty || showBaseLabel) ...[
            Text(
                line.addOns.isEmpty
                    ? 'No add-ons'
                    : line.sortedAddOns.map((extra) => extra.label).join(', '),
                style: const TextStyle(fontSize: 13, color: foodMuted)),
            const SizedBox(height: 3),
          ],
          Text(money(line.totalInCents),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: foodInk)),
          const SizedBox(height: 7),
          _quantityRow(line),
        ],
      );

  Widget _dishCard(List<CartLine> choices, double photoSize) {
    final item = choices.first.item;
    return DecoratedBox(
        decoration: foodCardDecoration(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox.square(dimension: photoSize, child: foodPhoto(item.id)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(dishTitle(item),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: foodInk)),
                  const SizedBox(height: 4),
                  for (var i = 0; i < choices.length; ++i) ...[
                    if (i > 0) const Divider(color: foodBorder, height: 16),
                    _choice(choices[i], showBaseLabel: choices.length > 1),
                  ],
                ])),
          ]),
        ));
  }

  Widget _summaryRow(String label, int amount, {bool total = false}) =>
      Row(children: [
        Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: total ? 18 : 14,
                    color: total ? foodInk : foodMuted,
                    fontWeight: total ? FontWeight.w700 : FontWeight.w400))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(money(amount),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: total ? 18 : 14,
                  fontWeight: FontWeight.w700,
                  color: foodInk,
                ))),
      ]);

  Widget _summary(int subtotal, int fee) => DecoratedBox(
      decoration: foodCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _summaryRow('Subtotal', subtotal),
          const SizedBox(height: 9),
          _summaryRow('Delivery Fee', fee),
          const Divider(color: foodBorder, height: 33),
          _summaryRow('Total', subtotal + fee, total: true),
        ]),
      ));

  @override
  Widget build(BuildContext context) {
    final grouped = _byDish();
    final subtotal =
        _lines.fold<int>(0, (sum, line) => sum + line.totalInCents);
    final fee = _lines.isEmpty ? 0 : _demoDeliveryFeeInCents;
    return phoneFrame(Scaffold(
      backgroundColor: foodBackground,
      appBar: foodHeader(context, 'My Cart', divider: true),
      body: _lines.isEmpty
          ? const Center(
              child: Text('Your cart is empty',
                  style: TextStyle(color: foodMuted)))
          : LayoutBuilder(builder: (context, space) {
              final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
              final photoSize = largeText || space.maxWidth < 345 ? 64.0 : 86.0;
              return ListView(padding: const EdgeInsets.all(24), children: [
                for (final choices in grouped.values) ...[
                  _dishCard(choices, photoSize),
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 8),
                _summary(subtotal, fee),
              ]);
            }),
      bottomNavigationBar:
          _lines.isEmpty ? null : foodFooter('Place Order', null),
    ));
  }
}

