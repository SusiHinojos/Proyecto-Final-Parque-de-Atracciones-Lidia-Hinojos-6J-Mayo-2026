import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isLoggedIn => _currentUser != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  Future<void> loadCurrentUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      _currentUser = await _firestoreService.getUser(firebaseUser.uid);
      notifyListeners();
    }
  }

  Future<bool> loginAsAdmin(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _authService.signIn(email, password);
      if (user != null) {
        final userData = await _firestoreService.getUser(user.uid);
        if (userData != null && userData.role == 'admin') {
          _currentUser = userData;
          _setLoading(false);
          return true;
        } else {
          await _authService.signOut();
          _setError('No tienes permisos de administrador.');
          _setLoading(false);
          return false;
        }
      }
      _setError('Credenciales incorrectas.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loginAsUser(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _authService.signIn(email, password);
      if (user != null) {
        final userData = await _firestoreService.getUser(user.uid);
        if (userData != null) {
          _currentUser = userData;
          _setLoading(false);
          return true;
        }
      }
      _setError('Credenciales incorrectas.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String birthDate,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _authService.register(email, password);
      if (user != null) {
        final newUser = UserModel(
          uid: user.uid,
          name: name,
          lastName: lastName,
          email: email,
          phone: phone,
          birthDate: birthDate,
          photoUrl: '',
          role: 'user',
        );
        await _firestoreService.createUser(newUser);
        _currentUser = newUser;
        _setLoading(false);
        return true;
      }
      _setError('Error al crear la cuenta.');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? lastName,
    String? phone,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return;
    _setLoading(true);
    try {
      final updated = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        lastName: lastName ?? _currentUser!.lastName,
        phone: phone ?? _currentUser!.phone,
        photoUrl: photoUrl ?? _currentUser!.photoUrl,
      );
      await _firestoreService.updateUser(updated);
      _currentUser = updated;
    } catch (e) {
      _setError(e.toString());
    }
    _setLoading(false);
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}