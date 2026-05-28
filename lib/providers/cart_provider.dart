import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/ticket_model.dart';
import '../services/firestore_service.dart';

class CartProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  final Map<String, CartItemModel> _items = {};
  bool _isLoading = false;

  Map<String, CartItemModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get isEmpty => _items.isEmpty;

  List<CartItemModel> get itemList => _items.values.toList();

  double get total => _items.values
      .fold(0, (sum, item) => sum + item.ticket.price * item.quantity);

  void addToCart(TicketModel ticket) {
    if (_items.containsKey(ticket.id)) {
      _items[ticket.id] = CartItemModel(
        ticket: ticket,
        quantity: _items[ticket.id]!.quantity + 1,
      );
    } else {
      _items[ticket.id] = CartItemModel(ticket: ticket, quantity: 1);
    }
    notifyListeners();
  }

  void removeFromCart(String ticketId) {
    _items.remove(ticketId);
    notifyListeners();
  }

  void increment(String ticketId) {
    if (_items.containsKey(ticketId)) {
      _items[ticketId] = CartItemModel(
        ticket: _items[ticketId]!.ticket,
        quantity: _items[ticketId]!.quantity + 1,
      );
      notifyListeners();
    }
  }

  void decrement(String ticketId) {
    if (_items.containsKey(ticketId)) {
      if (_items[ticketId]!.quantity <= 1) {
        _items.remove(ticketId);
      } else {
        _items[ticketId] = CartItemModel(
          ticket: _items[ticketId]!.ticket,
          quantity: _items[ticketId]!.quantity - 1,
        );
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  Future<bool> confirmPurchase(String userId) async {
    if (_items.isEmpty) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final purchaseItems = _items.values
          .map((e) => {
                'ticketId': e.ticket.id,
                'ticketName': e.ticket.name,
                'price': e.ticket.price,
                'quantity': e.quantity,
                'subtotal': e.ticket.price * e.quantity,
              })
          .toList();

      await _firestoreService.createPurchase(
        userId: userId,
        items: purchaseItems,
        total: total,
      );
      clearCart();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}