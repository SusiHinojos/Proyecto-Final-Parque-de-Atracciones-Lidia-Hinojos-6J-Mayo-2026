import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/attraction_model.dart';
import '../models/ticket_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── USERS ───────────────────────────────────────────────

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromMap(doc.data()!, uid);
    return null;
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  Stream<List<UserModel>> usersStream() {
    return _db.collection('users').snapshots().map(
          (snap) => snap.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // ─── ATTRACTIONS ─────────────────────────────────────────

  Stream<List<AttractionModel>> attractionsStream() {
    return _db.collection('attractions').snapshots().map(
          (snap) => snap.docs
              .map((doc) => AttractionModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addAttraction(AttractionModel attraction) async {
    await _db.collection('attractions').add(attraction.toMap());
  }

  Future<void> updateAttraction(AttractionModel attraction) async {
    await _db
        .collection('attractions')
        .doc(attraction.id)
        .update(attraction.toMap());
  }

  Future<void> deleteAttraction(String id) async {
    await _db.collection('attractions').doc(id).delete();
  }

  // ─── TICKETS ─────────────────────────────────────────────

  Stream<List<TicketModel>> ticketsStream() {
    return _db.collection('tickets').snapshots().map(
          (snap) => snap.docs
              .map((doc) => TicketModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addTicket(TicketModel ticket) async {
    await _db.collection('tickets').add(ticket.toMap());
  }

  Future<void> updateTicket(TicketModel ticket) async {
    await _db.collection('tickets').doc(ticket.id).update(ticket.toMap());
  }

  Future<void> deleteTicket(String id) async {
    await _db.collection('tickets').doc(id).delete();
  }

  // ─── PURCHASES ───────────────────────────────────────────

  Future<void> createPurchase({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double total,
    String userName = '',
  }) async {
    await _db.collection('purchases').add({
      'userId': userId,
      'userName': userName,
      'items': items,
      'total': total,
      'date': Timestamp.now(),
      'status': 'pendiente',
    });
  }

  Stream<List<Map<String, dynamic>>> allPurchasesStream() {
    return _db
        .collection('purchases')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  Stream<List<Map<String, dynamic>>> userPurchasesStream(String userId) {
    return _db
        .collection('purchases')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }

  Future<void> updatePurchaseStatus(String purchaseId, String status) async {
    await _db
        .collection('purchases')
        .doc(purchaseId)
        .update({'status': status});
  }

  Future<void> deletePurchase(String purchaseId) async {
    await _db.collection('purchases').doc(purchaseId).delete();
  }
}