class Ticket {
  final int id;
  final String name;
  final int price;
  int quantity;

  Ticket({required this.id, required this.name, required this.price, this.quantity = 0});

  Map<String, dynamic> toJson() {
    return {
      'id': id.toString(),
      'no_of_tickets': quantity.toString(),
      'amount': price.toString(), // or total for that ticket if needed
    };
  }
}