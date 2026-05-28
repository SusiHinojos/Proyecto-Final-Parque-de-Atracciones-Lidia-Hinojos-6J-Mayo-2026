import 'package:flutter/material.dart';
import '../models/attraction_model.dart';
import '../services/firestore_service.dart';

class AttractionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<AttractionModel> _attractions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AttractionModel> get attractions => _attractions;
  List<AttractionModel> get vipAttractions =>
      _attractions.where((a) => a.category == 'VIP' && a.active).toList();
  List<AttractionModel> get basicAttractions =>
      _attractions.where((a) => a.category == 'Básica' && a.active).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void listenAttractions() {
    _firestoreService.attractionsStream().listen((list) {
      _attractions = list;
      notifyListeners();
    });
  }

  Future<void> addAttraction(AttractionModel attraction) async {
    _setLoading(true);
    try {
      await _firestoreService.addAttraction(attraction);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> updateAttraction(AttractionModel attraction) async {
    _setLoading(true);
    try {
      await _firestoreService.updateAttraction(attraction);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> deleteAttraction(String id) async {
    _setLoading(true);
    try {
      await _firestoreService.deleteAttraction(id);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<void> toggleActive(AttractionModel attraction) async {
    final updated = attraction.copyWith(active: !attraction.active);
    await updateAttraction(updated);
  }
}