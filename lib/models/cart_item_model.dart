import 'ticket_model.dart';

class CartItemModel {
  final TicketModel ticket;
  final int quantity;

  CartItemModel({
    required this.ticket,
    required this.quantity,
  });

  double get subtotal => ticket.price * quantity;
}