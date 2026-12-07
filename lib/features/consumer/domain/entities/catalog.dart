class Product {
  const Product({required this.id, required this.name, required this.unit, required this.pricePaise, required this.category, required this.returnable});

  final int id;
  final String name;
  final String unit;
  final int pricePaise;
  final String category;
  final bool returnable;
}

class Offer {
  const Offer({required this.id, required this.name, required this.description, required this.eligible, required this.usesLeft});

  final int id;
  final String name;
  final String description;
  final bool eligible;
  final int usesLeft;
}
