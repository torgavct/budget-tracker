import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class TotalSavedProvider with ChangeNotifier {
  double _totalSaved = 0.0;
  double get totalSaved => _totalSaved;

  final String userId;
  StreamSubscription<QuerySnapshot>? _logSubscription;

  TotalSavedProvider({required this.userId}) {
    _listenToLogs();
  }

  /// Lyssnar på alla logs och räknar total saved
  void _listenToLogs() {
    _logSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('logs')
        .snapshots()
        .listen((snapshot) {
      double total = 0;
      for (var doc in snapshot.docs) {
        final amount = (doc.data()['amount'] ?? 0).toDouble();
        total += amount; // + för add, - för withdraw
      }
      if (total < 0) total = 0;
      _totalSaved = total;
      notifyListeners();
    });
  }

  /// Lägg till log, korrekt hantering av withdraw / add för goals
  Future<void> addLog({
    required double amount,
    required String type, // "add" eller "withdraw"
    String? goalId,
  }) async {
    // Default: logga mot total saved
    double finalAmount = amount;
    String logGoal = goalId ?? 'total';

    if (goalId != null && goalId != 'total') {
      // Hämta goal-data
      final goalRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(goalId);

      final goalSnap = await goalRef.get();
      double saved = (goalSnap.data()?['saved'] ?? 0).toDouble();
      double target = (goalSnap.data()?['target'] ?? double.infinity).toDouble();

      if (type == 'add') {
        if (saved >= target) return; // goal full → kan ej spara mer
        if (saved + amount > target) finalAmount = target - saved;
      } else {
        if (saved <= 0) return; // inget att withdrawa
        if (amount > saved) finalAmount = saved; // ta max det som finns
        finalAmount = -finalAmount; // withdraw är minus
      }

      // Uppdatera goal.saved
      double newSaved = saved + finalAmount; // + för add, - för withdraw
      if (newSaved < 0) newSaved = 0;
      await goalRef.update({'saved': newSaved});
    } else {
      // Total savings
      if (type == 'withdraw') {
        if (_totalSaved <= 0) return; // inget att withdrawa
        if (amount > _totalSaved) {
          finalAmount = -_totalSaved;
        } else {
          finalAmount = -amount;
        }
      }
    }

    // Lägg log i Firestore
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('logs')
        .add({
      'amount': finalAmount,
      'type': type,
      'goal': logGoal,
      'timestamp': Timestamp.now(),
    });
  }

  @override
  void dispose() {
    _logSubscription?.cancel();
    super.dispose();
  }
}
