class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final double rating;

  const FoodItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    required this.rating
  });
}