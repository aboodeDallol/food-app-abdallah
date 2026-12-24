import 'food_item.dart';

// The price is stored in cents: 150 means $1.50.
enum FoodAddOn {
  cheddar('Extra Cheddar', 150),
  bacon('Crispy Bacon', 200),
  fries('Truffle Fries', 350);

  const FoodAddOn(this.label, this.priceInCents);

  final String label;
  final int priceInCents;
}

Iterable<FoodAddOn> addOnsFor(FoodItem item) =>
    item.id == 'burger' ? FoodAddOn.values : const <FoodAddOn>[];

String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

// One choice of dish and extras. A dish can have several of these choices.
class CartLine {
  CartLine({
    required this.item,
    required this.quantity,
    Iterable<FoodAddOn> addOns = const [],
  })  : assert(quantity >= 1),
        addOns = Set<FoodAddOn>.unmodifiable(addOns);

  final FoodItem item;
  final int quantity;
  final Set<FoodAddOn> addOns;

  // Order selected doesn't matter: these labels always follow the enum order.
  Iterable<FoodAddOn> get sortedAddOns =>
      FoodAddOn.values.where(addOns.contains);

  int get unitPriceInCents => sortedAddOns.fold(
        (item.price * 100).round(),
        (sum, extra) => sum + extra.priceInCents,
      );
  int get totalInCents => unitPriceInCents * quantity;

  bool sameChoice(CartLine other) =>
      item.id == other.item.id &&
      addOns.length == other.addOns.length &&
      addOns.containsAll(other.addOns);

  CartLine withQuantity(int value) =>
      CartLine(item: item, quantity: value, addOns: addOns);
}

