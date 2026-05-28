import 'package:flutter/material.dart';
import '../models/ticket_model.dart';
import '../services/firestore_service.dart';

class TicketProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<TicketModel> _tickets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TicketModel> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void listenTickets() {
    _firestoreService.ticketsStream().listen((list) {
      _tickets = list;
      notifyListeners();
    });
  }

  Future<void> addTicket(TicketModel ticket) async {
    _setLoading(true);
    try {
      await _firestoreService.addTicket(ticket);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> updateTicket(TicketModel ticket) async {
    _setLoading(true);
    try {
      await _firestoreService.updateTicket(ticket);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> deleteTicket(String id) async {
    _setLoading(true);
    try {
      await _firestoreService.deleteTicket(id);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }
}