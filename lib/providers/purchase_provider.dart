import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class PurchaseProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Map<String, dynamic>> _purchases = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get purchases => _purchases;
  bool get isLoading => _isLoading;

  void listenAllPurchases() {
    _firestoreService.allPurchasesStream().listen((list) {
      _purchases = list;
      notifyListeners();
    });
  }

  void listenUserPurchases(String userId) {
    _firestoreService.userPurchasesStream(userId).listen((list) {
      _purchases = list;
      notifyListeners();
    });
  }

  Future<void> updatePurchaseStatus(String purchaseId, String status) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.updatePurchaseStatus(purchaseId, status);
    } catch (e) {
      debugPrint(e.toString());
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deletePurchase(String purchaseId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.deletePurchase(purchaseId);
    } catch (e) {
      debugPrint(e.toString());
    }
    _isLoading = false;
    notifyListeners();
  }
}