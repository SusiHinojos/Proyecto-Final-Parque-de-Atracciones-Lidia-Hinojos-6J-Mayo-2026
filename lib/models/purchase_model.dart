import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseModel {
  final String id;
  final String userId;
  final String userName;
  final List<Map<String, dynamic>> items;
  final double total;
  final DateTime date;
  final String status; // 'pendiente' | 'completado' | 'cancelado'

  PurchaseModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
  });

  factory PurchaseModel.fromMap(Map<String, dynamic> map, String id) {
    return PurchaseModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      total: (map['total'] ?? 0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      status: map['status'] ?? 'pendiente',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'items': items,
      'total': total,
      'date': Timestamp.fromDate(date),
      'status': status,
    };
  }
}